# The game as its own program

A folder with one program: it asks for the player's Emerald and FireRed ROMs
once, and opens on this game's title. No gen1recomp launcher, no cartridge.
gpicart chose this over a rewrite in C, 2026-12-28. The cartridges for the
launcher go on being published; this is one more way to hand out the same mod.

## What is inside

- gen1recomp at the commit `tools/upstream.sh` pins, GPLv3, **without its
  launcher**. Its licence (`LICENSE.MD`, term 2) keeps the launcher out of any
  fork and names its files; `exe/launcher-files.txt` is that list.
- This mod, as it is in `adv_across_the_sea/`, without its tests.
- A few small patches to the engine (`exe/patches/`) and files of our own
  (`exe/src/`). Nothing of the engine is committed here: `exe/build.sh` takes
  it from `.upstream` each time.
- No ROM and nothing made from one. `exe/check.sh` stops the build otherwise.

The licence also asks for this line in the README, in the game's credits and
on any screen that starts the game:

> Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC
> (https://github.com/bryanthaboi/gen1recomp)

Every Release carries the whole modified source next to the program.

## What was tried first

On gen1recomp 0.4.20, with a first rough version of the patches:

- The engine starts with none of the launcher's files: about 15 changed lines
  and 2 new files.
- With no ROM imported, a screen of our own asks for both, imports them and
  the title comes up. Tried on Linux and, by gpicart, on Windows up to NEW
  GAME and into the game.
- The mod's drivers `bag`, `boat`, `autosave`, `calls`, `fly` and `dex` pass
  against that engine.
- The package is 20 MB; the Windows folder, 30 MB.

`src/import/RomImporter.lua` (9,985 lines) holds both the ROM import, which
is GPL, and screens of the launcher, which are not. The extraction itself is
apart, in `src/import/ExtractThread.lua` and the `RomExtractor` files. So the
package has an importer of its own that calls those (`exe/src/own/`:
`RomFile.lua` tells which game a file is, `Extraction.lua` fills the cache,
`Importer.lua` is what the engine starts), and `RomImporter.lua` is left out
with the rest of the launcher.

Its cache was compared with the one unmodified gen1recomp writes, for Emerald
and FireRed 1.1: the same files, byte for byte, but eight lists of file names
(`manifest.lua` under `gba/rse/`) that the engine itself writes in a different
order each time. To repeat it: import with `POKEPORT_IMPORT_ONLY=1
POKEPORT_IMPORT_ROM=<rom> POKEPORT_VERSION=<game> POKEPORT_IDENTITY=<name>
love .` once in `.upstream` and once in the built tree, each with a name of
its own, and `diff -rq` the two folders of the save directory.

## Decisions (gpicart, 2026-12-28)

| What | Decision |
| --- | --- |
| Where the code lives | `exe/` in this repository, as patches over the pinned engine. No fork repository |
| Which mods go in | First two packages, like the cartridges. Then one, with the packs of the Complete cartridge: whoever downloads a program wants it whole, and each mod can be turned off in OPTION |
| Saves | A folder of its own, and a button to bring a save from gen1recomp |
| Platforms | Windows first. Linux if it comes cheap. No Android |
| Updates | Download the new folder. Saves are kept apart from it |
| RecompLauncher | At the end, if at all; the repository's owner sends it |

## Pull requests

| PR | What it does | How it is checked |
| --- | --- | --- |
| 1 | This plan, `exe/build.sh` and `exe/check.sh`: the engine without its launcher, the mod inside, packed | The check stops on a launcher file or ROM data; CI runs the build |
| 2 | Starting with no launcher: stand-ins for what the engine asks of it, this game by default | The mod's drivers run against the built package |
| 3 | An importer of our own: reads the ROM, checks its hash, calls the GPL extraction. `RomImporter.lua` leaves the package | Both ROMs give the same cache as the engine's own import, file by file |
| 4, 5 | The first screen: drop a ROM or pick it with a button, the import's progress, plain words when a ROM is not the right one, the credit line. One pull request: gpicart chose the sketch with the three states together | Pictures of every state; Windows by hand |
| 6, 7 | Icons of our own, where the engine takes them from the launcher's folder; no way from the game to the launcher's screens | A driver draws an icon from each sheet and asks for the launcher: the program ends |
| 8 | Saves: the folder of its own, and asking once to bring those of gen1recomp | By hand, with a folder of saves beside ours: yes, no, and the save in the game's menu |
| 9 | The Windows folder: name, icon, version data, a README | By hand, in an empty folder |
| 10 | The Complete package, with the packs pinned by version | The packs' drivers against it |
| 11 | Releasing: `tools/release.sh` makes the zips, the sums and the source; README and credits | Download the Release and repeat the empty-folder test |
| Later | A Linux package | Runs in CI |
| Later | `recomplauncher.json` and how to send it | The owner sends it |

Functions stay short, one task each.

## Building and trying it

- `exe/build.sh <out>` writes `<out>/tree` and `<out>/game.love`, with this
  mod and the mods the Complete cartridge pins
  (`carts/across_the_sea_complete/cart-template.json`): `exe/packs.py`
  downloads each Release zip and stops if its sha256 is not the pinned one.
  `exe/build.sh <out> plain` leaves them out: quicker, for trying this mod
  alone, and never what is released. Saves are in `tales-across-the-sea`.
- The game also loads any mod folder put in `mods/` inside that save folder,
  and OPTION's MODS turns each on or off. Nothing installs them: the folder
  is copied by hand.
- `exe/driver.sh <out> <driver.lua>` runs one of the mod's drivers against
  that tree, with `tools/driver.sh`'s environment.
- `love <out>/game.love [<rom>...]` starts the game. With both ROMs imported
  it opens on the title; if not, on the first screen below. ROM paths given
  when it starts are taken as if dropped on it, which is also how to try the
  screen with no hands: `xvfb-run love game.love emerald.gba firered.gba`.

## The first screen

Shown while Emerald, or both FireRed and LeafGreen, are not imported
(`exe/src/own/Boarding.lua`; `start.diff` puts it where the launcher was). A
boarding pass for each game over the title's sea, the ship crossing as they
are read, and the licence's credit under the picture. A ROM comes by dropping
its file on the window, by A / START / ENTER / a click (the engine's file
picker), or as an argument. `BoardingView.lua` draws it with the mod's own
title pictures, `BoardingPass.lua` one pass, `BoardingWords.lua` the letters.

The letters are pictures made by `tools/boarding/draw.py` into `exe/assets/`
(in the package: `assets/own/`): the title's lettering, and for the small
ones Pixelify Sans Medium by Stefie Justprince, under the SIL Open Font
License 1.1.

`exe/src/own/NoLauncher.lua` answers for the launcher's modules, which the
engine still names (and gives it our importer under the launcher's name), and `exe/patches/start.diff` makes this game the one that
starts and gives it a save folder of its own (the build writes its name in
`src/own/Variant.lua`).

## Saves from gen1recomp

The package's saves are in a folder of its own, beside gen1recomp's
(`pokemon-love2d`). The first time both games are on board and ours has no
save, `exe/src/own/OldSaves.lua` looks there for Emerald saves: this
Complete cartridge first (it has the same mods), then the normal Emerald,
then the cartridge with this mod alone. If it finds some the first screen asks once, and on a yes copies
the slots and what the mods keep beside them (`mod_storage/emerald`). Their
folder is only read. Either answer is remembered (`old-saves-asked`).

To try it: make `pokemon-love2d/saves/emerald/slot1.lua` beside the identity
the package runs with, start it, press ENTER.

## The Windows folder

`exe/windows.sh <out>` builds the package and makes
`<out>/windows/<the game's name>/`: LOVE 11.5's Windows program (its zip is
downloaded and checked by its sha256) with the package fused to it, LOVE's
libraries, the three licences and `README.txt` (`exe/windows/README.txt`).
`peresed` (`pip install pe_tools`, in a virtual environment where the
system's Python refuses to build it) writes the icon, the name and the mod's
version into the program before the package is fused.

The icon is the label's ship at sunset, without the lettering:
`python3 tools/exe_icon/draw.py` writes `exe/windows/icon.ico` and the
window's `icon.png`. The running window
takes its name and icon from `exe/src/own/Window.lua`.

The program is not signed, so Windows warns the first time; the README says
how to go on.

## The Linux folder

`exe/linux.sh <out>` makes `<out>/linux/<the game's name>/`: LOVE 11.5's
AppImage (downloaded, sha256 checked) unpacked, the package put inside, its
start script told to run it, our name and icon in place of LOVE's, and packed
again. It needs `squashfs-tools`. A fused LOVE keeps its saves in
`~/.local/share/tales-across-the-sea`, beside gen1recomp's, so the question
about old saves works there too.

To try it where there is no FUSE (a container):
`./tales-across-the-sea.AppImage --appimage-extract-and-run [<rom>...]`.
Systems without FUSE 2 need that too, or `libfuse2`: its README says so.
There is no program for macOS: the `.love` with LOVE 11.5, untried.

## Releasing

`exe/release.sh [<out>]` builds the package and writes the Windows zip, the
Linux tar, the `.love` file and their sums: `docs/dev/releasing.md`. The `.love`
is what runs on Linux and macOS with LOVE 11.5, and it is the source.

A start by hand always passes through the first screen, for the moment the
ship takes to leave: the licence wants the engine's credit shown by whatever
starts the game, and that screen has it. Drivers skip it.

## RecompLauncher

The Windows folder carries a `recomplauncher.json` (`exe/windows/recomplauncher.json`),
written after gen1recomp's own: one game, two files asked for (Emerald, and
FireRed or LeafGreen), handed to the program as its arguments. The first
screen reads ROMs named that way only while a game is missing, so a start
with both on board does not read them again.

It has not been tried in RecompLauncher, nor checked against its schema.
Sending the game to their catalogue is the owner's to do.

## Tests

`scripts/test.sh` also runs `exe/tests/*_test.lua`: `old_saves_test.lua`
copies saves on a pretend disk. `exe/tests/leave.lua` is a driver
(`exe/driver.sh`). The first screen has no test of its own: it is looked at.

## The credit and the marks

The licence's term 1 wants the credit clear and visible: the first screen
writes it under the picture, in light letters sized with the window. Its term
3 gives no right to the project's logos, so `assets/logo/` is left out with
the launcher's files (`exe/launcher-files.txt`) and `exe/check.sh` stops a
package that has it.

## What else the engine took from its launcher

- **Icons.** `src/ui/kit/Icons.lua` reads two sheets from the launcher's
  folder. They are Lucide's icons (lucide.dev, ISC License), so
  `tools/exe_icons/draw.py` draws the same ones again from Lucide's own files
  into `exe/assets/lucide/`, and `NoLauncher.lua` points the engine at them.
  When a new engine version names more icons, run the tool again.
- **Going back to the launcher** (EXIT on the title's menu, leaving an online
  room): the program ends (`NoLauncher.leave`, one line of `start.diff`).
  Closing the window already ended it.
- **Any other way to the launcher** starts the game: what the engine gets
  under the launcher's name is `Importer.lua`, and asked to be the launcher
  it boots Emerald.

## Moving to a newer gen1recomp

Change the pin in `tools/upstream.sh`, read its `LICENSE.MD` again (the list
of the launcher's files may have grown: update `exe/launcher-files.txt`), run
`exe/build.sh` and the drivers. The patches stay small on purpose: none edits
one of the engine's big files more than a few lines.

## Risks

- **The importer of our own may grow.** It was sized by reading what the
  engine's one calls, not by writing it. If steps hide in `RomImporter.lua`,
  that pull request is split in two.
- **A new engine version may break a patch.** See above.
- **The licence.** Our reading: no launcher file, the credit shown, the source
  public. It is not legal advice, and later versions may change the terms; a
  pinned version keeps the terms it came with.
- **Windows warns about an unknown program.** Signing it costs money every
  year. It is left out, and the README says what the warning is.

Left out: Android, updating by itself, finding mods from inside the game.
