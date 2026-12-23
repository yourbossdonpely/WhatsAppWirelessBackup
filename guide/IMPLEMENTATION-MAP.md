# Implementation map — WhatsApp Wireless Backup by Don PELY

File/module-level build order (companion to ROADMAP.md phases). Sizes: S ≲ half-day,
M ≲ 2 days, L ≲ a week of builder time (frontend/backend split in the Size column).
"Gate" = PRODUCT-SPEC acceptance gate that proves the row.

## Execution (gated rule — sub-agents first, PRODUCT-SPEC G13/NF6)

Complex work **must** spawn sub-agents (one per independent workstream below); the lead
agent integrates, reviews, and owns every gate. Simple single-step work (one file, one
command, one fix) runs solo. Never execute independent rows serially to save spawns.

| Phase | Spawn in parallel (examples) | Lead retains |
|---|---|---|
| 0 | design-shell frontend ∥ scaffold/CI skeleton | token fidelity, window chrome |
| 1 | devices/pairing backend ∥ connection wizard UI | serial-selection safety (G2) |
| 2 | state+diff ∥ pull workers ∥ tar finisher ∥ dashboard frontend | engine semantics, resume correctness |
| 3 | verify engine ∥ report-card UI | count/hash truth |
| 4+5 | keyvault backend ∥ sync-set builder ∥ key UI | custody invariants (NF5) |
| 6 | restore backend ∥ key-display/QR UI | WhatsApp-closed gate, completion flow |
| 7 | chaos/perf tests ∥ accessibility pass | gate evidence |
| 8 | per-OS CI jobs (parallel matrix) ∥ release notes | signing/secrets, Windows-first publish |

## A. Scaffold & design shell — Phase 0

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| A1 | Tauri 2 app scaffold (Rust + Svelte/TS/Vite, transparent window, single-instance) | `package.json`, `src-tauri/{Cargo.toml,tauri.conf.json,src/main.rs,src/lib.rs}`, `src/routes/+page.svelte` | M | builds/runs window |
| A2 | Design tokens port (green-accent override + contrast re-measure test) | `src/lib/design/tokens.css` (from `assets/design-reference/…/tokens.css`), `src/lib/design/` contrast test script adapted from reference method | S | G8 |
| A3 | Window chrome: traffic lights (PNGs in `static/traffic/`), pill header, mesh shell | `src/lib/components/Titlebar.svelte`, `TrafficLights.svelte`, `src/lib/design/mesh.css` (in tokens.css) | M | G8 screenshots |
| A4 | Icon generation from `assets/logo.svg` (1024 PNG → `tauri icon`) | `assets/icon-1024.png`, `src-tauri/icons/*` (generated) | S | taskbar/dock crisp |
| A5 | Bundled-adb resolution + About panel (path, version) | `src-tauri/src/adb_paths.rs`, Settings/About UI | S | G6 (PATH-cleared run) |

## B. Device connection — Phase 1

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| B1 | `adb devices -l` parser + device picker model (state must be `device`) | `src-tauri/src/devices.rs` | S | G2 |
| B2 | Wireless pairing (`adb pair`/`connect`, mDNS list, manual IP entry) + wired detect | `src-tauri/src/pairing.rs`, wizard step UI | M | pair on real Android 11+ device |
| B3 | Serial-refresh poller (any-form SM-*, ≤600 s, 10 s cadence) shared by all commands | `src-tauri/src/devices.rs::wait_for_selected` | S | G4 (chaos, Phase 7) |

## C. Transfer engine — Phase 2 (+ sync in Phase 5)

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| C1 | State store: `state.json` schema, atomic save w/ PermissionDenied retry, claim/finish lock | `src-tauri/src/state.rs` (schema = ARCH §4.3) | S | kill-process-mid-save test |
| C2 | Discovery: personal/business roots, folder enumeration incl. dot-folders/`.nomedia` | `src-tauri/src/discovery.rs` | M | matches phone `find` on test device |
| C3 | Diff (phone vs dest trees: relpath+size+mtime) | `src-tauri/src/diff.rs` | M | zero-change diff = empty copy set |
| C4 | Parallel pull workers (3): `adb pull` per file, mismatched replace, progress events, folder count-verify → DONE | `src-tauri/src/engine.rs`, `src-tauri/src/events.rs` | L | seed smoke (Phase 2 gate) |
| C5 | Tar finisher: `adb exec-out tar` streaming for Voice Notes/`.Shared` first seed; Video-root via Phase-2 whole-`Video` diff-pull (`-T` list fallback only), OS tar per platform | `src-tauri/src/tar_finisher.rs` | M | Voice Notes/.Shared seed byte-count match |
| C6 | Space gate: phone total (walk) vs destination free; hard refuse with numbers | `src-tauri/src/engine.rs` preflight + wizard UI | S | G3 |
| C7 | GUI dashboard: folder rows, overall %, speed/ETA from completed bytes (never free-space) | `src/lib/components/Dashboard.svelte`, `FolderRow.svelte`, `stores/progress.ts` | L | screenshot parity (G8) |
| C8 | Console pane: same event lines as CLI, copy/save log, autoscroll toggle | `src/lib/components/ConsolePane.svelte` | M | GUI≡CLI line diff in test |

