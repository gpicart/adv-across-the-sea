#!/usr/bin/env bash
# Builds the game's own package: gen1recomp at the pinned commit without its
# launcher, with this mod inside.  See docs/dev/exe-plan.md.
#
#   exe/build.sh <out dir> [tale|complete]
#
# Writes <out dir>/tree and <out dir>/game.love.  "tale" (the default) has
# this mod alone; "complete" also the mods the Complete cartridge pins, at
# those versions.  Each keeps its saves in a folder of its own.
#
# Needs git, patch, zip and python3.  No ROM and nothing made from one goes in.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HERE="$ROOT/exe"
OUT="${1:?usage: exe/build.sh <out dir> [tale|complete]}"
VARIANT="${2:-tale}"
case "$VARIANT" in
  tale)     IDENTITY="tales-across-the-sea";          TITLE="A Tale Across the Sea";          CART="" ;;
  complete) IDENTITY="tales-across-the-sea-complete"; TITLE="A Tale Across the Sea Complete"; CART="across_the_sea_complete" ;;
  *) echo "error: no such package: \"$VARIANT\" (tale or complete)" >&2; exit 2 ;;
esac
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

# The cartridge's other mods, what conf.lua reads for the save folder and the
# window's name (exe/patches/start.diff), and the window's icon.
variant() {
  if [ -n "$CART" ]; then
    python3 "$HERE/packs.py" "$ROOT/carts/$CART/cart-template.json" "$TREE/mods" >&2
  fi
  printf 'return { identity = "%s", title = "%s" }\n' "$IDENTITY" "$TITLE" > "$TREE/src/own/Variant.lua"
  cp "$HERE/windows/$VARIANT.png" "$TREE/assets/own/icon.png"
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
variant
"$HERE/check.sh" "$TREE"
packed
"$HERE/check.sh" "$OUT/game.love"
echo "$OUT/game.love"
