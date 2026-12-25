# The cartridge

A gen1recomp cartridge (`.g1rcart`) that plays the mod in one click, with saves apart from the normal Emerald's. It bundles no files: it pins the mod by repository, version and the sha256 of its Release zip, and the launcher downloads it and checks it.

- `cart-template.json`: the cartridge, without what each release adds. `tools/release.sh` fills in the pin, the `version`, the `engine` and the `load_order`, and the engine's `tools/cartkit.py` checks it.
- `meta.json` and `description.md`: its entry in the mod index, without what each release adds.

It is `open`, so other mods can be played on it. Its id is fixed: it names its saves.
