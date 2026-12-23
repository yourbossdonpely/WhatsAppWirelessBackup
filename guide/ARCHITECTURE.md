# Architecture — WhatsApp Wireless Backup by Don PELY

How the app is built and how the transfer engine works. Written so a builder
(AI or human) needs **no further decisions** beyond §10's open list.

## 1. Stack decision (locked)

| Layer | Choice | Why |
|---|---|---|
| Shell/framework | **Tauri 2** | One codebase → native installers for Windows (NSIS/MSI), macOS (DMG/app), Linux (AppImage + DEB, RPM where supported). Small native binary; webview UI. Bundling is per-OS on that OS's builder (CI matrix, §6). |
| Backend | **Rust** (Tauri commands) | Direct `std::process` control of bundled ADB, parallel per-file pull workers, streaming tar subprocesses, no runtime/interpreter to ship. No Python in the shipped app (dev-time scripts in this repo's history were prototypes only). |
| Frontend | **Svelte 5 + TypeScript + Vite** (via `pnpm`) | Small bundle, reactive progress UI, easy custom titlebar/translucency CSS (§UX-DESIGN). Builder may substitute React/Vue only with a documented reason — default is Svelte. |
| Device link | **Bundled ADB** from `tools/adb/<platform>/` (§5) | Platform-tools binaries committed *by the fetch script*, copied into Tauri resources. Fallback: system `adb` on PATH. |
| State | JSON state file in app-data dir | Same schema/semantics as proven here: per-folder `DONE/STARTED/FAILED`, tool tag, timestamps (§4.3). |

Alternatives considered and rejected: Electron (150 MB+ runtime, Node in the
process-control path), C#/.NET MAUI (Windows-first is great, macOS/Linux story weak for
this custom-titlebar design), Go+Fyne (frosted-glass custom chrome is a fight),
Qt/C++ (powerful, but heavier build/signing story than Tauri for this scope).
**scrcpy is not a transfer tool** (screen mirroring; its only file feature pushes
PC→phone per the official scrcpy docs; do not use it for copying).

## 2. App-kind mapping (the wizard's first question drives everything)

| Selection | Android package | Phone root (relative to `/sdcard/Android/media/`) | Inner folder |
|---|---|---|---|
| WhatsApp (personal) | `com.whatsapp` | `com.whatsapp` | `WhatsApp` |
| WhatsApp Business | `com.whatsapp.w4b` | `com.whatsapp.w4b` | `WhatsApp Business` |

Destination mirror: `<dest>/<package>/<Inner>/…` (e.g.
`Y:\WhatsAppBackup\com.whatsapp.w4b\WhatsApp Business\Media\…`).
The engine **discovers** folders on the device (never hardcodes one phone's 33-chunk
list): enumerate `<root>/<Inner>/` and `<root>/<Inner>/Media/` (including dot-folders
and loose files like `.nomedia`), classify each top folder/M
edia subfolder as a sync unit. Reference inventory from the author's S25 Ultra
(153 GB / 210,704 files, 33 top-level sync units); the app must handle arbitrary
sizes/counts and missing optional folders (e.g. no `Databases` on a fresh install).

## 3. Connection management

- **Device selection always by explicit serial.** `adb devices -l` may list several
  devices (e.g. a second phone on USB). Parse state column (`device` only;
  ignore `offline`/`unauthorized`) + `model:`; present the list in the wizard when >1.
- **Wireless (preferred):** guide the user: Developer options → Wireless debugging →
  *Pair device with pairing code* (phone shows IP:port + 6-digit code) →
  backend runs `adb pair <ip:port> <code>` → then `adb connect <ip:port>` from the
  Wireless debugging screen (or mDNS auto-discovery where available).
  Serial forms vary (`adb-<serial>-<hash>._adb-tls-connect._tcp` vs `<ip>:<port>`) —
  **always re-detect per attempt, never cache a serial across reconnects** (proven bug).
