# Builder prompt — paste this to the AI/software that builds the app

```text
Build "WhatsApp Wireless Backup by Don PELY" from the spec in this repo. Work in
C:\dev\appbuilddev\WhatsAppWirelessBackup (adjust root to your checkout). There is
NO existing code — this repo so far contains README.md, LICENSE, NOTICE, assets/logo.svg,
assets/design-reference/ (copied MuseCodeIcon design system),
guide/*.md (the spec), tools/ (ADB fetch scripts + README), and .gitignore. Read in this order:
README.md → guide/PRODUCT-SPEC.md → guide/ROADMAP.md → guide/IMPLEMENTATION-MAP.md →
guide/ARCHITECTURE.md → guide/UX-DESIGN.md → guide/ADB-SETUP.md → guide/SYNC-MODE.md →
guide/BUILD.md. Build in ROADMAP phase order (gates between phases). Then implement exactly:

STACK (locked): Tauri 2 + Rust backend + Svelte 5/TypeScript/Vite frontend (pnpm).
Bundle ADB from tools/adb/<platform>/ via tools/fetch-tools.ps1|sh (run it first);
app resolves bundled adb → WA_BUNDLED_ADB → PATH. No Python, no scrcpy, no Termux,
no Android SDK in the shipped app or its runtime path. Tailwind optional; design
tokens from UX-DESIGN are the source of truth (macOS-27 frosted glass on ALL OSes,
custom titlebar with mac traffic lights top-left, GUI left + console right).

ENGINE (proven semantics in ARCHITECTURE §4 — don't reinvent):
- Wizard: WhatsApp vs WhatsApp Business (com.whatsapp vs com.whatsapp.w4b paths),
  wireless (pairing code) vs wired connection, destination folder + free-space gate.
- Seed: large folders (incl. Databases) per-file parallel pull (3 workers);
  Voice Notes/.Shared via one tar stream each on first seed (adb exec-out tar,
  binary-safe pipe); Video-root via Phase-2 whole-Video diff-pull after
  Sent/Private (tar -T find-list fallback only; NEVER --no-recursion on a directory).
- Sync (GUI Sync now / CLI `sync [--include-all]`): diff every folder (size+mtime), pull only
  missing/changed, Databases included. No --del/mirror-delete in v1.
- State: JSON in app-data (per-folder DONE/STARTED/FAILED, atomic tmp+replace with
  Rust PermissionDenied retries, force-redo = delete key). Downloads resume by skipping
  identical files; per-folder DONE only on exit 0 + phone/local count match.
- Retries: per folder ≤3 attempts; before each, poll `adb devices -l` (≤600 s) for
  any online selected-model device and REFRESH the serial (forms/IPs change).
  Never wait on a stale serial. One engine process at a time (single-instance lock).
- Verification report built in (counts/bytes per folder + whole tree, DB SHA-256
  spot-check); GUI event stream and CLI stdout must be the same lines.
DESIGN (locked): implement UX-DESIGN section 1.1 verbatim from
assets/design-reference/muse-frosted-glass/ (tokens.css + traffic PNGs + DESIGN-SYSTEM
rules copied from the author's MuseCodeIcon — do not invent values; accent swapped
gold→WhatsApp green with contrast re-measured, traffic lights top-left mac order).
Screenshot-verify light+dark on every screen; square interior corners are defects.
E2E KEY + RESTORE (locked, ARCHITECTURE §11 / UX-DESIGN §5): first-run wizard collects
the WhatsApp E2E backup key (64-hex or password) with guided in-WhatsApp steps and an
⚠️ first-open prerequisite warning for iPhone users (turn OFF in-app E2EE backup before
the local backup); store the secret in the OS keychain AND an owner-only
`e2e-backup-key.txt` in the install dir (git-ignored, never logged/committed, masked
everywhere else). Restore (Android v1): reverse-diff push back to the phone
(WhatsApp-closed gate for Databases, post-push counts), then walk the user through
WhatsApp's own restore and display the E2E key + QR code on completion
(masked-by-default Show/Copy, auto-mask 60 s). iOS restore stays out of v1.

RELEASE: Windows first (NSIS .exe via installer: GPL page → install-dir picker),
then macOS DMG (sign+notarize), then Linux AppImage/.deb. Product name everywhere:
"WhatsApp Wireless Backup by Don PELY"; identifier com.donpely.whatsappwirelessbackup;
GPL-3.0 (LICENSE in repo). Generate icons from assets/logo.svg (1024 PNG export →
`pnpm tauri icon`). Repo About/topics per README. Pass PRODUCT-SPEC gates G1–G13
(G13 = sub-agent execution evidence logged per workstream) before tagging v1.0.0. Keep everything you create inside this repo folder
(tools/ for fetched binaries — git-ignored; never commit binaries/secrets/keys).
iOS is research-only in v1 (ARCHITECTURE §9): show an honest "coming later" state,
do not half-implement it.
EXECUTION (locked): use sub-agents wherever possible — mandatory for complex/multi-part
work (one spawned agent per independent workstream: design shell, device backend,
transfer engine, key vault/restore, CI/release, QA audits; lead integrates and owns
all gates). Simple single-step tasks may run solo. Log spawn decisions with each gate
evidence. Never run independent workstreams serially to save spawns — the work must
move as fast as possible.
```

## Why this prompt exists

The spec was distilled from a real 153 GB / 210,704-file backup of the author's
Galaxy S25 Ultra (Dec 2026): every clause above (serial re-detection, poll waits,
removal-phase behaviour, tiny-folder tar exception, no-`--del`, verification) was
paid for with a measured failure. If a choice here looks odd, the guides explain
the evidence — follow the spec, don't relitigate it mid-build.
