#!/bin/sh
# Installs dist/$APP.app into /Applications and relaunches it: quits the running
# copy, ejects mounted $APP disk images (so an old build isn't launched from one),
# replaces the installed app.
set -eu
: "${APP:?set APP}" "${BUNDLE_ID:?set BUNDLE_ID}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/dist/$APP.app"
DEST="/Applications/$APP.app"
[ -d "$SRC" ] || { echo "build first: make app"; exit 1; }

osascript -e "tell application id \"$BUNDLE_ID\" to quit" >/dev/null 2>&1 || true
sleep 1
pkill -x "$APP" >/dev/null 2>&1 || true

for vol in /Volumes/"$APP"*; do
  [ -d "$vol" ] && hdiutil detach "$vol" -quiet >/dev/null 2>&1 && echo "ejected $vol"
done

if [ -d "$DEST" ]; then chmod -R u+w "$DEST"; rm -rf "$DEST"; fi
ditto "$SRC" "$DEST"
echo "installed $DEST"
open "$DEST"