- **Wired:** USB debugging on, accept RSA prompt; same engine, faster/stable transport.
- **Liveness:** before each folder attempt, poll `adb devices -l` (≤600 s, 10 s cadence)
  until an `SM-S938B`-class (any user-selected) device is in `device` state; refresh serial.
  Keep phone plugged + screen on (wizard warns; no keepalive shell from the app —
  extra concurrent ADB connections are a suspected drop trigger).

## 4. Transfer engine (proven semantics — implement exactly this)

### 4.1 Phases

1. **Seed phase (first backup per app-kind/destination):**
   Phase 1 folders (Video/Sent, Video/Private, Documents, Databases) via per-file
   parallel pull (adbsync-style diff, §4.2); tiny-file folders (Voice Notes, `.Shared`)
   via **one tar stream each for this first seed only**
   (`adb exec-out tar -cf - -C <media-root> <folder>` → local extraction;
   Windows: system `tar.exe`/bsdtar; macOS/Linux: system `tar`).
   Phase 2 (after Sent/Private DONE): Video-root and any remaining unseeded `Video`
   content via a whole-`Video` diff-pull (diff skips already-pulled Sent/Private files).
   Tar `-T` find-list streaming is fallback only for Video-root if adbsync is
   unavailable for that folder (**never** `--no-recursion` on a directory — it
   archives only the directory entry).
2. **Sync phase (every run after seed — the permanent mode):** plain `sync`
   diffs **all** seeded folders by default (incl. Databases, Voice Notes, `.Shared`);
   `--include-all` is accepted and emphasises that full set (no-op if already default).
   Unseeded folders auto-seed on first sync (large via pull, tiny via tar stream).

### 4.2 Diff & pull (adbsync semantics)

- List phone tree (relative path, size, mtime) and destination tree; copy set =
  missing or (size, mtime) differs. No `--del` by default: destination-only files are
  **kept** (backup superset — phone deletions never erase the backup; an explicit
  "exact mirror" delete toggle is out of v1 scope, PRODUCT-SPEC non-goals).
- Pull changed files with `adb pull` via bundled ADB: **3 folder workers**;
  inside a folder, files sequentially (adb pull progress per file → GUI + console).
  A file whose destination copy mismatches is removed locally then re-pulled.
- **Resume:** re-running diffs again — identical files are skipped, so drops lose at
  most the in-flight file per worker. Folder `DONE` requires: pull exit 0 **and**
  local file count == phone `find … | wc -l` for that folder.
- Databases note: `msgstore.db.crypt15` rewrites on rotation → size/mtime change →
  re-pulled next sync automatically. Dated DB copies accumulate locally (no-del).

### 4.3 State file

`<app-data>/state.json`: `{ "<appKind>:<relative folder>": {status, started_at,
finished_at, elapsed_s, worker, tool, note} }`, written atomically (tmp + replace,
replace retried on Rust `PermissionDenied` (Python prototype hit WinError 5) — Windows readers race this; observed). Force-redo
a folder = delete its key and re-sync. Fresh-backup reset = archive/delete state file
(and optionally destination) — wizard offers this only in Advanced.

### 4.4 Progress & console parity

Backend emits Tauri events (`transfer://file`, `transfer://folder`, `device://state`)
with bytes, totals, per-file MB/s, elapsed/ETA. The **console pane renders the same
lines the CLI prints** (folder headers, `[Wn] … 1 file pulled … MB/s`, errors) so GUI
and CLI are verifiably the same engine. Free-space-based % is banned as a progress
metric (overwrites mask it — use summed completed-file bytes vs phone byte total).

### 4.5 Verification (built in, shown as a report card)

Per folder: phone count vs local count (+ byte totals when available).
Whole backup: phone `find | wc -l` + sum sizes vs destination walk.
Spot-hash (SHA‑256) `Databases/msgstore.db.crypt15` phone vs PC when Databases syncs;
mismatch with WhatsApp open = warn "close WhatsApp and re-sync Databases" (live DB churn).
NTFS caveats (trailing dots, illegal chars) are listed in the report, never silent.

