"""Builds the Release's files for tools/release.sh, from an exported tree.

usage: release.py <tree> <out> <commit time> <write the index listing: 0/1> <engine> [<published zip>]

With a published zip nothing of the mod is built: the cartridges pin that one.
"""
import hashlib
import json
import os
import shutil
import subprocess
import sys
import time
import zipfile

# The mod index's categories (gen1recomp-mod-index schema/mod.schema.json).
INDEX_CATEGORIES = {"GAMEPLAY", "CONTENT", "BALANCE", "ART", "AUDIO", "UI", "QOL", "TRANSLATION",
                    "TOTAL_CONVERSION", "LIBRARY", "TOOL", "OTHER"}
# From the repository's root into the mod's folder.
SHARED = ("LICENSE.md", "README.md", "CHANGELOG.md")
# What the listing takes from the manifest, so the two cannot disagree.
FROM_MANIFEST = ("version", "api", "game_version", "profile", "permissions", "games")
FROM_CART = ("summary", "version", "base", "seal", "shell", "mods", "load_order")


def read_json(*parts):
    with open(os.path.join(*parts), encoding="utf-8") as fh:
        return json.load(fh)


def read_bytes(path):
    with open(path, "rb") as fh:
        return fh.read()


def find_mods(tree):
    """{id: manifest} of every top-level folder with a manifest.json."""
    mods = {}
    for name in sorted(os.listdir(tree)):
        if os.path.isfile(os.path.join(tree, name, "manifest.json")):
            mods[name] = read_json(tree, name, "manifest.json")
            if mods[name].get("id") != name:
                sys.exit(f"error: {name}/manifest.json names id {mods[name].get('id')}")
    if not mods:
        sys.exit("error: no folder with a manifest.json")
    return mods


def zip_entries(tree, mod_id):
    """Sorted (name in the zip, file or None for a folder), without tests/."""
    entries = [(f"{mod_id}/{name}", os.path.join(tree, name)) for name in SHARED]
    for folder, dirs, files in os.walk(os.path.join(tree, mod_id)):
        rel = os.path.relpath(folder, tree).replace(os.sep, "/")
        if rel == mod_id and "tests" in dirs:
            dirs.remove("tests")
        entries.append((rel + "/", None))
        entries += [(f"{rel}/{name}", os.path.join(folder, name)) for name in files]
    return sorted(entries)


def write_zip(path, entries, when):
    """Fixed order, dates and permissions: one commit, one content."""
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for name, src in entries:
            info = zipfile.ZipInfo(name, when)
            info.create_system = 3
            if src is None:
                info.external_attr = (0o40755 << 16) | 0x10
                z.writestr(info, b"")
            else:
                info.external_attr = 0o100644 << 16
                info.compress_type = zipfile.ZIP_DEFLATED
                z.writestr(info, read_bytes(src))


def check_listing(where, meta, manifest):
    """The mod index refuses these; fail here, not on its pull request."""
    if meta.get("games") != manifest["games"]:
        sys.exit(f"error: {where}: games differ from the manifest's {manifest['games']}")
    if len(meta.get("summary", "")) > 200:
        sys.exit(f"error: {where}: summary over 200 characters")
    if len(meta.get("tags", [])) > 8:
        sys.exit(f"error: {where}: more than 8 tags")
    bad = set(meta.get("categories", [])) - INDEX_CATEGORIES
    if bad:
        sys.exit(f"error: {where}: categories {sorted(bad)} are not the index's")


