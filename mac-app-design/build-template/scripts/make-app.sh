#!/bin/sh
# Assembles dist/$APP.app from a release build. Usage: make-app.sh <bin-path>
# Needs Resources/Info.plist (CFBundleExecutable = $APP; __VERSION__ is replaced
# by $VERSION, else the latest git tag, else 1.0). Resources/AppIcon.icns optional.
set -eu
BIN="$1"
: "${APP:?set APP}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist/$APP.app"
VERSION="${VERSION:-$(git -C "$ROOT" describe --tags --abbrev=0 2>/dev/null | sed 's/^v//' || true)}"
VERSION="${VERSION:-1.0}"
if [ -d "$OUT" ]; then chmod -R u+w "$OUT"; rm -rf "$OUT"; fi
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"
cp "$BIN/$APP" "$OUT/Contents/MacOS/$APP"
sed "s/__VERSION__/$VERSION/g" "$ROOT/Resources/Info.plist" > "$OUT/Contents/Info.plist"
# Build stamp (show it in Settings › About if you like).
COMMIT="$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || true)"
if [ -n "$COMMIT" ] && [ -n "$(git -C "$ROOT" status --porcelain 2>/dev/null)" ]; then COMMIT="$COMMIT-dirty"; fi
plutil -insert BuildTime -string "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$OUT/Contents/Info.plist"
plutil -insert GitCommit -string "$COMMIT" "$OUT/Contents/Info.plist"
if [ -f "$ROOT/Resources/AppIcon.icns" ]; then cp "$ROOT/Resources/AppIcon.icns" "$OUT/Contents/Resources/"; fi
# SwiftPM resource bundles. Bundle.module only looks beside the .app, so the app
# must check Contents/Resources first (see Icons.swift resourceBundle()).
for b in "$BIN"/*.bundle; do
  case "$(basename "$b")" in *Tests.bundle) continue ;; esac
  [ -e "$b" ] && ditto "$b" "$OUT/Contents/Resources/$(basename "$b")"
done
codesign --force --deep --sign - "$OUT"
echo "built $OUT ($VERSION${COMMIT:+, $COMMIT})"
