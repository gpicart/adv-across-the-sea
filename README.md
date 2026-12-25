# Advance: A Tale Across the Sea

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

Kanto and Hoenn in one adventure: choose where to start, take a boat to the other region, and finish both Leagues with one team, one bag and one trainer card.

**Not released yet.** Both stories can be played in one game, from NEW GAME to both Leagues.

## What you get

- **Two regions, one adventure.** NEW GAME asks where it begins, Kanto or Hoenn, and that region's own opening plays. Kanto is inside Emerald, with its people, story, trainers, wild POKéMON, music and special places, the Sevii Islands too. There is one save, one team, one bag, one Pokedex and one trainer card: a passport with sixteen badges.
- **Who you are.** Red, Leaf, Brendan or May, in either region.
- **A first POKéMON from three generations**, Kanto's, Johto's or Hoenn's, and another one when you reach the second region.
- **A boat.** With three badges its captain, in Vermilion City or Slateport City, takes you to the other region. The professor there welcomes you, and its story goes on from right after its opening. You can go back at any time.
- **The other region keeps up.** Its trainers and wild POKéMON are stronger the more badges you bring from across the sea, so either order works. OPTIONS has it on the page REGIONS: LEVELS, BY BADGES or ORIGINAL.
- **A rival who travels too.** ATLAS is a young mapmaker who draws Kanto and Hoenn on one sheet. You meet him in both regions, and the last battle is in the middle of the sea, for the CHAMPION of both.
- **The SEA MAP.** His finished map is yours after that battle. It is a KEY ITEM that shows where each legendary POKéMON you have not caught is, in both regions.

Johto comes later ([its plan](docs/dev/johto-plan.md)). The plan of the rest is [docs/dev/plan.md](docs/dev/plan.md), and how to work on it, [CONTRIBUTING.md](CONTRIBUTING.md).

## What it needs

- gen1recomp 0.4.20 or later.
- Your own Emerald ROM, and your own FireRed or LeafGreen ROM, both imported in the launcher. It runs on Emerald. Without the second one the mod does not start, and says which is missing.

There will be two ways to play it once it is released: the cartridge (`across_the_sea-<version>.g1rcart`), which installs the mod and keeps its saves apart from your Emerald's, or the mod alone, on your Emerald saves.

A save made in Kanto needs the mod. Without it, it opens with you at home in Hoenn: do not save there, turn the mod on again and you are back in Kanto.

It needs no other mod, and it knows what to do when these are installed too.

With [Advance Pokedex](https://github.com/gpicart/adv-dex/blob/main/adv_pokedex/README.md) 0.2.0 or later, the Pokedex is that one, with a book for each region. Without it, it is Emerald's, with both regions too.

With [Advance Scaling](https://github.com/gpicart/adv-challenge) 0.2.0 or later, the levels are that mod's business instead of the badges'. Arriving in the second region for the first time turns on its LEVEL SCALING and WILD SCALING, and both can be changed in OPTIONS, on the CHALLENGE page.

It does the same as `two_shores` and `kanto_hoenn`: use only one of them.

## For other mods

    local sea = mod.find("adv_across_the_sea")
    if sea then
      sea.exports.regionOf(mapId)   -- "kanto"; nil on Emerald's own maps
      sea.exports.character()       -- "red", "leaf", "brendan" or "may"; nil in a save from before the choice
      sea.exports.trio("kanto")     -- the first POKéMON's generation there, or in "hoenn": "kanto", "johto" or "hoenn"; nil until it is chosen
      sea.exports.pokedexBooks()    -- the regional Pokedexes to show, the player's region first; (true) for all
      sea.exports.regions()         -- a row for each region, the player's first
    end

A row of `regions()` has `id` ("kanto", "hoenn"), `name`, `game` ("firered", "leafgreen", "emerald"), `family` ("frlg", "rse") and `owns(mapId)`. `flag(name)`, `var(name)`, `trainer(id)`, `trainerClass(name)` and `sprite(id)` turn what the region's own game uses into the number it has here, and `ownTrainer(id)` turns a trainer back (nil for another region's). `badges()`, `hasBadge(n)`, `setBadge(n, on)` and `league()` are about the save being played. Ask for them from `game.ready` on. Nothing here changes when the mod is off: `mod.find` answers nil.

A mod that puts Pokemon on Kanto's maps can export `mapsOf(species)`, a list of map ids; the Pokedex's AREA asks Advance Wild for it.

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## Credits

Made by [gpicart](https://github.com/gpicart), with Claude (Anthropic) as co-author.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
