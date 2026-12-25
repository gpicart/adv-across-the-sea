#!/usr/bin/env bash
# Builds the Release's files from the committed tree:
#   <out>/<id>-<version>.zip   the mod's folder, without its tests, with
#                              LICENSE.md, README.md and CHANGELOG.md
#   <out>/across_the_sea-<version>.g1rcart
#                              the cartridge (carts/across_the_sea/), which
#                              pins that zip by its sha256; checked and
#                              packed by the engine's tools/cartkit.py
#   <out>/cart-across_the_sea.zip   the same cartridge for the mod index,
#                              with its label
#   <out>/sha256sums.txt       the sha256 of each, as sha256sum writes it
#   <out>/index-listing/mods/gpicart@<id>/   (--github) the mod index's
#                              entry: docs/dev/index-listing/<id>/ plus the
#                              manifest's values, and the cartridge's in
#                              index-listing/carts/
#
#   tools/release.sh [--github] [<out dir>]     (default: dist/)
#   tools/release.sh --dev [<out dir>]          nothing: this repository has
#                                               no development-only mod
#
# The files come from HEAD (git archive, core.autocrlf off), so a Windows
# clone packs the same content.  Nothing is tagged, uploaded or published:
# docs/dev/releasing.md.
set -euo pipefail
cd "$(dirname "$0")/.."
LISTING=0
case "${1:-}" in
  --github) LISTING=1; shift ;;
  --dev) mkdir -p "${2:-dist-dev}"; echo "no development-only mod"; exit 0 ;;
esac
OUT="${1:-dist}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
if [ -n "$(git status --porcelain)" ]; then
  echo "warning: uncommitted changes; the zip is built from HEAD without them" >&2
fi
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
git -c core.autocrlf=false archive --format=tar HEAD | tar -x -C "$WORK"
[ -f .upstream/tools/cartkit.py ] || { echo "no .upstream checkout: run tools/upstream.sh first" >&2; exit 2; }
PYTHON="$(command -v python3 || command -v python)"
"$PYTHON" -I tools/release.py "$WORK" "$OUT" "$(git log -1 --format=%ct HEAD)" "$LISTING" "$PWD/.upstream"
echo "from $(git rev-parse HEAD)"
