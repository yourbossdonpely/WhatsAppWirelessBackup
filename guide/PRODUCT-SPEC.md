# Product spec — WhatsApp Wireless Backup by Don PELY

## Vision

Anyone with a WhatsApp backup problem gets a one-installer, one-wizard answer:
pick WhatsApp or WhatsApp Business, connect the phone (Wi‑Fi preferred), pick a
destination — and your chats' media and databases are copied, verified, and kept
in sync forever after by pressing one button.

## Goals / non-goals / anti-goals

**Goals:** (1) full first backup of the WhatsApp media tree incl. Databases;
(2) minutes-long incremental syncs afterwards; (3) resumable through drops,
sleep, and IP changes; (4) GUI + identical CLI; (5) Windows/macOS/Linux installers
with bundled ADB — zero developer-tool installs for end users.

**Non-goals (v1):** iOS support/restore (research track, ARCHITECTURE §9/§11.3);
cloud anything; exact-mirror deletion sync; scheduling daemon
built-in (CLI is schedulable by the OS instead). (Android restore *is* in v1 — F12.)

**Anti-goals (failures even if it "works"):** silently skipping files; overwriting
the wrong WhatsApp's tree; deleting destination files without an explicit mode;
requiring Python/scrcpy/Termux/SDK installs; phoning home; promising speeds the
transport can't deliver.

## Functional requirements

- **F1 App-kind choice:** Personal (`com.whatsapp`/`WhatsApp`) vs Business
  (`com.whatsapp.w4b`/`WhatsApp Business`), remembered, switchable in Advanced.
- **F2 Connection:** wireless pairing wizard (code entry, mDNS/connect, device list)
  and wired USB; explicit serial selection; re-detect serial every attempt.
- **F3 Destination + space gate:** folder picker; computed phone total vs destination
  free space shown before start; hard refuse when insufficient (exact numbers).
- **F4 Seed:** large folders via parallel per-file pull (incl. Databases);
  Voice Notes/`.Shared` via one tar stream each (first seed only);
  Video-root via Phase-2 whole-Video diff-pull after Sent/Private DONE
  (tar `-T` find-list is fallback only) — never `--no-recursion` on the Video directory.
- **F5 Sync:** diff-all-folders (incl. Databases/Voice Notes/`.Shared`), pull only
  missing/changed (size+mtime), no `--del` semantics.
- **F6 Resume/retries:** state file shared across runs; per-folder ≤3 attempts with
  serial-refresh polling waits (≤600 s); identical files skipped on every resume.
- **F7 Progress parity:** GUI progress and console lines come from the same event
  stream; CLI prints the same lines; `--dry-run` previews the copy set.
- **F8 Verification report:** per-folder + whole-tree counts (and bytes), DB hash
  spot-check, NTFS name-collision notes; exit/report states PASS/FAIL per folder.
- **F9 Installer:** GPL agreement page → install-dir choice → shortcuts; bundled ADB
  resolved from app resources; uninstall leaves the user's backup folder untouched.
- **F10 Identity:** display name **WhatsApp Wireless Backup by Don PELY** in installer
  headers, window title, About; logo (`assets/logo.svg`) centered in README + wizard hero.
- **F11 E2E key custody:** first-run wizard step (ARCHITECTURE §11.1) collects the
  WhatsApp end-to-end backup key (64-hex) or password with guided in-WhatsApp steps;
  stored in OS keychain **and** owner-only `e2e-backup-key.txt` in the install dir;
  Settings can show (masked-by-default)/copy/QR-display/replace/forget it. Never logged.
- **F12 Restore (Android):** push a PC backup back to the phone (reverse diff, no-delete,
  WhatsApp-closed gate for Databases), verify counts on the phone, then walk the user
  through WhatsApp's own restore and display the E2E key + QR code on completion
  (ARCHITECTURE §11.3). iOS restore is not offered in v1.