## 5. Bundled ADB (`tools/`)

- Layout: `tools/adb/windows-x64/{adb.exe,AdbWinApi.dll,AdbWinUsbApi.dll,NOTICE.txt}`,
  `tools/adb/macos-arm64/{adb,NOTICE.txt}`, `tools/adb/linux-x64/{adb,NOTICE.txt}` (+ `macos-x64` if built).
- Fetch: `tools/fetch-tools.ps1` (Windows) / `tools/fetch-tools.sh` (macOS/Linux)
  download official platform-tools zips from `dl.google.com/android/repository/`,
  extract only ADB (+ Windows DLLs) plus the platform-tools `NOTICE.txt` (AOSP license,
  shipped beside `adb`) into the matching folder (details in `tools/README.md`).
  Binaries are **git-ignored**; CI runs the fetch script per-OS before bundling.
- Runtime resolution order: (1) Tauri resource `tools/adb/<platform>/adb[.exe]`,
  (2) `WA_BUNDLED_ADB` override (dev), (3) `adb` on PATH. Show resolved path + version
  in Settings/About. Ship matching platform-tools version across OSes when possible;
  record version in release notes.

## 6. Build & release shape (details in guide/BUILD.md)

- CI matrix builds **on each OS** (Windows runner → NSIS `.exe` (+MSI if configured);
  macOS runner → `.dmg` (arm64 + x64); Ubuntu runner → `.AppImage` + `.deb`).
  Windows assets publish **first** each release cycle, then macOS/Linux.
- Tauri `bundle.resources` includes the fetched `tools/adb/<target>` tree; `bundle.icon`
  generated from `assets/logo.svg` via a 1024px PNG export (`tauri icon`).
  Product/bundle identifier: `com.donpely.whatsappwirelessbackup`;
  display name everywhere (installer, window title, About): **WhatsApp Wireless Backup by Don PELY**.
- Signing: Windows Authenticode (optional cert; unsigned → SmartScreen warning documented),
  macOS Developer ID + notarization (required for frictionless Gatekeeper),
  Linux: SHA256SUMS per release. No secrets in repo; signing secrets only in CI.

## 7. CLI spec (same engine, v1)

```
WhatsAppWirelessBackup backup  --personal|--business --dest <dir> [--wireless|--wired] [--workers N] [--dry-run]
WhatsAppWirelessBackup sync    --personal|--business --dest <dir> [--wireless|--wired] [--workers N] [--include-all] [--dry-run]
WhatsAppWirelessBackup restore --personal|--business --dest <dir> [--wireless|--wired] [--workers N] [--dry-run] [--show-key]
WhatsAppWirelessBackup verify  --personal|--business --dest <dir>
WhatsAppWirelessBackup devices [--wireless|--wired]        # list/pair helpers
```
Defaults: `--workers 3`; transport = wireless preferred if a paired device is present else wired (flag optional).
`backup` = seed semantics (§4.1: pull large folders + Databases, tar tiny folders on first run per folder);
`sync` = diff-only semantics for **all** folders by default (Databases/Voice Notes/`.Shared`
included once seeded; `--include-all` accepted/no-op emphasis, also forces the full set on a
seed run); unseeded folders auto-seed on first sync. `restore` = §11.3 push-back
(key shown only with `--show-key` on CLI; masked by default in GUI until explicit Show).
Exit codes: 0 ok, 1 partial (some folders failed — resumable), 2 usage/device error.

## 8. Privacy & safety invariants

- Local LAN/USB only. No accounts, telemetry, cloud, or update checks that phone home.
- Backup/sync are copy-only toward the phone (never deletes/modifies phone files);
  **Restore (§11.3) is the one explicit exception**: it pushes backup files *to* the
  phone mirror locations (still never deletes phone files). Destination deletions are
  limited to replace-mismatched-file during a pull/push (never `--del` mirror).
