# tools/ — bundled ADB (the only external tool the app ships)

End users must **never** need to install the Android SDK: the installer bundles ADB.
This folder is where the build fetches it from — per platform, from Google's official
platform-tools archives (`https://dl.google.com/android/repository/`):

| Folder | Contents | Source zip |
|---|---|---|
| `adb/windows-x64/` | `adb.exe`, `AdbWinApi.dll`, `AdbWinUsbApi.dll`, `NOTICE.txt` | `platform-tools-latest-windows.zip` |
| `adb/macos-arm64/` (+ `macos-x64/`) | `adb`, `NOTICE.txt` | `platform-tools-latest-darwin.zip` |
| `adb/linux-x64/` | `adb`, `NOTICE.txt` | `platform-tools-latest-linux.zip` |

## Fetch them

```powershell
# Windows (verified on the author's laptop, 2026-12-23):
./tools/fetch-tools.ps1            # add -Force to re-download
./tools/adb/windows-x64/adb.exe version
```
```bash
# macOS / Linux:
./tools/fetch-tools.sh
./tools/adb/<platform>/adb version
```

Scripts are idempotent (skip when a working `adb` is already present unless `-Force`
PowerShell / `--force` sh), download into `tools/_downloads/` (git-ignored), and extract
only ADB (+ Windows DLLs) plus the platform-tools `NOTICE.txt` (AOSP license, shipped
with the binaries — the fetch is executable, run `./tools/fetch-tools.sh` on macOS/Linux).
The binaries themselves are **git-ignored** — CI runs the same fetch script on each OS
runner before `tauri build`, mirroring them into the app as Tauri `bundle.resources`.

## Runtime resolution (app)

1. Bundled resource `tools/adb/<platform>/adb[.exe]` (shipped in the installer) ← default
2. `WA_BUNDLED_ADB` env override (development)
3. `adb` on `PATH` (developer machines)

The resolved path + `adb version` output is shown in the app's About panel.
Platform-tools versions should match across OSes within a release; record the fetched
version in the release notes. macOS Gatekeeper: sign the bundled `adb` with the same
Developer ID as the app during CI, or document the one-time allow step if unsigned.
