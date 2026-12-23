# Fetch bundled ADB (Windows x64) into tools/adb/windows-x64/.
# Source: official Android platform-tools from dl.google.com.
# Idempotent: skips if a working adb.exe is already present (use -Force to refetch).
param([switch]$Force)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Dest = Join-Path $Root 'adb\windows-x64'
$Adb = Join-Path $Dest 'adb.exe'
if ((Test-Path $Adb) -and -not $Force) {
    & $Adb version
    Write-Host "adb already present at $Dest (use -Force to refetch)."
    exit 0
}
$Downloads = Join-Path $Root '_downloads'
$Extract = Join-Path $Downloads 'extracted'
New-Item -ItemType Directory -Force -Path $Dest, $Downloads, $Extract | Out-Null
$Zip = Join-Path $Downloads 'platform-tools-latest-windows.zip'
Write-Host 'Downloading platform-tools (Windows)...'
Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' -OutFile $Zip
Expand-Archive -Path $Zip -DestinationPath $Extract -Force
foreach ($Name in @('adb.exe', 'AdbWinApi.dll', 'AdbWinUsbApi.dll')) {
    Copy-Item (Join-Path $Extract "platform-tools\$Name") (Join-Path $Dest $Name) -Force
}
# Ship the platform-tools license beside adb (AOSP NOTICE.txt).
$Notice = Join-Path $Extract 'platform-tools\NOTICE.txt'
if (Test-Path $Notice) { Copy-Item $Notice (Join-Path $Dest 'NOTICE.txt') -Force }
& $Adb version
Write-Host "Bundled ADB ready: $Dest"
