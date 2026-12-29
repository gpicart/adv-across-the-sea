#!/usr/bin/env python3
"""Moves the cartridges' pins of other repositories' mods to their latest Releases.

    python3 tools/pins.py            writes carts/*/cart-template.json
    python3 tools/pins.py --check    only says what is behind (exit 1)
    python3 tools/pins.py --from <folder>
                                     for Releases that are not out yet: each
                                     repository's sums are read from
                                     <folder>/<its name>/sha256sums.txt

A pin is a mod's version and the sha256 of its zip, read from the Release's
sha256sums.txt. This repository's own mod is pinned by tools/release.sh.
"""
import glob
import json
import os
import sys
import urllib.request

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SUMS = "https://github.com/{}/releases/latest/download/sha256sums.txt"


def sums(repo, folder):
    """The lines of the repository's sha256sums.txt: the folder's, or its latest Release's."""
    if folder:
        with open(os.path.join(folder, repo.split("/")[-1], "sha256sums.txt"), encoding="utf-8") as fh:
            return fh.read().splitlines()
    with urllib.request.urlopen(SUMS.format(repo)) as answer:
        return answer.read().decode("utf-8").splitlines()


def released(repo, folder=None):
    """{mod id: (version, sha256)} of the repository's latest Release."""
    lines = sums(repo, folder)
    mods = {}
    for line in lines:
        sha256, name = line.split()
        if name.endswith(".zip") and "-" in name:
            mod_id, version = name[:-len(".zip")].rsplit("-", 1)
            mods[mod_id] = version, sha256
    return mods


def move_pins(cart, releases, folder=None):
    """Updates the cartridge's pins; what changed, a line each."""
    moved = []
    for pin in cart["mods"]:
        if "repo" not in pin:
            continue
        if pin["repo"] not in releases:
            releases[pin["repo"]] = released(pin["repo"], folder)
        latest = releases[pin["repo"]].get(pin["id"])
        if not latest:
            sys.exit(f"error: {pin['repo']}'s latest Release has no {pin['id']}")
        if latest != (pin["version"], pin["sha256"]):
            moved.append(f"{cart['id']}: {pin['id']} {pin['version']} -> {latest[0]}")
            pin["version"], pin["sha256"] = latest
    return moved


def main():
    args = sys.argv[1:]
    check, releases, behind = "--check" in args, {}, []
    folder = args[args.index("--from") + 1] if "--from" in args else None
    for path in sorted(glob.glob(os.path.join(ROOT, "carts", "*", "cart-template.json"))):
        with open(path, encoding="utf-8") as fh:
            cart = json.load(fh)
        moved = move_pins(cart, releases, folder)
        behind += moved
        if moved and not check:
            with open(path, "w", encoding="utf-8", newline="\n") as fh:
                json.dump(cart, fh, indent=2, ensure_ascii=False)
                fh.write("\n")
    print("\n".join(behind) or "every pin is at its latest Release")
    sys.exit(1 if check and behind else 0)


main()
