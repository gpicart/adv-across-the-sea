#!/usr/bin/env bash
# Builds the folder a Windows player unzips and plays from: LOVE's own
# program with the package fused to it, under the game's name and icon.
#
#   exe/windows.sh <out dir> [tale|complete]
#
# Writes <out dir>/windows/<the game's name>/.  Needs what exe/build.sh
# needs, plus curl, unzip and peresed (pip install pe_tools; PERESED may name
# it), which writes the icon and the name into the program.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HERE="$ROOT/exe"
OUT="${1:?usage: exe/windows.sh <out dir> [tale|complete]}"
VARIANT="${2:-tale}"
LOVE_URL="https://github.com/love2d/love/releases/download/11.5/love-11.5-win64.zip"
LOVE_SHA256="ba6e56be2685e53c817749c4a5007f51137136fe5a3ab64920508babc2e74369"
LOVE_FILES=(love.dll lua51.dll SDL2.dll OpenAL32.dll mpg123.dll msvcp120.dll msvcr120.dll)
PERESED="${PERESED:-peresed}"
CREDIT="Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp)"

love_for_windows() {
  local zip="$WORK/love.zip"
  curl -sSfL -o "$zip" "$LOVE_URL"
  echo "$LOVE_SHA256  $zip" | sha256sum -c --quiet -
  unzip -q -j "$zip" -d "$WORK/love"
}

# An .ico as the pieces a program keeps: each picture, and the list of them.
icon_pieces() {
  python3 - "$1" "$WORK/icon" <<'PY'
import struct, sys
data, out = open(sys.argv[1], "rb").read(), sys.argv[2]
count = struct.unpack_from("<H", data, 4)[0]
group = struct.pack("<HHH", 0, 1, count)
for i in range(count):
    entry = struct.unpack_from("<BBBBHHII", data, 6 + 16 * i)
    open("%s/%d.bin" % (out, i + 1), "wb").write(data[entry[7]:entry[7] + entry[6]])
    group += struct.pack("<BBBBHHIH", *entry[:7], i + 1)
open(out + "/group.bin", "wb").write(group)
PY
}

# LOVE's program with our icon and name in place of its own.  Before the
# package is fused to it: peresed writes the file anew and would drop it.
named() {
  local exe="$1" args=() piece commas="${VERSION//./, }, 0"
  mkdir -p "$WORK/icon"; icon_pieces "$HERE/windows/$VARIANT.ico"
  for piece in "$WORK"/icon/[0-9]*.bin; do
    args+=(-R RT_ICON "#$(basename "$piece" .bin)" 1033 "$piece")
  done
  args+=(-R RT_GROUP_ICON "#1" 1033 "$WORK/icon/group.bin")
  for field in "FileDescription=$TITLE" "ProductName=$TITLE" "InternalName=$TITLE" \
      "OriginalFilename=$TITLE.exe" "CompanyName=gpicart" "LegalCopyright=GPLv3. $CREDIT" \
      "FileVersion=$commas" "ProductVersion=$commas"; do
    args+=(-V "$field")
  done
  "$PERESED" "${args[@]}" "$exe" > /dev/null
}

readme() {
  sed -e "s/@TITLE@/$TITLE/g" -e "s/@VERSION@/$VERSION/g" -e "s/@IDENTITY@/$IDENTITY/g" \
    "$HERE/windows/README.txt" | sed 's/$/\r/'
}

command -v "$PERESED" > /dev/null || { echo "error: peresed not found (pip install pe_tools)" >&2; exit 2; }
mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
"$HERE/build.sh" "$OUT" "$VARIANT" > /dev/null
TITLE="$(sed -n 's/.*title = "\([^"]*\)".*/\1/p' "$OUT/tree/src/own/Variant.lua")"
IDENTITY="$(sed -n 's/.*identity = "\([^"]*\)".*/\1/p' "$OUT/tree/src/own/Variant.lua")"
VERSION="$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' "$ROOT/adv_across_the_sea/manifest.json" | head -1)"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
FOLDER="$OUT/windows/$TITLE"
rm -rf "$OUT/windows"; mkdir -p "$FOLDER"
love_for_windows
named "$WORK/love/love.exe"
cat "$WORK/love/love.exe" "$OUT/game.love" > "$FOLDER/$TITLE.exe"
for file in "${LOVE_FILES[@]}"; do cp "$WORK/love/$file" "$FOLDER/"; done
cp "$WORK/love/license.txt" "$FOLDER/LICENSE-LOVE.txt"
cp "$OUT/tree/LICENSE.MD" "$FOLDER/LICENSE-gen1recomp.txt"
cp "$ROOT/LICENSE.md" "$FOLDER/LICENSE.txt"
readme > "$FOLDER/README.txt"
sed -e "s/@TITLE@/$TITLE/g" -e "s/@IDENTITY@/$IDENTITY/g" "$HERE/windows/recomplauncher.json" > "$FOLDER/recomplauncher.json"
"$HERE/check.sh" "$FOLDER"
echo "$FOLDER"
