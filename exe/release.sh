#!/usr/bin/env bash
# Builds what a Release carries of the game's own program:
#   <out>/<identity>-<version>-windows.zip   the folder of exe/windows.sh
#   <out>/<identity>-<version>.love          the package itself: it runs with
#                                            LOVE 11.5 on any system, and is
#                                            the whole source of the program
#   <out>/sha256sums-exe.txt                 the sha256 of each
#
#   exe/release.sh [<out dir>]     (default: dist-exe/)
#
# Nothing is tagged, uploaded or published: docs/dev/releasing.md.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-dist-exe}"
mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
VERSION="$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' "$ROOT/adv_across_the_sea/manifest.json" | head -1)"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

package() {
  local folder identity
  folder="$("$ROOT/exe/windows.sh" "$WORK" | tail -1)"
  identity="$(sed -n 's/.*identity = "\([^"]*\)".*/\1/p' "$WORK/tree/src/own/Variant.lua")"
  rm -f "$OUT/$identity-$VERSION-windows.zip"
  (cd "$(dirname "$folder")" && zip -q -9 -r -X "$OUT/$identity-$VERSION-windows.zip" "$(basename "$folder")")
  cp "$WORK/game.love" "$OUT/$identity-$VERSION.love"
}

if [ -n "$(git -C "$ROOT" status --porcelain)" ]; then
  echo "warning: uncommitted changes go into these files" >&2
fi
package
(cd "$OUT" && sha256sum ./*-"$VERSION"-windows.zip ./*-"$VERSION".love | sed 's| \./| |' > sha256sums-exe.txt)
cat "$OUT/sha256sums-exe.txt"
echo "from $(git -C "$ROOT" rev-parse HEAD)"
