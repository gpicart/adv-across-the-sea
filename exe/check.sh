#!/usr/bin/env bash
# Stops if a package holds what it must not: a file of gen1recomp's launcher
# (exe/launcher-files.txt), a ROM, a save, or anything made from a ROM.
#
#   exe/check.sh <folder or .love>
#
# PUBLISH=1 also refuses the files a private test may still carry
# (exe/not-yet-public.txt): what is left to do before a Release.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:?usage: exe/check.sh <folder or .love>}"
FAILED=0

paths() { grep -v '^#' "$1" | grep -v '^[[:space:]]*$'; }

# Every file of the package, from its root, one a line.
listing() {
  if [ -d "$TARGET" ]; then (cd "$TARGET" && find . -type f | sed 's|^\./||')
  else unzip -Z1 "$TARGET" | grep -v '/$'; fi
}

fail() { echo "error: $1: $2" >&2; FAILED=1; }

# $1 = a list of paths, $2 = what to say about one that is there.
refuse() {
  local path
  while read -r path; do
    if grep -q -F -x "$path" <<<"$FILES" || grep -q "^${path%/}/" <<<"$FILES"; then
      fail "$2" "$path"
    fi
  done < <(paths "$1")
}

rom_data() {
  local found
  found="$(grep -i -E '\.(gba|gbc|gb|sav|srm)$|(^|/)data/generated/|(^|/)mod_cache/|rom-cache' <<<"$FILES" || true)"
  [ -z "$found" ] || fail "a ROM, a save or data made from one" "$(head -n 3 <<<"$found" | tr '\n' ' ')"
}

FILES="$(listing)"
[ -n "$FILES" ] || fail "nothing to check in" "$TARGET"
refuse "$HERE/launcher-files.txt" "gen1recomp's launcher is in the package"
rom_data
if [ "${PUBLISH:-0}" = "1" ]; then
  refuse "$HERE/not-yet-public.txt" "not ready for a Release"
fi
[ "$FAILED" = 0 ] || exit 1
echo "ok: $(wc -l <<<"$FILES" | tr -d ' ') files in $TARGET"
