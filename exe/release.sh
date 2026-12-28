#!/usr/bin/env bash
# Builds what a Release carries of the game's own program:
#   <out>/<identity>-<version>-windows.zip   the folder of exe/windows.sh
#   <out>/<identity>-<version>-linux-x86_64.tar.gz
#                                            the folder of exe/linux.sh; a
#                                            tar, so the program stays one
#   <out>/<identity>-<version>.love          the package itself: it runs with
#                                            LOVE 11.5 on any system (a Mac's
#                                            way to play), and is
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
  folder="$("$ROOT/exe/linux.sh" "$WORK" | tail -1)"
  tar -C "$(dirname "$folder")" --owner=0 --group=0 -czf "$OUT/$identity-$VERSION-linux-x86_64.tar.gz" "$(basename "$folder")"
}

if [ -n "$(git -C "$ROOT" status --porcelain)" ]; then
  echo "warning: uncommitted changes go into these files" >&2
fi
package
(cd "$OUT" && sha256sum ./*-"$VERSION"-windows.zip ./*-"$VERSION"-linux-x86_64.tar.gz ./*-"$VERSION".love | sed 's| \./| |' > sha256sums-exe.txt)
cat "$OUT/sha256sums-exe.txt"
echo "from $(git -C "$ROOT" rev-parse HEAD)"