## D. Verification — Phase 3

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| D1 | Whole-tree + per-folder counts/bytes (phone `find` vs dest walk) | `src-tauri/src/verify.rs` | M | seeded test tree PASS |
| D2 | DB SHA-256 spot-check + NTFS collision notes in report | `src-tauri/src/verify.rs` (sha2 crate) | S | G8-report |
| D3 | Report card UI + CLI `verify` | `src/lib/components/VerifyReport.svelte`, `src-tauri/src/cli.rs` | M | report screenshots light/dark |

## E. E2E key vault — Phase 4

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| E1 | Wizard key step: guided WhatsApp path, masked validated entry (key64 regex / password+confirm), skip-with-warning | `src/lib/components/wizard/KeyStep.svelte` | M | G12 (banner) + invalid-format rejection |
| E2 | Storage: OS keyring (`keyring` crate) + owner-only `<install-dir>/e2e-backup-key.txt` (ACL/0600, git-ignored name) | `src-tauri/src/keyvault.rs` | M | G10 round-trip |
| E3 | Settings → Encryption key: status, Show/Copy/QR (`qrcode` crate), Replace, Forget (both stores) | `src/lib/components/KeyDisplay.svelte`, `QrCode.svelte` | M | G10 |

## F. Incremental sync — Phase 5

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| F1 | Sync diffs every seeded folder by default (Databases, Voice Notes, `.Shared` included; `--include-all` accepted/emphasis, forces the full set on a seed run) | `src-tauri/src/engine.rs` set-builder | S | G5 (add-2-files proof) |
| F2 | Scheduler examples verified (Task Scheduler / cron / launchd → CLI `sync`) | `guide/SYNC-MODE.md` examples + CI smoke | S | headless sync on clean profile |

## G. Restore — Phase 6

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| G1 | Reverse-diff push (skip identical on phone, no-delete), pidof WhatsApp gate for Databases | `src-tauri/src/restore.rs` | M | post-push phone counts match |
| G2 | Completion flow: key+QR display screen (auto-mask 60 s), WhatsApp handover checklist, "restored ✓" acknowledgement capture | `src/lib/components/RestoreFlow.svelte`, reuse `KeyDisplay.svelte` | M | G11 throwaway-account smoke |

## H. Hardening & release — Phases 7–8

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| H1 | Chaos suite: Wi‑Fi kill, IP change, sleep, laptop sleep — scripted, logged | `scripts/chaos-tests.*` (dev-only, not shipped) or CI manual checklist | M | G4 full |
| H2 | Perf: zero-change diff timing on 210k-file tree; long-transfer stall handling | bench notes in `docs/`/release notes | S | documented sync-floor time |
| H3 | CI matrix: fetch-tools per OS → `tauri build` → bundle (NSIS/DMG/AppImage+deb) → smoke → checksums | `.github/workflows/release.yml` | L | G1/G6/G7 per OS |
| H4 | Signing: Win Authenticode (if cert), macOS Developer ID + notarization, Linux checksums | CI secrets + BUILD.md §5/§6 steps | M | G9 |

## I. iOS spike — Phase 9 (separate track, ARCHITECTURE §9.3)

| # | Deliverable | Files | Size | Gate |
|---|---|---|---|---|
| I1 | Unencrypted-backup extraction spike (Manifest.db → WhatsAppSMB/shared domains → mirror) | spike branch only, throwaway until criteria pass | L | Spike-1 criteria (§9.3) |
| I2 | Encrypted-backup keybag unwrap in Rust (test vectors from own backup) | spike branch | L | Spike-2 criteria |
| I3 | Incremental re-extraction diff → only then enable iOS wizard card | `src-tauri/src/ios_backup.rs` (new module) | M | Spike-3 criteria |

## Dependency spine (critical path)

A → B → C1–C6 → D → (E ∥ F) → G → H.  
Everything else (A2–A5 design polish, F2 scheduler docs, I-track) hangs off that spine
and must never block it. If time forces cuts, cut in this order: I-track → H2 perf
extras → F2 scheduler examples → G2 QR niceties (key text remains) — never D (verification),
B3 (serial refresh), or C1 (state integrity).
