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
PC→phone — official docs, linked in the private-repo research; do not use it for copying).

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
(153 GB / 210,704 files) is in the private playbook; the app must handle arbitrary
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
   large folders (Media subfolders incl. Video/Sent/Private/root, Documents, Images)
   via per-file parallel pull (adbsync-style diff, §4.2); tiny-file folders
   (Voice Notes, `.Shared`) via **one tar stream each**
   (`adb exec-out tar -cf - -C <media-root> <folder>` → local extraction;
   Windows: system `tar.exe`/bsdtar; macOS/Linux: system `tar`). Video-root files in
   tar mode come from a phone-side `find -maxdepth 1 -type f` list streamed with
   `tar -T` (**never** `--no-recursion` on a directory — it archives only the
   directory entry, §UX/PRODUCT gates).
2. **Sync phase (every run after seed, incl. the seed run's own later folders):**
   per-folder diff + pull only missing/changed files for **all** folders
   (incl. Databases, Voice Notes, `.Shared`). This is the "permanent sync mode".

### 4.2 Diff & pull (adbsync semantics)

- List phone tree (relative path, size, mtime) and destination tree; copy set =
  missing or (size, mtime) differs. No `--del` by default: destination-only files are
  **kept** (backup superset — phone deletions never erase the backup; an explicit
  "exact mirror" delete toggle is out of v1 scope, §9).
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
replace retried on `PermissionError` — Windows readers race this; observed). Force-redo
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

- Layout: `tools/adb/windows-x64/{adb.exe,AdbWinApi.dll,AdbWinUsbApi.dll}`,
  `tools/adb/macos-arm64/adb`, `tools/adb/linux-x64/adb` (+ `macos-x64` if built).
- Fetch: `tools/fetch-tools.ps1` (Windows) / `tools/fetch-tools.sh` (macOS/Linux)
  download official platform-tools zips from `dl.google.com/android/repository/`,
  extract only ADB (+ Windows DLLs) into the matching folder (details in `tools/README.md`).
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
WhatsAppWirelessBackup backup  --personal|--business --dest <dir> (--wireless|--wired) [--workers N] [--dry-run]
WhatsAppWirelessBackup sync    --personal|--business --dest <dir> (--wireless|--wired) [--workers N] [--include-all] [--dry-run]
WhatsAppWirelessBackup verify  --personal|--business --dest <dir>
WhatsAppWirelessBackup devices [--wireless|--wired]        # list/pair helpers
```
Defaults: `--workers 3`, wireless preferred if a paired device is present else wired.
`backup` = seed semantics (tar tiny folders on first run per folder);
`sync` = diff-only semantics for all folders (requires seed state or auto-seeds missing).
Exit codes: 0 ok, 1 partial (some folders failed — resumable), 2 usage/device error.

## 8. Privacy & safety invariants

- Local LAN/USB only. No accounts, telemetry, cloud, or update checks that phone home.
- Copy-only toward the phone: app never deletes/modifies phone files; destination
  deletions are limited to replace-mismatched-file during a pull (never `--del` mirror).
- Destination inside the app-data or user-chosen folder only; space pre-check refuses
  (with exact numbers) when free < phone total (seed) — sync pre-check warns when
  free < estimated new/changed bytes.
- One engine process at a time (single-instance lock): second launch focuses the
  running window / CLI exits with a clear message. Two writers to one destination
  corrupts state — the lock is a hard gate (PRODUCT-SPEC G-rules).

## 9. iOS feasibility (research track, not v1)

iOS has no ADB-equivalent filesystem API. Known paths (for a future spike, not v1 UI):
(1) unencrypted/encrypted device backup via libimobiledevice `idevicebackup2`
(iTunes/Finder-format backup on the PC), then parse `Manifest.db` to locate
WhatsApp app-container files by hashed paths and reassemble media/databases —
tools like WhatsApp Chat Exporter prove chat-DB parsing from such backups, but a
faithful full-media mirror (hashed names, missing-file reconstruction, backup
password handling, iOS/WhatsApp version fragility) is a research project, not a port.
**v1 ships Android-only**; the wizard shows iOS as "researching — Android supported today"
rather than promising it.

## 10. Open decisions for the builder (defaults chosen — override only with reason logged)

1. Frontend: Svelte 5 + TS + Vite locked (above). CSS: hand-written design tokens from
   UX-DESIGN (no Tailwind required; allowed if tokens preserved).
2. Rust async: std threads + `spawn_blocking` for workers; no Tokio dependency needed v1.
3. Tar extraction: spawn OS tar (Win bsdtar / macOS+Linux bsdtar/GNU tar) streaming
   `adb exec-out`; do not add a Rust tar-stream reader in v1 (parity with proven method).
4. Auto-update: none in v1 (manual download from Releases; document in About).
5. Exact bundle targets: Windows NSIS `.exe` first; MSI optional. macOS DMG (arm64+x64
   or universal if builder supports). Linux AppImage primary + `.deb`.
