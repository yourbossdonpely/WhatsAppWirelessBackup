# Build guide — WhatsApp Wireless Backup by Don PELY

Everything needed to build, bundle, and release. **No Python in the shipped app** and
nothing outside this repo folder: tools live in `tools/`, generated output in ignored
build dirs. Windows is the first release target; macOS/Linux follow in the same cycle.

## 1. Prerequisites (per OS, official Tauri 2 requirements)

| OS | Install |
|---|---|
| All | Rust stable (`rustup`), Node.js LTS + `pnpm`, Git |
| Windows | Microsoft Edge WebView2 Runtime (usually preinstalled; installer can bootstrap), Visual Studio C++ Build Tools ("Desktop development with C++") |
| macOS | Xcode Command Line Tools (`xcode-select --install`), Rust (aarch64 + x86_64 targets if shipping both) |
| Linux (Debian/Ubuntu example) | `sudo apt install libwebkit2gtk-4.1-dev libgtk-3-dev libayatana-appindicator3-dev librsvg2-dev build-essential curl wget file libxdo-dev libssl-dev` — see https://v2.tauri.app/start/prerequisites/ for your distro |

Official Tauri prerequisites: <https://v2.tauri.app/start/prerequisites/> ·
Bundling docs: <https://v2.tauri.app/distribute/> (build each OS bundle **on that OS** —
DMG only on macOS, DEB/AppImage only on Linux, NSIS/MSI on Windows).

## 2. Fetch bundled ADB into `tools/` (required before bundling)

```powershell
# Windows (this laptop verified):
./tools/fetch-tools.ps1            # downloads official platform-tools, extracts adb.exe + DLLs
./tools/adb/windows-x64/adb.exe version
```
```bash
# macOS / Linux:
./tools/fetch-tools.sh             # darwin: tools/adb/macos-arm64|macos-x64, linux: tools/adb/linux-x64
./tools/adb/<platform>/adb version
```
Binaries are git-ignored (see `.gitignore`); CI runs the same scripts per-OS.
Layout + version policy: [`tools/README.md`](../tools/README.md).

## 3. App icon

Export `assets/logo.svg` to a 1024×1024 PNG (any SVG rasterizer), then:

```bash
pnpm tauri icon assets/icon-1024.png   # generates icons/ for all platforms
```

## 4. Develop & build

> The app scaffold (`package.json`, `src/`, `src-tauri/`) does **not exist yet** —
> this repo is currently spec + design only (see `guide/BUILDER-PROMPT.md`:
> "NO existing code"). The commands below apply once the Phase-0 scaffold lands
> (see `guide/ROADMAP.md`); there is nothing to run until then.

```bash
pnpm install
pnpm tauri dev        # dev window + hot reload (Rust backend + Svelte frontend)
pnpm tauri build      # release bundle for the host OS
```

`src-tauri/tauri.conf.json` must set (builder — verify, don't guess):
productName **"WhatsApp Wireless Backup by Don PELY"** (full display name
everywhere — installer, window title, About; PRODUCT-SPEC F10), identifier
`com.donpely.whatsappwirelessbackup`, `bundle.resources` mapping the fetched
`tools/adb/<target>` tree, icons from §3, custom titlebar (`decorations: false`)
with the §UX-DESIGN traffic-light controls, window min size + rounded-corner handling.
The in-app About/title always reads **WhatsApp Wireless Backup by Don PELY**.

## 5. Release assets & naming (Windows first, every cycle)

| Asset | Built on | Notes |
|---|---|---|
| `WhatsAppWirelessBackup-Setup-Windows-x64.exe` | Windows runner | NSIS installer: GPL agreement page → install-dir picker → shortcuts. First asset published. |
| `WhatsAppWirelessBackup-macOS-arm64.dmg`, `-macOS-x64.dmg` (or universal) | macOS runner | Signed + notarized before publishing. |
| `WhatsAppWirelessBackup-Linux-x64.AppImage`, `.deb` | Linux (oldest glibc target available, e.g. Ubuntu 22.04) | AppImage carries its deps; note glibc floor in release notes. |

Every release: `SHA256SUMS.txt` for all assets, release notes (what's new, verified on
which Android/WhatsApp versions), About/topics on the repo stay current.
Signing: Windows Authenticode if a certificate is available (else document the
SmartScreen "More info → Run anyway" step in the download section);
macOS Developer ID + notarization is **required** for a frictionless install —
plan lead time/certificates accordingly, never commit signing secrets.

## 6. Verification before publishing (release gates — detail in PRODUCT-SPEC.md)

- [ ] Fresh-install smoke test on each OS (clean VM/user profile): wizard → wireless pair → tiny test folder backup → sync again (0 copied) → disconnect mid-run → resume.
- [ ] Space-check: destination with insufficient free space is refused with exact numbers.
- [ ] Wrong-WhatsApp selection guard: personal vs business paths never cross-write.
- [ ] Bundled ADB resolves from resources with `PATH` cleared (no system adb present).
- [ ] Installer shows GPL agreement + install-dir step; app title/About shows
      "by Don PELY"; uninstaller removes app (destination backup untouched).
- [ ] Logo renders correctly at 16/32/180px (taskbar/dock/tray dark+light).
- [ ] **G10** E2E key round-trip: save key → restart → Show/Copy/QR match exactly → Forget removes keychain entry *and* install-dir file.
- [ ] **G11** Android restore smoke on a throwaway test account: seed → wipe/reinstall WhatsApp → Restore push → WhatsApp offers local backup → chats present, key prompt satisfied from completion screen.
- [ ] **G12** First-open ⚠️ warning (iPhone E2EE-backup-OFF prerequisite) shows before any iOS action; acknowledgment persists across restarts.
- [ ] **G13** Sub-agent execution evidence logged for every complex workstream (spawn decisions recorded with gate evidence; solo only for simple tasks).
