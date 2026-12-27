#!/usr/bin/env bash
# The long run: plays both regions' stories in one game, on foot, from NEW
# GAME to the mapmaker's last battle, and reports each stop.  The player is
# adv-dex's story bot (gpicart/adv-dex, tools/story); what is said here is
# only what happens between one region and the other.  Development only.
#
#   EMERALD_ROM=<path> FIRERED_ROM=<path> STORY_BOT=<adv-dex checkout> tools/journey/run.sh [<extra mod folder>...]
#
# Environment: tools/driver.sh's, and
#   JOURNEY        which region comes first: hoenn (default) or kanto; or
#                  johto, that one by itself up to its HALL OF FAME; or all,
#                  Johto, Kanto and Hoenn.
#   JOURNEY_FROM   the stop to start at, from the save the one before it left
#                  (default a new game).  A wrong name lists them.
#   JOURNEY_TO     the last stop (default the end).
#   JOURNEY_OUT    where report.md, log.txt, the pictures and the saves go
#                  (default /tmp/adv-journey/<JOURNEY>).
#   JOURNEY_OPTIONS, JOURNEY_TEAM
#                  the bot's STORY_OPTIONS and STORY_TEAM.
#   JOURNEY_LIMIT  seconds before it is stopped (default 7200).
#
# Two at once need a checkout and a DRIVER_IDENTITY each.  The identity's own
# Emerald saves are moved to JOURNEY_OUT before a new game, never deleted.
# Exit 0 when the last stop was reached and no check failed.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STORY_BOT="$(cd "${STORY_BOT:?STORY_BOT: the folder of an adv-dex checkout}" && pwd)"
[ -f "$STORY_BOT/tools/story/bot.lua" ] || { echo "no tools/story/bot.lua in $STORY_BOT" >&2; exit 2; }
JOURNEY="${JOURNEY:-hoenn}"
OUT="${JOURNEY_OUT:-/tmp/adv-journey/$JOURNEY}"
mkdir -p "$OUT/saves"
OUT="$(cd "$OUT" && pwd)"
export STORY_BOT JOURNEY SHOT_DIR="$OUT" EM_STORY_CKPT="$OUT/saves" VERSION=emerald
export DRIVER_SPEED="${DRIVER_SPEED:-60}"
export POKEPORT_RTC="${POKEPORT_RTC:-2026-01-15T12:00:00}"

SAVES="${XDG_DATA_HOME:-$HOME/.local/share}/love/${DRIVER_IDENTITY:-adv-mods-drivers}/saves/emerald"
if [ -z "${JOURNEY_FROM:-}" ] && [ -d "$SAVES" ]; then
  mv "$SAVES" "$(mktemp -d "$OUT/saves-before.XXXX")/"
fi
rm -f "$OUT/next-stop.txt"
result=0
timeout "${JOURNEY_LIMIT:-7200}" "$ROOT/tools/driver.sh" "$ROOT/tools/journey/main.lua" "$@" >"$OUT/log.txt" 2>&1 || result=$?
grep -a -e '^\[story\]' -e '^error' -e '^no ' "$OUT/log.txt" || tail -20 "$OUT/log.txt"
[ "$result" != 124 ] || echo "stopped after ${JOURNEY_LIMIT:-7200} s"
echo "report: $OUT/report.md   log: $OUT/log.txt"
exit "$result"
