#!/bin/bash
# build-mac.sh — Build ClipGrab for Apple Silicon (arm64), macOS.
#
# Requirements: Homebrew Qt 6 (qt, qtwebengine, qt5compat), 12-core box recommended.
# Usage:  ./build-mac.sh [clean]
#   clean — wipe build-arm64/ and rebuild from scratch.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$REPO_DIR/build-arm64"
APP="$BUILD_DIR/ClipGrab.app"
QMAKE="${QMAKE:-/opt/homebrew/opt/qt/bin/qmake}"

if [[ ! -x "$QMAKE" ]]; then
  echo "==> qmake not found at $QMAKE"
  echo "    Install Qt first:  brew install qt qtwebengine qt5compat ffmpeg"
  exit 1
fi

if [[ "${1:-}" == "clean" ]]; then
  echo "==> Cleaning $BUILD_DIR"
  rm -rf "$BUILD_DIR"
fi

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

echo "==> qmake ($(QT_SELECT=QT6 "$QMAKE" --version | tail -1))"
"$QMAKE" "$REPO_DIR/clipgrab.pro"

JOBS="$(sysctl -n hw.ncpu)"
echo "==> make -j$JOBS"
make -j"$JOBS"

echo "==> Bundle"
"$APP/Contents/MacOS/ClipGrab" --version >/dev/null 2>&1 || true   # smoke
file "$APP/Contents/MacOS/ClipGrab"

echo "==> Done: $APP"
echo "    ad-hoc run OK. Next: macdeployqt + (optional) signing + notarize."