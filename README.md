# Advance: A Tale Across the Sea

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

![The cartridge's label](carts/across_the_sea/label.png)

Play Kanto, Johto and Hoenn in the same save, with the same team. Start in the region you want. With three badges you can take a boat to the other two, and from then on you go back and forth whenever you like.

That is 24 gyms, three Leagues, the Sevii Islands and the Battle Frontier on one trainer card.

**[Download](https://github.com/gpicart/adv-across-the-sea/releases/latest)** · **[How to install](#installing)** · **[Pictures](https://github.com/gpicart/adv-across-the-sea/releases/latest/download/across-the-sea-pictures.png)** · **[Guide](docs/guide.md)** · **[Changelog](CHANGELOG.md)**

This is a beta. The three regions can be played from start to end, but there may be bugs. If you find one, open an [issue](https://github.com/gpicart/adv-across-the-sea/issues).

## What you can do

- **Play three whole games as one.** Every story, every gym, the Safari Zones, the Game Corners and the Trainer Tower. Each region remembers how far you got.
- **See Johto drawn again.** It is Gold, Silver and Crystal's, in the style of the other two. It needs no ROM of its own. In gen1recomp, with your Crystal, Gold or Silver imported too, it plays that game's music.
- **Take everything with you.** Your team, your bag, your money and your boxes cross with you.
- **Choose the order.** A region gets stronger with the badges you bring from the others.
- **Start with any of nine Pokemon**, from Kanto, Johto or Hoenn. When you reach each of the other regions, its professor gives you another one.
- **Play as Red, Leaf, Ethan, Lyra, Brendan or May**, in any region.
- **Start over in each region, if you want.** With [Fresh Start](#fresh-start) on, Pokemon above a region's maximum level cannot battle there.
- **Fight more double battles.** In Kanto and Johto, many trainers fight in pairs: when one sees you, the other comes along. In Johto, LANCE battles beside you against TEAM ROCKET.
- **Buy a house** in Celadon City and another by the sea on Johto's Route 40, with
  a bed that heals your team and a PC, and decorate them with everything a Hoenn
  SECRET BASE can have. The DEPT. STOREs of Celadon City and Goldenrod City sell
  decorations too. From its PC you can hire a clerk with a shop,
  another with the 50 TMs and a move tutor, and choose where they stand.
  [Advance Moves](https://github.com/gpicart/adv-moves) brings two more, for items to hold and for EVs, IVs and natures,
  and new moves for the others. In its yard you grow BERRIES as
  in Hoenn, and wild POKéMON of the region visit its pen. Your SECRET BASE in
  Hoenn can have the clerks too, and a door to a yard of its own.
- **Fill a passport.** The trainer card has room for the 24 badges and the three Leagues, and counts how many times you crossed the sea.
- **Meet ATLAS**, a young mapmaker and your rival everywhere. After the three Leagues he has one last trip for you.

You do not need any other mod.

## Roadmap

What comes next. None of this is in the game yet.

- **HeartGold and SoulSilver events**: the extra events of those two games.
- **Elite All Stars**: a new final challenge, for those who have won the Leagues of all three regions.

## Fresh Start

An option for starting over in each region, so you don't cross the sea with a team that beats everybody.

With it on, each region has a maximum level. A Pokemon above it cannot battle there. The badges you win in that region raise the maximum:

| Badges in the region | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Kanto | 19 | 26 | 29 | 34 | 48 | 48 | 52 | 55 | 68 |
| Johto | 19 | 24 | 28 | 33 | 38 | 42 | 45 | 50 | 63 |
| Hoenn | 20 | 24 | 29 | 34 | 36 | 38 | 47 | 51 | 63 |

For example, you arrive in Hoenn with a level 40 Charizard and no Hoenn badges. The maximum is 20, so Charizard cannot battle and you need other Pokemon. With your sixth Hoenn badge the maximum is 47, and Charizard can battle again.

- You can still travel with a locked Pokemon. It has a padlock on it, and it can Cut, Surf and Fly.
- Pokemon stop gaining experience at the maximum, and Rare Candies do not take them past it.
- It starts with your first boat trip and works in every region, each with its own badges. A region whose League you have won has no maximum.
- The captain tells you the maximum before you sail, and you can change your team from the boxes when you arrive.
- With [Advance Scaling](https://github.com/gpicart/adv-challenge/blob/main/adv_scaling/README.md), trainers go by the Pokemon you can use, not by the locked ones. Leaders and other bosses can go up to the region's maximum level.

It is off by default. Turn it on in OPTIONS, under CHALLENGE.

## The POKéPAD

START opens a new menu, the same in every region, with new screens for the bag, the team, the boxes, the PC, the map, the shops and the options. You can go back to the original ones in OPTIONS.

- **Boxes** anywhere, without looking for a PC.
- **A phone** for each region. 53 trainers in Kanto and 32 in Johto give you their number and call you for a rematch, as in Hoenn, where they start with your second badge instead of the fifth. In Hoenn you also get the numbers of the trainers you beat before you could call. The Day Cares call you when there is an Egg.
- **A radio**, with stations of its own in each region. Some tell where wild Pokemon are at that hour, some have prizes, and in each region two play its songs without a pause while you walk. Professor Oak gives it to you in Kanto, and Mr. Stone in Hoenn. In Johto it is the prize of the Radio Tower's questions.
- **Contests**, which shows how good each of your Pokemon is at them, and its ribbons.
- **Today**, a page with what there is to do each day in every region.

## Comfort

- Use HMs without teaching them: having the HM and its badge is enough. To fly, press A on a city of the map.
- Forget the move of an HM like any other, without going to the Move Deleter.
- An autosave that does not touch your own save.
- Retry a boss you lost to, with the HP, the bag and the money you had before the battle.
- Use another Repel when one ends, heal faster, get double money or pay half prices.

You can turn each one on or off in OPTIONS, under COMFORT.

## What you need

- **Two ROMs of your own**: Emerald, and FireRed or LeafGreen. It runs on Emerald.
- gen1recomp 0.4.20 or later, with both ROMs imported in its launcher. The game as its own program does not need it.
- Optional: Crystal, Gold or Silver, imported in the launcher too, for Johto's music. The game as its own program cannot import it yet, and plays songs of your other two games there.

## Installing

From the [latest Release](https://github.com/gpicart/adv-across-the-sea/releases/latest), the game as its own program or, in gen1recomp, one of the three after it.

**Its own program**, for Windows (`tales-across-the-sea-<version>-windows.zip`) and for Linux (`tales-across-the-sea-<version>-linux-x86_64.tar.gz`). Unpack it, open the `.exe` or the `.AppImage` and give it your two ROMs: there is nothing else to install. It has the four packs of the complete cartridge inside; each of their mods can be turned off in OPTION, under MODS. It keeps its saves in a folder of its own, and offers once to copy the Emerald saves you have in gen1recomp. Windows warns that it is not signed.

On a Mac there is no program yet. Install [LOVE 11.5](https://love2d.org) and open `tales-across-the-sea-<version>.love` with it. Nobody has tried it on a Mac.

In gen1recomp:

- **The cartridge** (recommended): `across_the_sea-<version>.g1rcart`. Import it in the launcher, under Emerald's Custom Carts. It installs the mod and keeps its saves apart from your Emerald's.
- **The complete cartridge**: `across_the_sea_complete-<version>.g1rcart`. The same, with [Advance Dex](https://github.com/gpicart/adv-dex), [Advance Challenge](https://github.com/gpicart/adv-challenge), [Advance Moves](https://github.com/gpicart/adv-moves) and [Advance Day](https://github.com/gpicart/adv-day) installed too. It has saves of its own: a game started on one cartridge does not show up on the other.
- **The mod alone**: `adv_across_the_sea-<version>.zip`. Drop it on the launcher. It plays on your Emerald saves.

**Do not save without the mod** in a game you left in Kanto or Johto: turn the mod on again and you are back there. More in [the guide](https://github.com/gpicart/adv-across-the-sea/blob/main/docs/guide.md).

It does the same as `two_shores` and `kanto_hoenn`: use only one of them.

## Works with

These are optional and work in every region. The complete cartridge has them all: [Advance Dex](https://github.com/gpicart/adv-dex), [Advance Moves](https://github.com/gpicart/adv-moves), [Advance Challenge](https://github.com/gpicart/adv-challenge) and [Advance Day](https://github.com/gpicart/adv-day).

With a mod that shows the map in 3D, [Voxel Diorama](https://github.com/Tooandorisu/Voxel-Diorama) or [SuperVoxel69](https://github.com/bryanthaboi/supervoxel69), Kanto and Johto are in 3D too. Use only one of them.

How to work on it: [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits

- Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.
- [gen1recomp](https://github.com/bryanthaboi/gen1recomp), by BOIS CLUB GAMES, LLC and its contributors: the engine all of this runs on.
- [pret](https://github.com/pret)'s disassemblies and decompilations, the reference for how the original games work.
- Johto follows the maps and the story of Crystal and the look of HeartGold and SoulSilver, all by GAME FREAK. Its maps, texts and pictures were made for this mod, many of the pictures with the help of Google's Gemini. No file of those games is in it.
- Pokemon belongs to Nintendo, Creatures Inc. and GAME FREAK inc. This is an unofficial fan project, not affiliated with them or with BOIS CLUB GAMES.

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
