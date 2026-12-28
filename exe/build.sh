#!/usr/bin/env bash
# Builds the game's own package: gen1recomp at the pinned commit without its
# launcher, with this mod inside.  See docs/dev/exe-plan.md.
#
#   exe/build.sh <out dir>      writes <out dir>/tree and <out dir>/game.love
#
# Needs git, patch and zip.  No ROM and nothing made from one goes in.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HERE="$ROOT/exe"
OUT="${1:?usage: exe/build.sh <out dir>}"
TREE="$OUT/tree"

# What of the engine the game needs at run time; the rest of its repository
# (its tests, its ports, its docs) stays out.
ENGINE_PARTS=(main.lua conf.lua src data assets LICENSE.MD tools)
# Of its tools, only what the game reads: the lists of what a ROM must hold,
# and the save editor.
TOOLS_KEPT=(-name 'rom_manifest*.json' -o -name save-editor)

paths() { grep -v '^#' "$1" | grep -v '^[[:space:]]*$'; }

engine() {
  "$ROOT/tools/upstream.sh" >&2
  rm -rf "$TREE"; mkdir -p "$TREE"
  git -C "$ROOT/.upstream" archive HEAD "${ENGINE_PARTS[@]}" | tar -x -C "$TREE"
  find "$TREE/tools" -mindepth 1 -maxdepth 1 ! \( "${TOOLS_KEPT[@]}" \) -exec rm -rf {} +
}

without_launcher() {
  local path
  while read -r path; do rm -rf "${TREE:?}/${path%/}"; done < <(paths "$HERE/launcher-files.txt")
}

patched() {
  local diff
  for diff in "$HERE"/patches/*.diff; do
    [ -e "$diff" ] || continue
    patch -s -p1 -d "$TREE" < "$diff"
  done
  if [ -d "$HERE/src" ]; then cp -R "$HERE/src/." "$TREE/src/"; fi
  if [ -d "$HERE/assets" ]; then mkdir -p "$TREE/assets/own"; cp -R "$HERE/assets/." "$TREE/assets/own/"; fi
}

with_mod() {
  mkdir -p "$TREE/mods/adv_across_the_sea"
  (cd "$ROOT/adv_across_the_sea" && tar -c --exclude=./tests .) |
    tar -x -C "$TREE/mods/adv_across_the_sea"
}

packed() {
  rm -f "$OUT/game.love"
  (cd "$TREE" && zip -q -6 -r -X "$OUT/game.love" .)
}

mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"; TREE="$OUT/tree"
engine
without_launcher
patched
with_mod
"$HERE/check.sh" "$TREE"
packed
"$HERE/check.sh" "$OUT/game.love"
echo "$OUT/game.love"
