#!/usr/bin/env bash
# Builds the folder a Linux player unpacks and plays from: LOVE's own
# AppImage with the package inside, under the game's name and icon.
#
#   exe/linux.sh <out dir>
#
# Writes <out dir>/linux/<the game's name>/.  Needs what exe/build.sh needs,
# plus curl, unsquashfs and mksquashfs (squashfs-tools).  The way is
# gen1recomp's own (its scripts/build.sh): an AppImage runs the program
# inside it, so the package cannot be fused to the file from outside.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HERE="$ROOT/exe"
OUT="${1:?usage: exe/linux.sh <out dir>}"
LOVE_URL="https://github.com/love2d/love/releases/download/11.5/love-11.5-x86_64.AppImage"
LOVE_SHA256="65a673406431eff7167a15a032bf7a2e4ba50108e091eb7b176465831f9b5e00"
NAME="tales-across-the-sea"

love_for_linux() {
  curl -sSfL -o "$WORK/love.AppImage" "$LOVE_URL"
  echo "$LOVE_SHA256  $WORK/love.AppImage" | sha256sum -c --quiet -
}

# Where LOVE's files begin in its AppImage: right after the small program
# that opens it, whose length its own header gives.
files_offset() {
  local image="$1" table entry entries
  table=$(od -An -j40 -N8 -tu8 "$image" | tr -d ' ')
  entry=$(od -An -j58 -N2 -tu2 "$image" | tr -d ' ')
  entries=$(od -An -j60 -N2 -tu2 "$image" | tr -d ' ')
  echo $((table + entry * entries))
}

# LOVE's own name and icons out, ours in.
named() {
  local dir="$1"
  rm -rf "$dir"/*.desktop "$dir/love.svg" "$dir/love.png" "$dir/.DirIcon" \
    "$dir/share/applications" "$dir/share/pixmaps" "$dir/share/mime" "$dir/share/icons"
  cp "$HERE/linux/icon.png" "$dir/$NAME.png"
  cp "$HERE/linux/icon.png" "$dir/.DirIcon"
  printf '%s\n' "[Desktop Entry]" "Type=Application" "Name=$TITLE" "Exec=$NAME" "Icon=$NAME" \
    "StartupWMClass=love" "Categories=Game;" "Terminal=false" > "$dir/$NAME.desktop"
}

# LOVE's start script is told to run the package beside it.
started() {
  local run="$1/AppRun"
  sed -i 's|^#FUSE_PATH="$APPDIR/my_game.love"$|FUSE_PATH="$APPDIR/game.love"|' "$run"
  grep -q '^FUSE_PATH="\$APPDIR/game.love"$' "$run" \
    || { echo "error: LOVE's AppRun is not the one this script knows" >&2; exit 1; }
}

appimage() {
  local love="$WORK/love.AppImage" dir="$WORK/appdir" offset
  offset="$(files_offset "$love")"
  unsquashfs -q -no-xattrs -o "$offset" -d "$dir" "$love" > /dev/null
  cp "$OUT/game.love" "$dir/game.love"
  named "$dir"
  started "$dir"
  mksquashfs "$dir" "$WORK/files" -comp gzip -b 131072 -noappend -all-root -no-xattrs -quiet > /dev/null
  head -c "$offset" "$love" > "$1"
  cat "$WORK/files" >> "$1"
  chmod +x "$1"
}

mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
"$HERE/build.sh" "$OUT" > /dev/null
TITLE="$(sed -n 's/.*title = "\([^"]*\)".*/\1/p' "$OUT/tree/src/own/Variant.lua")"
VERSION="$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' "$ROOT/adv_across_the_sea/manifest.json" | head -1)"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
FOLDER="$OUT/linux/$TITLE"
rm -rf "$OUT/linux"; mkdir -p "$FOLDER"
love_for_linux
appimage "$FOLDER/$NAME.AppImage"
cp "$WORK/appdir/license.txt" "$FOLDER/LICENSE-LOVE.txt"
cp "$OUT/tree/LICENSE.MD" "$FOLDER/LICENSE-gen1recomp.txt"
cp "$ROOT/LICENSE.md" "$FOLDER/LICENSE.txt"
sed -e "s/@TITLE@/$TITLE/g" -e "s/@VERSION@/$VERSION/g" -e "s/@NAME@/$NAME/g" "$HERE/linux/README.txt" > "$FOLDER/README.txt"
"$HERE/check.sh" "$FOLDER"
echo "$FOLDER"
