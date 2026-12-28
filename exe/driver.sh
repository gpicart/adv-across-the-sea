#!/usr/bin/env bash
# Runs one of the mod's drivers against the built package instead of
# gen1recomp as it comes: the launcher is not there, the mod already is.
#
#   exe/driver.sh <out dir of exe/build.sh> <driver.lua>
#
# The rest is tools/driver.sh's: its environment, its ROMs, its identity.
# The drivers use the engine's own test helpers (tests/drivers/util), which
# the package does not carry: they are linked in for the run only.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:?usage: exe/driver.sh <out dir> <driver.lua>}"
DRIVER="${2:?usage: exe/driver.sh <out dir> <driver.lua>}"
[ -f "$OUT/tree/main.lua" ] || { echo "no package in $OUT: run exe/build.sh first" >&2; exit 2; }
TREE="$(cd "$OUT/tree" && pwd)"
[ -d "$ROOT/.upstream/tests" ] || { echo "no .upstream checkout: run tools/upstream.sh first" >&2; exit 2; }
ln -sfn "$ROOT/.upstream/tests" "$TREE/tests"
trap 'rm -f "$TREE/tests"' EXIT
ENGINE_DIR="$TREE" DRIVER_MODS=none "$ROOT/tools/driver.sh" "$DRIVER"
