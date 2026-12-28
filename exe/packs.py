#!/usr/bin/env python3
"""Puts the other repositories' mods a cartridge pins into a package's mods folder.

    python3 exe/packs.py <cart-template.json> <mods folder>

Each pin names a repository, a version and the sha256 of that Release's zip
(tools/pins.py keeps them at the latest Releases). The zip is downloaded,
checked against the pin and unpacked; a zip that is not the pinned one stops
the build. This repository's own mod has no pin: exe/build.sh copies it.
"""
import hashlib
import io
import json
import os
import sys
import urllib.request
import zipfile

ZIP = "https://github.com/{repo}/releases/download/v{version}/{id}-{version}.zip"


def pinned_zip(pin):
    with urllib.request.urlopen(ZIP.format(**pin)) as answer:
        data = answer.read()
    found = hashlib.sha256(data).hexdigest()
    if found != pin["sha256"]:
        sys.exit(f"error: {pin['id']} {pin['version']}: sha256 {found}, pinned {pin['sha256']}")
    return zipfile.ZipFile(io.BytesIO(data))


def unpack(archive, mod_id, folder):
    """Only what is inside the zip's one folder, which has the mod's name."""
    for name in archive.namelist():
        if not name.startswith(mod_id + "/") or ".." in name.split("/"):
            sys.exit(f"error: {mod_id}'s zip holds {name}")
    archive.extractall(folder)


def main():
    template, folder = sys.argv[1], sys.argv[2]
    with open(template, encoding="utf-8") as file:
        cart = json.load(file)
    os.makedirs(folder, exist_ok=True)
    for pin in cart["mods"]:
        if "repo" not in pin:
            continue
        unpack(pinned_zip(pin), pin["id"], folder)
        print(f"{pin['id']} {pin['version']}")


if __name__ == "__main__":
    main()
