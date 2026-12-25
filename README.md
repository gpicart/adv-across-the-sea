# Advance: A Tale Across the Sea

A mod for gen1recomp. Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC (https://github.com/bryanthaboi/gen1recomp).

Kanto and Hoenn in one adventure: choose where to start, take a boat to the other region, and finish both Leagues with one team, one bag and one trainer card.

**In development: not playable yet.** Kanto is inside Emerald, with its people, story, trainers, wild Pokemon and music. The choice of where to start, the boat and the rest come next, in the order of [docs/dev/plan.md](docs/dev/plan.md). How to work on it: [CONTRIBUTING.md](CONTRIBUTING.md).

## What it needs

- gen1recomp 0.4.20 or later.
- Your own Emerald ROM, and your own FireRed or LeafGreen ROM, both imported in the launcher. It runs on Emerald. Without the second one the mod does not start, and says which is missing.

It does the same as `two_shores` and `kanto_hoenn`: use only one of them.

## For other mods

    local sea = mod.find("adv_across_the_sea")
    if sea then
      sea.exports.regionOf(mapId)   -- "kanto"; nil on Emerald's own maps
    end

## What the license does not cover

The Pokemon games, and the names, text, graphics and music read from them at runtime, belong to their owners and are not part of this mod. This repository holds no ROM and nothing extracted from one; the player supplies their own.

## License

GPLv3 with gen1recomp's Additional Terms; see [LICENSE.md](LICENSE.md).