- **F13 First-open prerequisite warning:** iPhone path opens with the ⚠️ banner
  (UX-DESIGN §3): turn OFF WhatsApp in-app E2EE encrypted backup before the local
  Finder/Apple Devices backup; Android path shows the save-your-key reminder until
  a key is saved or skip-with-warning acknowledged. Dismissal persists in app-data.

## Non-functional requirements

- **NF1** No Python, scrcpy, Termux, or Android SDK required by end users or by the
  shipped app (ADB is bundled; the Rust backend spawns it directly).
- **NF2** Everything buildable from this repo + `tools/fetch-tools.*` on a clean
  machine per OS (BUILD.md); no tooling or scratch files outside the repo folder.
- **NF3** Privacy: LAN/USB only, no telemetry/accounts/update checks in v1.
- **NF4** Performance honesty: UI shows measured per-file/aggregate rates; docs state
  measured rates and the USB path for full speed (see guide/SYNC-MODE.md timing notes).
- **NF5** E2E key custody: key/password only in OS keychain + owner-only install-dir
  file; never in state/logs/git/console (masked at most); repo `.gitignore` blocks
  `e2e-backup-key.txt` so a key file can never be committed.
- **NF6 Execution speed rule (gated):** complex or multi-part work MUST be parallelised
  with sub-agents — one spawned agent per independent workstream (frontend shell, device
  backend, transfer engine, key vault/restore, CI/release, docs/QA audits), lead agent
  integrates and owns all gates. Simple/single-step tasks may run solo. Sequential solo
  execution of parallelisable work is a defect; spawn decisions are logged with gate evidence.

## Acceptance gates (all must pass before tagging v1.0.0)

- **G1** Clean-machine install smoke test per OS (Win/mac/Linux): wizard → pair/connect → tiny-folder seed → verify report PASS.
- **G2** Wrong-device guard: with two ADB devices attached, backup touches only the selected serial's WhatsApp tree.
- **G3** Space gate: destination with < phone-total free is refused with exact numbers; sufficient destination proceeds.
- **G4** Drop/resume: kill Wi‑Fi mid-folder → run waits, reconnects (new serial form OK) → completes without re-pulling identical files (log shows skips) and without losing banked files.
- **G5** Incremental proof: after seed, add one photo + one voice note on the phone → sync pulls exactly those (+ any rotated DB), listing other folders as skipped/identical.
- **G6** Bundled ADB: app works with `PATH` cleared of system adb (resources-resolved binary prints version in About).
- **G7** Installer: license page precedes install; install-dir choice honored; uninstall removes app, backup folder intact.
- **G8** Visual: frosted-glass titlebar/traffic-lights render acceptably on all three
  WebViews (fallback tokens engaged where backdrop-filter is unavailable); logo crisp at 16–180 px;
  light+dark screenshots audited against `assets/design-reference/` tokens (no square
  corners; 14px/12px alignment rhythm; accent contrast re-measured after green swap).
- **G9** Release hygiene: Windows assets published **first**, then macOS/Linux;
  SHA256SUMS for all assets; repo About/topics current; LICENSE + NOTICE present (GPL‑3.0, Don PELY; NOTICE also covers the bundled platform-tools).
- **G10 Key round-trip:** save key64 → restart app → Settings shows saved (masked) →
  Show/Copy/QR match the original exactly → Forget removes keychain entry *and* file.
- **G11 Restore smoke (throwaway test account only):** seed backup → wipe/reinstall
  WhatsApp on the test phone → Restore push → WhatsApp offers local backup → restored
  chats present; E2EE-key prompt satisfied from the completion screen's key/QR.
- **G12 First-open warning:** fresh install shows the ⚠️ iPhone prerequisite banner
  (E2EE backup OFF) before any iOS action is enabled; acknowledgment persists across restarts.
- **G13 Parallel execution:** every complex task/order in the build shows spawned
  sub-agents per independent workstream (or a logged reason a step is inherently
  sequential); lead integrates + verifies gates. Simple tasks are explicitly exempt
  (single agent) — everything else parallelises. No slow serial work.
