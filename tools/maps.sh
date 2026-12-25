#!/usr/bin/env bash
# Opens every map of Kanto in FireRed, without the mod, and inside Emerald,
# with it, and compares the two: size, exits, neighbours, people, what every
# cell is and does, and the picture on the screen.
#
#   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/maps.sh [<map id>...]
#
# The results stay in $OUT (default /tmp/adv-sea-maps): region/, emerald/
# and, for each map whose picture differs, diff/<map>.png with both side by
# side.  They are pictures of the player's own games: never commit them.
# GAME=leafgreen reads Kanto from LeafGreen instead (LEAFGREEN_ROM).
# DRIVER_SHARDS is how many games run at once for each of the two (default 2).
set -euo pipefail
cd "$(dirname "$0")/.."
GAME="${GAME:-firered}"
export REGION_GAMES="$GAME"
OUT="${OUT:-/tmp/adv-sea-maps}"
export DRIVER_SHARDS="${DRIVER_SHARDS:-2}" DRIVER_SPEED="${DRIVER_SPEED:-30}" ONLY="$*"
[ -n "$ONLY" ] || unset ONLY
rm -rf "$OUT"
mkdir -p "$OUT/region" "$OUT/emerald"
DRIVER=adv_across_the_sea/tests/drivers/maps.lua
VERSION="$GAME" DRIVER_MODS=none OUT="$OUT/region" tools/driver.sh "$DRIVER" >"$OUT/region.log" 2>&1 &
other=$!
VERSION=emerald OUT="$OUT/emerald" tools/driver.sh "$DRIVER" >"$OUT/emerald.log" 2>&1 || true
wait "$other" || true
grep -h '^\[maps\]' "$OUT"/*.log || true
python3 -I tools/maps_compare.py "$OUT"
