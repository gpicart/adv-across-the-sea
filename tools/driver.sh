#!/usr/bin/env bash
# Runs a game driver: unmodified gen1recomp (.upstream/, see tools/upstream.sh)
# boots a Gen 3 game headless with this repository's mod installed, and the
# driver (a Lua file returning function(game), run a frame at a time by the
# engine's POKEPORT_DRIVER) plays and checks.
#
#   tools/driver.sh <driver.lua> [<extra mod folder>...]
#
# The mod's folder (every top-level folder holding a manifest.json) is copied
# into .upstream/mods/ for the run and taken out after it; extra folders
# (another mod, unpacked from its own Release, never committed here) are
# installed beside it the same way.  From gpicart/adv-day, changed to import
# the games of the regions too.
#
# Environment:
#   VERSION          the game to boot: emerald (default), firered,
#                    leafgreen, ruby or sapphire.  The driver reads it as
#                    os.getenv("ADV_DRIVER_VERSION").
#   EMERALD_ROM      the player's own Emerald ROM,
#   FIRERED_ROM      FireRed 1.1's,
#   LEAFGREEN_ROM    LeafGreen 1.1's,
#   RUBY_ROM         any English Ruby's,
#   SAPPHIRE_ROM     any English Sapphire's: the one for VERSION is imported into
#                    the identity below the first time.  Each game keeps its
#                    own import, so importing one never touches another's.
#   CRYSTAL_ROM      any English Crystal's, for the songs of Johto: asked for
#                    only when REGION_GAMES names it.
#   REGION_GAMES     the games the mod reads its regions from, a space list
#                    (default firered); their ROMs are imported the same way.
#   DRIVER_IDENTITY  the LOVE identity (save folder) the runs use
#                    (default adv-mods-drivers).
#   SHOT_DIR         where the driver writes screenshots (default
#                    /tmp/adv-mods-shots).
#   DRIVER_SPEED     logic steps per drawn frame (default 10).
#   DRIVER_SHARDS    how many copies of the driver to run at once (default
#                    1); each reads which one it is as SHARD=i/n, and writes
#                    in a LOVE identity of its own.
#   DRIVER_MODS      only these of this repository's mods, a space list of
#                    ids (default all of them; "none" for none).
#   CART             a cartridge, <id>-<version>.g1rcart as tools/release.sh
#                    writes it: played as the launcher plays it, with saves
#                    of its own (tests/drivers/cart.lua).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# ENGINE_DIR: another engine folder than .upstream (exe/driver.sh gives the
# built package's).
DIR="${ENGINE_DIR:-$ROOT/.upstream}"
DRIVER="${1:?usage: tools/driver.sh <driver.lua> [<extra mod folder>...]}"
shift
DRIVER="$(cd "$(dirname "$DRIVER")" && pwd)/$(basename "$DRIVER")"
[ -f "$DIR/main.lua" ] || { echo "no engine in $DIR: run tools/upstream.sh first" >&2; exit 2; }

VERSION="${VERSION:-emerald}"
REGION_GAMES="${REGION_GAMES:-firered}"
# Sets ROM_VAR, GAME and ROM for the game $1.
game_rom() {
  case "$1" in
    emerald)   ROM_VAR=EMERALD_ROM;   GAME="Emerald" ;;
    firered)   ROM_VAR=FIRERED_ROM;   GAME="FireRed" ;;
    leafgreen) ROM_VAR=LEAFGREEN_ROM; GAME="LeafGreen" ;;
    ruby)      ROM_VAR=RUBY_ROM;      GAME="Ruby" ;;
    sapphire)  ROM_VAR=SAPPHIRE_ROM;  GAME="Sapphire" ;;
    crystal)   ROM_VAR=CRYSTAL_ROM;   GAME="Crystal" ;;
    *) echo "error: no such game: \"$1\" (emerald, firered, leafgreen, ruby, sapphire or crystal)" >&2; exit 2 ;;
  esac
  ROM="${!ROM_VAR:-}"
}
game_rom "$VERSION"

IDENTITY="${DRIVER_IDENTITY:-adv-mods-drivers}"
export SDL_AUDIODRIVER="${SDL_AUDIODRIVER:-dummy}"
export POKEPORT_SPEED="${DRIVER_SPEED:-10}"
export POKEPORT_IDENTITY="$IDENTITY"
export SHOT_DIR="${SHOT_DIR:-/tmp/adv-mods-shots}"
export POKEPORT_SHOT_DIR="$SHOT_DIR"
export ADV_MODS_ROOT="$ROOT"
export ADV_DRIVER_VERSION="$VERSION"
# The same in every restart of one run (run_love below).
export ADV_DRIVER_RUN="$$"
mkdir -p "$SHOT_DIR"

