#!/usr/bin/env bash
# Fetch bundled ADB (macOS/Linux) into tools/adb/<platform>/.
# Source: official Android platform-tools from dl.google.com.
# Idempotent: skips if a working adb is already present (use --force to refetch).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64)  PLAT=macos-arm64;  ZIPNAME=platform-tools-latest-darwin.zip ;;
  Darwin-x86_64) PLAT=macos-x64;    ZIPNAME=platform-tools-latest-darwin.zip ;;
  Linux-x86_64)  PLAT=linux-x64;    ZIPNAME=platform-tools-latest-linux.zip ;;
  *) echo "Unsupported platform: $(uname -s)-$(uname -m)" >&2; exit 1 ;;
esac
DEST="$ROOT/adb/$PLAT"
ADB="$DEST/adb"
if [ -x "$ADB" ] && [ "${1:-}" != "--force" ]; then
  "$ADB" version
  echo "adb already present at $DEST (use --force to refetch)."
  exit 0
fi
DOWNLOADS="$ROOT/_downloads"
EXTRACT="$DOWNLOADS/extracted"
mkdir -p "$DEST" "$DOWNLOADS" "$EXTRACT"
echo "Downloading $ZIPNAME..."
curl -fL "https://dl.google.com/android/repository/$ZIPNAME" -o "$DOWNLOADS/$ZIPNAME"
unzip -qo "$DOWNLOADS/$ZIPNAME" -d "$EXTRACT"
cp "$EXTRACT/platform-tools/adb" "$DEST/adb"
chmod +x "$DEST/adb"
# Ship the platform-tools license beside adb (AOSP NOTICE.txt).
if [ -f "$EXTRACT/platform-tools/NOTICE.txt" ]; then cp "$EXTRACT/platform-tools/NOTICE.txt" "$DEST/NOTICE.txt"; fi
"$ADB" version
echo "Bundled ADB ready: $DEST"
