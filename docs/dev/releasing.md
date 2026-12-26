# Releasing

The launcher reads the mod's version from the Release's tag, and looks for `adv_across_the_sea-<version>.zip` in it.

A beta says so in the tag and in the Release's title only: the manifest has `0.9.0` and the tag is `v0.9.0-beta`. The launcher reads three numbers from the tag, so a manifest with `-beta` would always look out of date and the cartridge would not find its mod.

1. A pull request sets the version in `adv_across_the_sea/manifest.json` and turns the CHANGELOG's "Unreleased" heading into the version with the day's date.
2. Before it merges: `scripts/preflight.sh`, and every driver in `adv_across_the_sea/tests/drivers/` (CONTRIBUTING.md) and `tools/maps.sh`, with the mod taken from the built zip:

       tools/release.sh dist/
       unzip dist/adv_across_the_sea-<version>.zip -d <folder>
       DRIVER_MODS=none tools/driver.sh <driver> <folder>/adv_across_the_sea
       CART=dist/across_the_sea-<version>.g1rcart tools/driver.sh adv_across_the_sea/tests/drivers/cart.lua

3. After the merge, from a fresh clone of `main`: `tools/release.sh --github dist/`. It writes the zip, the cartridge (`across_the_sea-<version>.g1rcart`, and `cart-across_the_sea.zip` for the mod index), `sha256sums.txt` and `dist/index-listing/`.
4. The Release is created as a **draft**: tag `v<version>` on the merge commit, not a pre-release, with those four files. The cartridge pins the zip by its sha256: never upload one built apart. The owner publishes it. It also takes `across-the-sea-pictures.png`, the sheet of screenshots the README links: it is only in the Release, never in the repository.
5. Once it is public, a pull request to the mod index sends `index-listing/mods/gpicart@adv_across_the_sea/`, and `index-listing/carts/gpicart@across_the_sea/`. Their fixed fields and descriptions live in `docs/dev/index-listing/adv_across_the_sea/` and `carts/across_the_sea/`.
