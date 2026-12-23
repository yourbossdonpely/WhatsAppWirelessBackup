# Roadmap — WhatsApp Wireless Backup by Don PELY

Build **in this order**. Each phase ends at its gate; do not start the next phase's
backend work until the gate passes (frontend stubs ahead of their backend phase are
fine, clearly labelled). Windows is the first release target at every phase boundary;
macOS/Linux parity is proven at Phase 8 (release) using the same code paths.

**Execution rule (gate, owner-mandated):** use sub-agents wherever work can be
parallelised — **mandatory for complex/multi-part tasks** (spawn one per independent
workstream; the lead integrates and owns every gate), optional only for simple
single-step tasks. No slow serial execution of independent work; the work must move
100× fast. Suggested spawns per phase are in IMPLEMENTATION-MAP §Execution; spawn
decisions are logged with each phase's gate evidence (PRODUCT-SPEC G13).

## Phase 0 — Foundation & design shell (importance: everything sits on this)

- [ ] Scaffold: Tauri 2 + Rust + Svelte 5/TS/Vite (`pnpm create tauri-app` pattern),
      custom titlebar (`decorations: false`, transparent window), single-instance lock plugin.
- [ ] Port design system: copy `assets/design-reference/muse-frosted-glass/tokens.css`
      → `src/lib/design/tokens.css` with the WhatsApp-green accent override
      (UX-DESIGN §1.1), traffic PNGs → `static/traffic/`, mesh backdrop, light+dark themes.
- [ ] App shell: `.mg-window` floating shell (14px inset), pill header, traffic lights
      top-left mac order (close/minimize/zoom, 14px art in 46×48 hits, hover glyphs).
- [ ] Icon: export `assets/logo.svg` → 1024 PNG → `pnpm tauri icon`; wire OS icons.
- [ ] `tools/fetch-tools.ps1/.sh` run in dev + CI (bundled ADB resolution §ARCH-5).
**Gate G8 (partial):** shell screenshots light+dark match reference tokens; no square corners.

## Phase 1 — Device connection (importance: blocking — nothing copies without it)

- [ ] `adb.rs`: resolve bundled adb → `WA_BUNDLED_ADB` → PATH; `devices -l` parser
      (state column must be `device`; ignore `offline`), model/serial selection UI.
- [ ] Wireless pairing wizard backend: `adb pair` + `adb connect`, mDNS service
      discovery list, manual IP:port entry; wired: USB present + RSA prompt guidance.
- [ ] Serial-refresh poller: wait for any-form selected-model device (≤600 s/attempt,
      10 s cadence), never cache a serial across reconnects.
**Gate G2:** two devices attached → only the selected serial is ever addressed.

## Phase 2 — Seed transfer engine (the core value)

- [ ] `state.rs`: shared state file (per-folder DONE/STARTED/FAILED, atomic save with
      replace-retry — ARCHITECTURE §4.3), force-redo by deleting a key.
- [ ] Discovery: enumerate `<pkg>/<Inner>/` + `Media/` (incl. dot-folders, `.nomedia`)
      for personal **and** business roots; destination mirror + free-space gate (exact numbers).
- [ ] Diff/pull workers: 3 parallel folder workers, per-file `adb pull`, skip-identical
      (size+mtime), mismatched-partial replace, per-folder count verification → DONE.
- [ ] Tar finisher: Voice Notes + `.Shared` streamed once on first seed (`adb exec-out tar` → OS tar);
      Video-root via Phase-2 whole-`Video` diff-pull after Sent/Private (tar `-T` fallback only; never `--no-recursion`).
- [ ] Progress events → GUI (left) + console (right) parity; CLI `backup` command.
**Gate:** seed a real 150 GB-class tree (or 20 GB synthetic) end-to-end with a mid-run
Wi-Fi kill → resume completes, identical files skipped, counts match (PRODUCT G4/G5-lite).

## Phase 3 — Verification report (trust before sync/restore build on it)

- [ ] Whole-tree totals (phone find count + bytes vs destination walk), per-folder compare.
- [ ] DB SHA-256 spot-check (close-WhatsApp guidance), NTFS name-collision notes in report.
- [ ] Report card UI + CLI `verify` command; exit codes per ARCHITECTURE §7.
**Gate G8 (full):** light+dark screenshots of every screen audited vs design reference.

