#!/bin/sh
# Packages dist/$APP.app into dist/$APP.dmg (drag-to-Applications).
set -eu
: "${APP:?set APP}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$(mktemp -d -t "$APP-dmg")"
ditto "$ROOT/dist/$APP.app" "$STAGE/$APP.app"
ln -sfn /Applications "$STAGE/Applications"
hdiutil create -volname "$APP" -srcfolder "$STAGE" -ov -format UDZO "$ROOT/dist/$APP.dmg"
echo "built $ROOT/dist/$APP.dmg"
