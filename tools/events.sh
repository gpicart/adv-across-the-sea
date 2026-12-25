#!/usr/bin/env bash
# Runs every event of Kanto in FireRed, without the mod, and inside Emerald,
# with it, and compares the two: what is said, which way each script goes,
# who is fought, and what the save remembers after it.
#
#   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/events.sh [<map id>...]
#
# LATE=1 starts after the League instead of with the Pokedex just given.
# The results stay in $OUT (default /tmp/adv-sea-events): region/ and
# emerald/.  They hold the texts of the player's own games: never commit them.
# What differs is run a second time with the buttons pressed at other
# moments, and only what differs both times is told.
# GAME=leafgreen reads Kanto from LeafGreen instead (LEAFGREEN_ROM).
# DRIVER_SHARDS is how many games run at once for each of the two (default 2).
set -euo pipefail
cd "$(dirname "$0")/.."
export LATE="${LATE:-0}"
GAME="${GAME:-firered}"
export REGION_GAMES="$GAME"
OUT="${OUT:-/tmp/adv-sea-events-$LATE}"
export DRIVER_SHARDS="${DRIVER_SHARDS:-2}" DRIVER_SPEED="${DRIVER_SPEED:-30}" ONLY="$*"
[ -n "$ONLY" ] || unset ONLY
DRIVER=adv_across_the_sea/tests/drivers/events.lua
rm -rf "$OUT"

# Both games at once, into the folder $1.
run_both() {
  local out="$1" other
  mkdir -p "$out/region" "$out/emerald"
  VERSION="$GAME" DRIVER_MODS=none OUT="$out/region" tools/driver.sh "$DRIVER" >"$out/region.log" 2>&1 &
  other=$!
  VERSION=emerald OUT="$out/emerald" tools/driver.sh "$DRIVER" >"$out/emerald.log" 2>&1 || true
  wait "$other" || true
  grep -h '^\[events\]' "$out"/*.log || true
}

run_both "$OUT"
if python3 -I tools/events_compare.py "$OUT" >"$OUT/first.txt"; then cat "$OUT/first.txt"; exit; fi
# What differs is run again with the buttons pressed at other moments.
echo "again: $(cat "$OUT/again")"
ONLY="$(cat "$OUT/again")" PHASE=2 run_both "$OUT/second"
python3 -I tools/events_compare.py "$OUT" "$OUT/second"
