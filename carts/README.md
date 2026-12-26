# The cartridges

gen1recomp cartridges (`.g1rcart`) that play the mod in one click, each with saves of its own, apart from the normal Emerald's:

- `across_the_sea`: this mod alone.
- `across_the_sea_complete`: this mod with every mod of [Advance Dex](https://github.com/gpicart/adv-dex), [Advance Challenge](https://github.com/gpicart/adv-challenge), [Advance Moves](https://github.com/gpicart/adv-moves) and [Advance Day](https://github.com/gpicart/adv-day). The four packs' own entries are left out: they have no code.

A cartridge bundles only its label: it pins each mod by repository, version and the sha256 of its Release zip, and the launcher downloads them and checks them. In each folder:

- `cart-template.json`: the cartridge, without what each release adds. `tools/release.sh` fills in this mod's pin, the `version`, the `engine` and the `load_order`, and the engine's `tools/cartkit.py` checks it. The pins of other repositories are written in it whole, in the order the engine loads them: `python3 tools/pins.py` moves them to the latest Releases.
- `label.png`: the picture on the cartridge, 1024 x 520: the ship between Kanto and Hoenn, at sunset, and at night on the complete one. `python3 tools/label/draw.py` draws both: change it there, not in the file.
- `meta.json` and `description.md`: its entry in the mod index, without what each release adds.

They are `open`, so other mods can be played on them. Their ids are fixed: they name their saves.
