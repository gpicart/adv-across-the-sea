# Releasing

The launcher reads the mod's version from the Release's tag, and looks for `adv_across_the_sea-<version>.zip` in it.

A beta says so in the tag and in the Release's title only: the manifest has `0.9.0` and the tag is `v0.9.0-beta`. The launcher reads three numbers from the tag, so a manifest with `-beta` would always look out of date and the cartridge would not find its mod.

1. `python3 tools/pins.py` moves the complete cartridge's pins to the latest Releases of the other mods. A pull request sets the version in `adv_across_the_sea/manifest.json` and turns the CHANGELOG's "Unreleased" heading into the version with the day's date.
2. Before it merges: `scripts/preflight.sh`, and every driver in `adv_across_the_sea/tests/drivers/` (CONTRIBUTING.md) and `tools/maps.sh`, with the mod taken from the built zip:

       tools/release.sh dist/
       unzip dist/adv_across_the_sea-<version>.zip -d <folder>
       DRIVER_MODS=none tools/driver.sh <driver> <folder>/adv_across_the_sea
       CART=dist/across_the_sea-<version>.g1rcart tools/driver.sh adv_across_the_sea/tests/drivers/cart.lua
       # and the complete one, with the folder of every mod it pins, unpacked from its Release, after the driver

3. After the merge, from a fresh clone of `main`: `tools/release.sh --github dist/`. It writes the zip, the two cartridges (`across_the_sea-<version>.g1rcart` and `across_the_sea_complete-<version>.g1rcart`, and a `cart-<id>.zip` of each for the mod index), `sha256sums.txt` and `dist/index-listing/`.
4. The Release is created as a **draft**: tag `v<version>` on the merge commit, not a pre-release, with those six files. The cartridges pin the zip by its sha256: never upload one built apart. The owner publishes it. It also takes `across-the-sea-pictures.png`, the sheet of screenshots the README links: it is only in the Release, never in the repository.
5. Once it is public, a pull request to the mod index sends `index-listing/mods/gpicart@adv_across_the_sea/`, and the two of `index-listing/carts/`. Their fixed fields and descriptions live in `docs/dev/index-listing/adv_across_the_sea/` and `carts/`.

A cartridge for a Release that is already out (a new one, or newer pins) is built from its published zip, with nothing of the mod built again:

    tools/release.sh --published <the Release's adv_across_the_sea-<version>.zip> dist/

Upload the new cartridge and its `cart-<id>.zip`, and add their two lines to the Release's own `sha256sums.txt`. The other files are already there, and a `cart-<id>.zip` built again has other dates inside.

## The game's own program

After step 3, from the same clone: `exe/release.sh dist-exe/` (it needs `peresed`: `docs/dev/exe-plan.md`). It writes `tales-across-the-sea-<version>-windows.zip`, `tales-across-the-sea-<version>-linux-x86_64.tar.gz`, `tales-across-the-sea-<version>.love` and `sha256sums-exe.txt`. The four go in the same draft Release. The `.love` is the program's whole source, as the GPL asks beside a program: the engine without its launcher, the changes of `exe/`, and the mods.

When the packs' new versions are still drafts, their files are read from a folder with `<repository>/sha256sums.txt` and the zips: `python3 tools/pins.py --from <folder>` for the pins, and `PACKS_DIR=<folder>` before `exe/build.sh`, `exe/windows.sh`, `exe/linux.sh` or `exe/release.sh`. The packs are published before this mod, or the Complete cartridge finds nothing to download.

Before uploading, unzip the Windows folder on a PC with no `%APPDATA%\tales-across-the-sea` and play from its two ROMs to the title. The program has the packs the Complete cartridge pins, so `python3 tools/pins.py` comes first here too.
