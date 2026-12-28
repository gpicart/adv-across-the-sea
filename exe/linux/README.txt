@TITLE@ @VERSION@

A fan game. You need your own ROMs of Pokemon Emerald and of Pokemon FireRed
or LeafGreen: none comes with it.

To play
  1. Open "@NAME@.AppImage" (64-bit PCs). If a double click does nothing,
     see below.
  2. Drag your two ROMs onto the window, or press A or ENTER to pick each
     file. This is asked once.
  3. If you played Emerald in gen1recomp, it asks once whether to bring those
     saves. They are copied: gen1recomp keeps its own.

If it does not open
  - The file must be allowed to run: its properties, "allow executing", or
        chmod +x @NAME@.AppImage
  - AppImages need FUSE 2, which newer systems leave out (Ubuntu: the package
    libfuse2 or libfuse2t64). Without it, this runs it all the same:
        ./@NAME@.AppImage --appimage-extract-and-run

Your saves are in ~/.local/share/tales-across-the-sea. To update, unpack
the new version anywhere: the saves stay.

Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC
(https://github.com/bryanthaboi/gen1recomp)

The game runs on gen1recomp without its launcher, with LOVE 11.5. It is free
software under the GPL, version 3 (LICENSE.txt, LICENSE-gen1recomp.txt,
LICENSE-LOVE.txt). Its source, and how this folder is built from it:
https://github.com/gpicart/adv-across-the-sea (docs/dev/exe-plan.md)

Pokemon is a trademark of Nintendo, Creatures and GAME FREAK. This is not
made or endorsed by them.