def write_listing(tree, out, mod_id, manifest):
    template = os.path.join(tree, "docs", "dev", "index-listing", mod_id)
    meta = read_json(template, "meta.json")
    check_listing(f"docs/dev/index-listing/{mod_id}/meta.json", meta, manifest)
    meta.update({key: manifest[key] for key in FROM_MANIFEST})
    for key in ("dependencies", "conflicts"):
        if manifest.get(key):
            meta[key] = manifest[key]
    dest = os.path.join(out, "index-listing", "mods", f"{meta['author']}@{mod_id}")
    os.makedirs(dest, exist_ok=True)
    with open(os.path.join(dest, "meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    with open(os.path.join(dest, "description.md"), "wb") as fh:
        fh.write(read_bytes(os.path.join(template, "description.md")))
    print(f"  {dest}/")


def fill_cart(template, manifest, sha256):
    """The cartridge's cart.json: the template, plus this release's values.

    A pin of another repository's mod is complete in the template (tools/pins.py).
    """
    cart = {"schema": 1, **template, "version": manifest["version"], "engine": manifest["game_version"]}
    for pin in cart["mods"]:
        if pin["id"] == manifest["id"]:
            pin.update(source="github", repo=manifest["github"], version=manifest["version"], sha256=sha256)
        elif not {"source", "repo", "version", "sha256"} <= set(pin):
            sys.exit(f"error: carts/{cart['id']} pins {pin['id']} without its Release: run tools/pins.py")
    cart["load_order"] = [pin["id"] for pin in cart["mods"]]
    return cart


def cartkit(engine, *step):
    """The engine's own check and packer of cartridges."""
    run = subprocess.run([sys.executable, "-I", os.path.join(engine, "tools", "cartkit.py"), "--quiet",
                          "--repo", engine, *step], capture_output=True, text=True)
    if run.returncode != 0:
        sys.exit(f"error: cartkit {step[0]}:\n{run.stdout}{run.stderr}")


def write_cart(tree, out, engine, cart, when):
    """<id>-<version>.g1rcart, and for the mod index a zip with its cart.json and label."""
    folder = os.path.join(tree, "cart-build", cart["id"])
    os.makedirs(folder)
    with open(os.path.join(folder, "cart.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(cart, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    shutil.copyfile(os.path.join(tree, "carts", cart["id"], cart["label"]), os.path.join(folder, cart["label"]))
    packed = f"{cart['id']}-{cart['version']}.g1rcart"
    cartkit(engine, "validate", folder, "--strict")
    cartkit(engine, "pack", folder, "-o", os.path.join(out, packed))
    bundle = f"cart-{cart['id']}.zip"
    write_zip(os.path.join(out, bundle), [(name, os.path.join(folder, name)) for name in ("cart.json", cart["label"])], when)
    return [packed, bundle]


def write_cart_listing(source, out, cart):
    meta = read_json(source, "meta.json")
    meta.update({key: cart[key] for key in FROM_CART}, game_version=cart["engine"])
    dest = os.path.join(out, "index-listing", "carts", f"{meta['author']}@{cart['id']}")
    os.makedirs(dest, exist_ok=True)
    with open(os.path.join(dest, "meta.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    shutil.copyfile(os.path.join(source, "description.md"), os.path.join(dest, "description.md"))
    print(f"  {dest}/")


def build_carts(tree, out, engine, manifest, sha256, when, listing):
    """Every carts/<id>/; the names of the files written."""
    names = []
    for cart_id in sorted(os.listdir(os.path.join(tree, "carts"))):
        source = os.path.join(tree, "carts", cart_id)
        if not os.path.isdir(source):
            continue
        cart = fill_cart(read_json(source, "cart-template.json"), manifest, sha256)
        names += write_cart(tree, out, engine, cart, when)
        if listing:
            write_cart_listing(source, out, cart)
    return names


def sha256_of(path):
    return hashlib.sha256(read_bytes(path)).hexdigest()


def published_mod(path):
    """The manifest inside a mod's zip."""
    mod_id = os.path.basename(path).rsplit("-", 1)[0]
    with zipfile.ZipFile(path) as z:
        return json.loads(z.read(f"{mod_id}/manifest.json"))


def build_mod(tree, out, when, listing):
    """The mod's zip and its manifest."""
    (mod_id, manifest), = find_mods(tree).items()
    path = os.path.join(out, f"{mod_id}-{manifest['version']}.zip")
    write_zip(path, zip_entries(tree, mod_id), when)
    if listing:
        write_listing(tree, out, mod_id, manifest)
    return path, manifest


def main():
    tree, out, stamp, listing, engine = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4] == "1", sys.argv[5]
    when = time.gmtime(max(stamp, 315532800))[:6]  # zip dates start in 1980
    if len(sys.argv) > 6:
        path = shutil.copy(sys.argv[6], out)
        manifest = published_mod(path)
    else:
        path, manifest = build_mod(tree, out, when, listing)
    names = [os.path.basename(path)] + build_carts(tree, out, engine, manifest, sha256_of(path), when, listing)
    sums = "".join(f"{sha256_of(os.path.join(out, name))}  {name}\n" for name in names)
    with open(os.path.join(out, "sha256sums.txt"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(sums)
    print(sums, end="")


main()