- Destination inside the app-data or user-chosen folder only; space pre-check refuses
  (with exact numbers) when free < phone total (seed) — sync pre-check warns when
  free < estimated new/changed bytes.
- One engine process at a time (single-instance lock): second launch focuses the
  running window / CLI exits with a clear message. Two writers to one destination
  corrupts state — the lock is a hard gate (PRODUCT-SPEC G-rules).
- **E2E key custody (§11):** the WhatsApp end-to-end backup key/password is a secret
  equal to the backup itself — masked in UI/console/logs, never in `state.json`,
  never committed (git-ignored file patterns), stored in OS keychain + owner-only
  install-dir file. Any log line that would include it fails review.
- **Execution gate:** complex build work runs through spawned sub-agents per independent
  workstream (lead integrates and owns gates); solo execution only for simple tasks
  (PRODUCT-SPEC G13/NF6, ROADMAP execution rule).

## 9. iOS feasibility (researched 2026-12-23 — possible via backup parsing, Phase 2)

**Verdict: yes, possible — but not as a direct folder copy.** iOS has no
ADB-equivalent filesystem API and the sandbox blocks direct app-container access
without jailbreak (excluded). The proven route is **parsing a local device backup**
(Finder / Apple Devices / iTunes format) on the PC. Existing open-source tools
(WhatsApp Chat Exporter, whatsapp-backup-tools' archiver, `iphone-backup-decrypt`)
already do exactly this, which de-risks the spike.

### 9.1 How it works (local-backup method — recommended Phase 2)

1. User creates a local iPhone backup with Apple tooling (Finder on macOS;
   Apple Devices app or iTunes on Windows), **encrypted backup optional**.
   Prerequisite: *WhatsApp in-app end-to-end encrypted backup must be OFF*
   (Settings → Chats → Chat Backup → End-to-end Encrypted Backup) — with it on,
   the databases live only in the E2EE iCloud backup (Method 2 below), not locally.
2. App discovers the backup directory by UDID under the known roots:
   macOS `~/Library/Application Support/MobileSync/Backup/<UDID>/`;
   Windows Apple Devices `%USERPROFILE%\Apple\MobileSync\Backup\<UDID>\`;
   Windows classic iTunes `%APPDATA%\Apple Computer\MobileSync\Backup\<UDID>\`
   (plus a folder-picker fallback — the folder is the one containing `Manifest.db`).
3. Parse `Manifest.db` (SQLite: `fileID`, `domain`, `relativePath`, properties)
   and select WhatsApp's app-group containers:
   - Personal: `AppDomainGroup-group.net.whatsapp.WhatsApp.shared`
   - Business: `AppDomainGroup-group.net.whatsapp.WhatsAppSMB.shared`
4. Extract each selected hashed file (backup storage: `<fileID[0:2]>/<fileID>`)
   to `<dest>/<relativePath>` (e.g. `ChatStorage.sqlite`, `Media/<chat>/…`),
   giving a faithful mirror of the app container. Auxiliary DBs ride along
   (`ContactsV2.sqlite`, `AddressBook.sqlitedb`, `ExtChatDatabase.sqlite`,
   `MessagingInfraDatabase.sqlite`, `LID.sqlite`, `Labels.sqlite` (Business),
   `CallHistory.sqlite`).
5. **Encrypted backups:** prompt for the *backup password* (never logged/stored),
   unwrap the keybag (`Manifest.plist` `BackupKeyBag`, PBKDF2 + AES as implemented
   by `iphone-backup-decrypt` / whatsapp-backup-tools), decrypt manifest + files
   on the fly. Porting that algorithm to Rust with test vectors from a self-made
   backup is the main crypto work — spike it first, don't improvise it.
6. **Incremental sync fits naturally:** Apple's backup engine is differential
   (unchanged hashed files are retained), so re-extracting after a new backup only
   copies changed/new WhatsApp files — same diff-by-(path,size,mtime) idea as §4.2,
   with the manifest as the phone-side listing. Extra disk: the backup folder itself
   (full device!) plus the extracted WhatsApp mirror — the space gate must warn both.

Creating the backup from inside the app (libimobiledevice `idevicebackup2`, the
open-source equivalent of Finder backup, needs USB pairing/trust + unlocked device)
is a **spike decision**: v1 guidance is "create it with Finder/Apple Devices, point
the app at it"; bundled `idevicebackup2` creation (Linux-friendly, Windows/macOS
builds vary) is Phase 2b only if the spike proves reliable.

### 9.2 The other paths (why they're not the plan)

- **E2EE iCloud backup:** only with WhatsApp's E2EE backup enabled + the user's
  64-hex key, collected via iCloud Drive **on macOS** (placeholder download via
  `brctl`), HKDF-SHA256 → AES-CBC `Media.tar`/`ChatStorage.sqlite.enc` decryption,
  contacts missing without a local backup too. Much longer workflow, macOS-gated
  collection — research-only (Phase 3 at most), never v1.
- **Official phone-to-phone transfer** (iPhone → Android cable move, then ADB-back
  up the Android copy): a user workflow bridge, not an in-app iOS feature.
- **Jailbreak / direct filesystem:** excluded by policy (fragile, warranty/security).

### 9.3 Phase-2 spike plan & success criteria (do these in order, timeboxed)

1. **Spike 1 (unencrypted):** test iPhone + Finder/Apple Devices backup → discover
   folder → manifest filter (both domains) → extract mirror → PASS = count matches
   manifest selection and sample media hash-match a known export/chat attachment.
2. **Spike 2 (encrypted):** same with an encrypted backup + password prompt →
   keybag unwrap in Rust (test vectors from Spike 1's backup) → PASS = identical mirror.
3. **Spike 3 (sync):** second backup after new messages/media → extraction copies
   only changed/new files → PASS = first-sync/second-sync file lists differ exactly
   by the delta. Only then schedule Phase-2 UI (iOS card enabled, backup-folder
   picker, E2EE-off guidance screenshots-as-text).

**v1 ships Android-only**; the wizard shows iOS as "researching — Android supported today"
rather than promising it. The iOS card (when the spike lands) opens with the ⚠️
first-open prerequisite panel (§9.1: turn OFF in-app E2EE backup first) before any
backup-folder picker is enabled. No iOS code lands before Spike 1 passes on a real device.

## 10. Open decisions for the builder (defaults chosen — override only with reason logged)

1. Frontend: Svelte 5 + TS + Vite locked (above). CSS: hand-written design tokens from
   UX-DESIGN (no Tailwind required; allowed if tokens preserved).
2. Rust async: std threads + `spawn_blocking` for workers; no Tokio dependency needed v1.
3. Tar extraction: spawn OS tar (Win bsdtar / macOS+Linux bsdtar/GNU tar) streaming
   `adb exec-out`; do not add a Rust tar-stream reader in v1 (parity with proven method).
4. Auto-update: none in v1 (manual download from Releases; document in About).
5. Exact bundle targets: Windows NSIS `.exe` first; MSI optional. macOS DMG (arm64+x64
   or universal if builder supports). Linux AppImage primary + `.deb`.

## 11. E2E key custody & restore (locked design, owner requirement 2026-12-23)

### 11.1 Collection (first-run wizard, step 2 of 5 — before any copying)

- Guided step: open WhatsApp on the phone → **Settings → Chats → Chat Backup →
  End-to-end encrypted backup**. If E2EE backup is off, the wizard explains turning
  it on (choose the **64-digit key** option so a portable key exists; password mode
  is also accepted by the app and stored the same way, labelled by type).
- User pastes the key/password into a masked field (show/hide toggle, paste allowed).
  Validation: `key64` must match `^[0-9a-fA-F]{64}$` (whitespace/grouping stripped);
  `password` mode requires non-empty + confirm entry. Invalid format = inline error, nothing saved.
- **Skip is allowed but gated:** an explicit "Skip for now" behind a warning checkbox
  ("If my phone is lost/replaced, WhatsApp may ask for this key and I may not be able
  to restore"). Skipping never blocks backup/sync of unencrypted local media/DBs.
- Settings → Encryption key (any time): status (saved key64/password/none, date),
  **Show** (masked-by-default reveal), **Copy**, **QR** (renders the exact secret —
  key64 hex string or password text — as a scannable code for a password manager/paper
  recovery sheet), **Replace**, **Forget** (confirm dialog; also deletes the file copy).

### 11.2 Storage (both, local only)

1. **OS credential store** via the `keyring` crate (Windows Credential Manager /
   macOS Keychain / Linux Secret Service): service `whatsapp-wireless-backup`,
   account `<appKind>` (`personal`/`business`) — two slots, one per WhatsApp flavour.
2. **Easy-access file in the install directory** (owner requirement):
   `<install-dir>/e2e-backup-key.txt`, created by the app with owner-only permissions
   (Windows: inheritance disabled, current user Full; macOS/Linux: mode `0600`).
   Installer defaults to a **per-user install dir** so standard users can write it
   without elevation. Format: plain-text header (`WhatsApp Wireless Backup by Don PELY
   — END-TO-END ENCRYPTION KEY — KEEP SECRET…`), app kind, type (`key64`/`password`),
   the secret on its own labelled line, date saved. Repo `.gitignore` blocks
   `e2e-backup-key.txt` (and `*e2e*key*.txt`-style names at repo root) so a dev-run
   key file can never be committed. Threat model is stated in-app: *anyone with this
   file + a copy of the encrypted backup can decrypt it* — the wizard says so before saving.
3. Never in `state.json`, logs, console events, crash reports, or CLI stdout
   (only `E2E key saved (masked)`), never transmitted anywhere.

### 11.3 Restore (Android v1) — push backup back, then hand over to WhatsApp

Backend command `restore` (GUI **Restore** button + CLI
`WhatsAppWirelessBackup restore --personal|--business --dest <dir> [--wireless|--wired] [--workers N] [--dry-run] [--show-key]`):

1. Preconditions checked loudly: phone connected (serial re-detected), destination
   backup exists, free space on **phone** sufficient, **WhatsApp not running**
   (`pidof <package>`; Databases push refuses while running — user closes it).
2. Reverse-diff push: for each folder, push missing/changed files phone-ward
   (`adb push` per file, same 3-worker pool; no-delete: phone-only files are kept,
   never wiped). Post-push verify: phone count/size per folder vs backup (report ≠ silent).
3. Guided handover (in-app checklist): reinstall/open WhatsApp fresh → verify number →
   tap **Restore** when WhatsApp offers the local backup → if prompted for encryption
   password/key, enter it from the completion screen.
4. **Completion screen (mandatory):** shows the saved E2E secret **masked by default**
   with explicit **Show / Copy** and a **QR code** rendering it, plus the plain-text
   key grouped for manual entry (key64 in 4-char groups like WhatsApp displays),
   "saved in keychain + `<install-dir>/e2e-backup-key.txt`" reminder, and a
   confirmation checkbox ("WhatsApp found my backup and restored it" — the user
   confirms; the app never claims WhatsApp-side success itself).
   CLI restore prints the secret only with explicit `--show-key`
   (default: masked + instructions to open Settings > Encryption key / the file).
5. Honest limits (shown in-app before pushing): push proves files on the phone;
   decryptability by WhatsApp depends on its own restore (for non-E2EE local
   `msgstore.db.crypt15`, device-bound key material in app-private storage is *not*
   part of this backup — hence the wizard's push to enable E2EE backup + save its
   key first). iOS restore is **not** offered in v1 (§9: no supported write-back path).