installed=()
CART_FILE=""
cleanup() {
  for d in "${installed[@]}"; do rm -rf "$DIR/mods/$d"; done
  if [ -n "$CART_FILE" ]; then rm -f "$CART_FILE"; fi
}
trap cleanup EXIT
install_mod() {
  local src="$1" id
  id="$(basename "$src")"
  if [ -d "$DIR/.git" ] && git -C "$DIR" ls-files --error-unmatch "mods/$id" >/dev/null 2>&1; then
    echo "error: mods/$id is one of gen1recomp's own folders" >&2; exit 2
  fi
  rm -rf "$DIR/mods/$id"
  mkdir -p "$DIR/mods/$id"
  (cd "$src" && tar -c --exclude=./tests .) | tar -x -C "$DIR/mods/$id"
  installed+=("$id")
}
for m in "$ROOT"/*/manifest.json; do
  [ -f "$m" ] || continue
  id="$(basename "$(dirname "$m")")"
  if [ -n "${DRIVER_MODS:-}" ] && [[ " $DRIVER_MODS " != *" $id "* ]]; then continue; fi
  install_mod "$(dirname "$m")"
done
for m in "$@"; do install_mod "$(cd "$m" && pwd)"; done
echo "mods installed for the run ($VERSION): ${installed[*]:-none}"

# A driver that ends with 75 is started again: it goes on by itself where it
# was (tests/drivers/events.lua).
run_love() {
  local rc
  local xvfb=(xvfb-run -a -s "-screen 0 1280x960x24")
  command -v xvfb-run >/dev/null 2>&1 || xvfb=()
  while :; do
    rc=0
    (cd "$DIR" && "${xvfb[@]}" love . 2>&1) \
      | { grep --line-buffered -v -e '^ALSA lib' -e '^Could not open device' || true; } || rc=$?
    [ "$rc" = 75 ] || return "$rc"
  done
}
SAVE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/love/$IDENTITY"
import_game() {
  local game="$1"
  [ -f "$SAVE_DIR/$game/rom-cache.complete" ] && return
  game_rom "$game"
  [ -n "$ROM" ] || { echo "no $GAME import in $SAVE_DIR/$game: set $ROM_VAR" >&2; exit 2; }
  [ -f "$ROM" ] || { echo "$ROM_VAR: no such file: $ROM" >&2; exit 2; }
  POKEPORT_VERSION="$game" POKEPORT_IMPORT_ONLY=1 POKEPORT_IMPORT_ROM="$ROM" run_love
  # The importer names the game by the ROM's SHA-1, not by what was asked:
  # another game's ROM lands in that game's folder and leaves this one empty.
  [ -f "$SAVE_DIR/$game/rom-cache.complete" ] || {
    echo "error: $ROM_VAR did not import as Pokemon $GAME (wrong ROM or revision?)" >&2; exit 2; }
}
for game in "$VERSION" $REGION_GAMES; do import_game "$game"; done
if [ -n "${CART:-}" ]; then
  [ -f "$CART" ] || { echo "CART: no such file: $CART" >&2; exit 2; }
  POKEPORT_CART="$(basename "$CART" .g1rcart)"
  export POKEPORT_CART="${POKEPORT_CART%%-[0-9]*}"
  CART_FILE="$SAVE_DIR/carts/$POKEPORT_CART.g1rcart"
  mkdir -p "$SAVE_DIR/carts"
  cp "$CART" "$CART_FILE"
fi
run_shard() {
  local lane="$SAVE_DIR-$VERSION-$1"
  rm -rf "$lane"
  mkdir -p "$lane"
  for game in "$VERSION" $REGION_GAMES; do ln -sfn "$SAVE_DIR/$game" "$lane/$game"; done
  SHARD="$1/$DRIVER_SHARDS" POKEPORT_IDENTITY="$(basename "$lane")" run_love
}
export POKEPORT_VERSION="$VERSION" POKEPORT_DRIVER="$DRIVER"
if [ "${DRIVER_SHARDS:-1}" = 1 ]; then run_love; exit; fi
lanes=()
for ((i = 0; i < DRIVER_SHARDS; i++)); do run_shard "$i" & lanes+=("$!"); done
failed=0
for pid in "${lanes[@]}"; do wait "$pid" || failed=1; done
exit "$failed"