## Phase 4 — E2E key vault (small, protects everything after it)

- [ ] Wizard step: guided key/password collection (masked, validated, skip-with-warning),
      first-open ⚠️ prerequisite banner persistence (UX-DESIGN §3).
- [ ] Storage: OS keyring primary + owner-only `<install-dir>/e2e-backup-key.txt`
      (git-ignored pattern already in repo `.gitignore`); never log/state/commit the secret.
- [ ] Settings → Encryption key: status, Show/Copy/QR (qrcode crate), Replace, Forget.
**Gate G10** key round-trip (save → restart → Show/Copy/QR identical → Forget removes both copies).

## Phase 5 — Permanent incremental sync

- [ ] Sync diffs every seeded folder by default (Databases + Voice Notes + `.Shared` included;
      `--include-all` accepted/emphasis). Unseeded folders auto-seed on first sync
      (large via pull, tiny via tar stream first seed, then per-file sync).
- [ ] Sync report (new files/GB per folder, DB rotated re-pulled), scheduler examples tested
      (Windows Task Scheduler / cron / launchd one-liners from SYNC-MODE.md).
**Gate G5:** add one photo + one voice note on the phone → sync pulls exactly those (+ rotated DB).

## Phase 6 — Restore to phone (Android)

- [ ] Reverse-diff push (skip identical on phone, no-delete), WhatsApp-running gate
      (pidof check refuses Databases pushes), post-push phone counts.
- [ ] Guided handover checklist + completion screen: E2E key + QR display
      (masked-by-default, 60 s auto-mask), "WhatsApp restored it" confirmation capture.
- [ ] CLI `restore` (key printed only with explicit `--show-key`).
**Gate G11:** throwaway-account smoke test (seed → wipe/reinstall → push → WhatsApp offers
restore → chats present → key prompt satisfied from the completion screen).

## Phase 7 — Hardening (chaos + performance, before any release tag)

- [ ] Chaos: Wi-Fi kill at random minutes ×3 runs; IP change mid-run; phone sleep mid-run;
      laptop sleep mid-run. All resume without re-pulling identical files or corrupting state.
- [ ] Perf: 210k-file tree listing/diff timings at zero-change (the sync floor cost);
      long-transfer stall behaviour on Y / external drives; TX/RX rates shown honestly.
- [ ] Accessibility pass: keyboard-only wizard, focus rings, reduced-motion/transparency,
      console copy/save-log.
**Gate G4 (full):** chaos matrix green on Windows; spot-checked on macOS/Linux.

## Phase 8 — Release pipeline (Windows first, then macOS, then Linux)

- [ ] CI matrix (per-OS runners): fetch-tools → build → bundle → smoke (G1/G6/G7 per OS).
- [ ] Signing: Windows Authenticode if cert available (else documented SmartScreen step);
      macOS Developer ID + notarization; Linux checksums. Secrets in CI only.
- [ ] Tag `v1.0.0` only after Windows smoke passes; publish Windows assets first,
      then macOS DMG + Linux AppImage/DEB + `SHA256SUMS.txt`; repo About/topics final check.
**Gates G1/G6/G7/G9** per PRODUCT-SPEC.

## Phase 9 — iOS spike (separate track, after v1.0 — ARCHITECTURE §9.3)

- [ ] Spike 1 unencrypted local-backup extraction (test iPhone) → Spike 2 encrypted
      (Rust keybag unwrap) → Spike 3 incremental re-extraction. Each with pass criteria;
      iOS UI stays disabled until Spike 1 passes on a real device.

## Critical path (why this order)

`0 shell → 1 connection → 2 seed → 3 verify → 5 sync → 6 restore → 8 release`
(4 key-vault can land any time after 1 and must precede 6; 7 hardening gates 8;
9 iOS never blocks 0–8). Anything skipped re-opens as rework: e.g. restore before
verification would push unverified backups; sync before seed-complete would
per-file-pull 112k voice notes for hours (the measured trap this roadmap avoids).
