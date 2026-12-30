# Working on this repository

A Tale Across the Sea is developed here: every change is a pull request to `main`, except those of Johto, which go to the branch `johto` until it is finished ([its plan](docs/dev/johto-plan.md)). These are the rules a pull request follows.

## The rules

- **English.** Code, comments, docs, commit messages and pull requests are in English.
- **No private name or address.** Commits are made with a GitHub no-reply address (`<id>+<login>@users.noreply.github.com`), as author and as committer.
- **No ROM and nothing extracted from one**: no ROM, save, state, cache or game data. The player supplies their own ROM. Facts the mod needs about the games are typed by hand.
- **Never touch the engine.** Public hooks first; patches (permission `engine_internals`) only where no hook exists.
- **No file over 1 MiB**, and no screenshots or mock-ups in the repository.
- **Short functions**: up to about 40 lines, one job each.
- **One squashed commit per pull request.**
- **A feature starts with a plan** in `docs/dev/`. Bug fixes and very small changes skip this.
- **What the player sees is written down.** A change the player can notice adds its line to `CHANGELOG.md` and updates the README in the same pull request.

## Layout

- `adv_across_the_sea/`: the mod (`manifest.json`, `main.lua`, `src/`, `tests/`). Its tests are `adv_across_the_sea/tests/*_test.lua`; they run on LuaJIT from the repository's root, with gen1recomp's modules taken from `.upstream/`.
- `tools/`: the engine pin (`upstream.sh`), the game driver (`driver.sh`), the long run through the regions (`journey/`), the Release's zip and cartridges (`release.sh`, `pins.py`), the public and identity checks. `upstream.sh` is shared as it is with gpicart/adv-day and the other Advance mods: a change to one goes to all.
- `tools/porymap/`: Johto's outside maps to and from Porymap, a map editor ([porymap.md](docs/dev/porymap.md)).
- `carts/`: the cartridges ([carts/README.md](carts/README.md)).
- `docs/dev/`: plans, how to release ([releasing.md](docs/dev/releasing.md)), the mod index entry.

## Before a pull request

    scripts/preflight.sh --title "<title>" --body-file <body.md>   # before opening it
    scripts/preflight.sh --pr <number>                             # before asking for the merge

It merges `origin/main` into the branch, then runs `luacheck .`, every suite (`scripts/test.sh`), `tools/public_check.sh` and `tools/identity_check.sh`.

## Drivers

A driver plays the real game headless with the mod installed. It needs the player's own ROMs, Emerald's and FireRed's (or LeafGreen's):

    tools/upstream.sh
    export EMERALD_ROM=<path> FIRERED_ROM=<path>
    tools/driver.sh adv_across_the_sea/tests/drivers/walk.lua   # doors, water, edges, both regions
    tools/driver.sh adv_across_the_sea/tests/drivers/roamers.lua # who roams in each region
    tools/driver.sh adv_across_the_sea/tests/drivers/story.lua  # talking, trainers, floors, music in Kanto
    DRIVER_SHARDS=3 DRIVER_SPEED=3 tools/driver.sh adv_across_the_sea/tests/drivers/opening.lua # NEW GAME to the first badge; in Johto, to the EGG
    DRIVER_SHARDS=4 DRIVER_SPEED=3 tools/driver.sh adv_across_the_sea/tests/drivers/starters.lua # the nine first Pokemon in the three regions, each with its rival
    DRIVER_SHARDS=4 DRIVER_SPEED=6 tools/driver.sh adv_across_the_sea/tests/drivers/rival.lua # the mapmaker, everywhere he waits, winning and losing
    DRIVER_SHARDS=4 DRIVER_SPEED=3 tools/driver.sh adv_across_the_sea/tests/drivers/boat.lua # the boat, both ways and back, and on to the first badge
    tools/driver.sh adv_across_the_sea/tests/drivers/briney.lua # MR. BRINEY's four trips: his boat keeps clear of ours
    tools/driver.sh adv_across_the_sea/tests/drivers/levels.lua # the levels by badges, in battles of both regions
    tools/driver.sh adv_across_the_sea/tests/drivers/regionlock.lua # FRESH START: captain, team, battles, EXP. and scaling; PART=losing for one part
    DRIVER_SHARDS=4 DRIVER_SPEED=3 tools/driver.sh adv_across_the_sea/tests/drivers/characters.lua # Red, Leaf, Brendan and May, everywhere they are seen
    tools/driver.sh adv_across_the_sea/tests/drivers/saves.lua  # save, close, continue, lose, both regions
    tools/driver.sh adv_across_the_sea/tests/drivers/map.lua    # wall map, TOWN MAP, PokeNav, Pokedex, both regions
    DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/fly.lua # every Fly point, inside a region and across
    tools/driver.sh adv_across_the_sea/tests/drivers/safari.lua # Kanto's special places, one driver each: also
                                                                # corner.lua, seeker.lua, tower.lua, league.lua
    tools/driver.sh adv_across_the_sea/tests/drivers/passport.lua # the trainer card, both sides
    tools/driver.sh adv_across_the_sea/tests/drivers/bag.lua    # both games' key items, and room for all
    tools/driver.sh adv_across_the_sea/tests/drivers/padbag.lua # the bag on the POKéPAD, everything it does on the map
    tools/driver.sh adv_across_the_sea/tests/drivers/padbagplaces.lua # and in battle, in a shop, at the item PC, from the team and for berries
    tools/driver.sh adv_across_the_sea/tests/drivers/padshop.lua # buying on the POKéPAD: how many, no money, no room, TMs, decorations, every shop's prices
    tools/driver.sh adv_across_the_sea/tests/drivers/machines.lua ../adv-moves/adv_split ../adv-moves/adv_movesets # what the cards of the TMs say, in the bag and in a shop
    tools/driver.sh adv_across_the_sea/tests/drivers/padoptions.lua # OPTIONS on the POKéPAD: every row, its values and its help; also with every adv_* mod
    tools/driver.sh adv_across_the_sea/tests/drivers/padsettings.lua # and what it opens: CONTROLS, MODS and SHADER FX
    tools/driver.sh adv_across_the_sea/tests/drivers/names.lua  # the keyboard for names, and remembering a move
    tools/driver.sh adv_across_the_sea/tests/drivers/contests.lua  # CONTESTS, the POKéBLOCK CASE and the sign of a place
    tools/driver.sh adv_across_the_sea/tests/drivers/padpc.lua # the PC on the POKéPAD: its menus, its items and the MAILBOX
    tools/driver.sh adv_across_the_sea/tests/drivers/padboxes.lua # the BOXES of POKéMON: one, several, items, names and wallpapers
    tools/driver.sh adv_across_the_sea/tests/drivers/boxes.lua  # the paper boxes: talking, menus, money, a battle, CLASSIC
    tools/driver.sh adv_across_the_sea/tests/drivers/calls.lua  # the calls that come in, ours and Emerald's
    DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/homecalls.lua # the calls about the houses for sale: who calls, once, and not to who has bought it
    tools/driver.sh adv_across_the_sea/tests/drivers/shopcalls.lua ../adv-moves/adv_movesets # the professors' call about the new TMs
    tools/driver.sh adv_across_the_sea/tests/drivers/phone.lua  # the POKéPAD's PHONE: contacts of the three regions, calling them
    tools/driver.sh adv_across_the_sea/tests/drivers/devon.lua  # where the POKéNAV went: MR. STONE and the scientist outside, also with MENU on CLASSIC
    tools/driver.sh adv_across_the_sea/tests/drivers/seapeople.lua # the nurses who are cousins, the MAGIKARP salesman of SLATEPORT CITY and the bird's shadow
    tools/driver.sh adv_across_the_sea/tests/drivers/stones.lua # LILYCOVE's clerk of the stones; also beside ../adv-dex/adv_evos
    DRIVER_SHARDS=4 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/home.lua # CELADON CITY's house for sale: locked, bought, its bed and its PC, saved in
    DRIVER_SHARDS=5 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/home_decor.lua # that house decorated: the present, each kind of piece, dolls on the floor, what is stepped on, saved with it
    DRIVER_SHARDS=2 DRIVER_SPEED=4 tools/driver.sh adv_across_the_sea/tests/drivers/many_decor.lua # more decorations than the game lets, in that house and in a SECRET BASE: thirty pieces and more dolls than fourteen, put and put away, saved with them
    DRIVER_SHARDS=2 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/home_hours.lua ../adv-day/adv_day # both houses in the morning, by day, in the evening and at night, full of decorations; without adv_day, always day
    DRIVER_SHARDS=5 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/decor_counter.lua # the decorations of CELADON CITY's DEPT. STORE: each list, buying, HALF PRICES, also with MENU on CLASSIC
    DRIVER_SHARDS=8 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/home_clerks.lua ../adv-moves/adv_items ../adv-moves/adv_movesets ../adv-moves/adv_learn # the clerks of that house: hired, put, moved and sent away, what SHOP sells, CHEAP IMPROVEMENTS, saved with them; also without the other mods
    DRIVER_SHARDS=2 DRIVER_SPEED=4 tools/driver.sh adv_across_the_sea/tests/drivers/lent_clerks.lua ../adv-moves/adv_items ../adv-moves/adv_learn # the ITEMS clerk and the TRAINER of the house of ROUTE 40 and of a SECRET BASE, in a game just opened
    DRIVER_SHARDS=4 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/home_yard.lua # its yard: both ways of the back door, the WAILMER PAIL, a BERRY planted, watered and picked, GARDEN and GARDENER
    DRIVER_SHARDS=3 DRIVER_SPEED=4 tools/driver.sh adv_across_the_sea/tests/drivers/apricorn_beds.lua # APRICORNS in the beds of the yards: chosen among the BERRIES, watered, grown, picked, saved, and looked after by the GARDENER
    DRIVER_SHARDS=6 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/home_pen.lua # the pen of that yard: who comes at each hour, run from, beaten and caught, HONEY, its sign, PEN 1 to 3, saved with them
    DRIVER_SHARDS=2 DRIVER_SPEED=4 tools/driver.sh adv_across_the_sea/tests/drivers/home_year.lua # a year in one game with every home: decorations, SHOP, garden and pen of each, saved and continued; battles lost in the yards
    DRIVER_SHARDS=5 DRIVER_SPEED=4 tools/driver.sh adv_across_the_sea/tests/drivers/home_bases.lua # Hoenn's SECRET BASES: HIRE, the YARD DOOR, their yard and pen, a base left for another
    DRIVER_SHARDS=6 DRIVER_SPEED=2 tools/driver.sh adv_across_the_sea/tests/drivers/route40_home.lua # Johto's house: bought from both sides, its room, SHOP and pen by Johto's BADGES, its yard, the woods beside Olivine City, and the decorations of Goldenrod City's DEPT. STORE
    DRIVER_SHARDS=14 tools/driver.sh adv_across_the_sea/tests/drivers/rocket.lua # JESSIE, JAMES and MEOWTH: each meeting, with a team, with one POKéMON, losing, and past them
    tools/driver.sh adv_across_the_sea/tests/drivers/gsball.lua # the GS BALL: OAK's call, KURT's day, and CELEBI at the shrine: beaten, caught, and losing
    DRIVER_SHARDS=5 tools/driver.sh adv_across_the_sea/tests/drivers/heist.lua # the end of JESSIE, JAMES and MEOWTH: the SEA MAP in each port, won and lost, her call, and the battle of each week
    tools/driver.sh adv_across_the_sea/tests/drivers/summary.lua # the POKéPAD's summary of a POKéMON, every page
    tools/driver.sh adv_across_the_sea/tests/drivers/rematches.lua # Kanto's trainers in the PHONE: numbers, calls, rematches
    tools/driver.sh adv_across_the_sea/tests/drivers/running.lua # running with B in buildings of the three regions, on the ground that slows, and without the shoes
    DRIVER_SHARDS=4 tools/driver.sh adv_across_the_sea/tests/drivers/trainer_pairs.lua # Kanto's and Johto's trainers who fight together, each pair
    tools/driver.sh adv_across_the_sea/tests/drivers/way_out.lua # whoever has lost does not shut the player in; PART=burned in Johto, PART=maps looks at every map
    tools/driver.sh adv_across_the_sea/tests/drivers/free_ground.lua # a game saved inside something solid goes on beside it
    tools/driver.sh adv_across_the_sea/tests/drivers/duos.lua # LANCE beside the player, and ARCHER with ARIANA
    DRIVER_SHARDS=4 DRIVER_SPEED=6 tools/driver.sh adv_across_the_sea/tests/drivers/finale.lua # his later meetings, the middle of the sea and the rematch
    tools/driver.sh adv_across_the_sea/tests/drivers/legendmap.lua # the SEA MAP: its marks, the BAG and SELECT
    DRIVER_SPEED=6 DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/weather.lua # the mapmaker keeps his weather up
    tools/driver.sh adv_across_the_sea/tests/drivers/tutors.lua # the three moves of Cape Brink
    DRIVER_SPEED=20 DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/lessons.lua # Teachy TV, Fame Checker
    DRIVER_SPEED=1 tools/driver.sh adv_across_the_sea/tests/drivers/bigball.lua # the big Poké Ball before a battle, with pictures
    tools/driver.sh adv_across_the_sea/tests/drivers/title.lua  # the title screen, its buttons and pictures of it
    tools/driver.sh adv_across_the_sea/tests/drivers/dex.lua    # Emerald's Pokedex with both regions
    tools/driver.sh adv_across_the_sea/tests/drivers/advdex.lua ../adv-dex/adv_pokedex # Advance Pokedex with both
    tools/driver.sh adv_across_the_sea/tests/drivers/johto.lua  # Johto's maps: every cell and every door
    tools/driver.sh adv_across_the_sea/tests/drivers/signs.lua  # the sign with the name of each place of Johto
    tools/driver.sh adv_across_the_sea/tests/drivers/newbark.lua # New Bark Town's story, up to the first battle with Silver
    tools/driver.sh adv_across_the_sea/tests/drivers/regions.lua # what other mods ask of each region
    tools/driver.sh adv_across_the_sea/tests/drivers/memory.lua # memory over a long run
    tools/maps.sh                                               # every map of Kanto against FireRed
    tools/events.sh                                             # every event of Kanto against FireRed (7 min; LATE=1 after the League)

The long run plays the whole story, the regions in one game, with the story bot of [adv-dex](https://github.com/gpicart/adv-dex). It takes about half an hour with our other mods, and leaves a save at every stop, so it can go on from any of them. `tools/journey/run.sh` says the rest at its top:

    JOURNEY=hoenn STORY_BOT=../adv-dex tools/journey/run.sh ../adv-*/adv_*   # or JOURNEY=kanto, or JOURNEY=johto, from its NEW GAME to its HALL OF FAME, or JOURNEY=all, the three regions in one game

With LeafGreen: `REGION_GAMES=leafgreen LEAFGREEN_ROM=<path>` for the first eight, `GAME=leafgreen` for the others. `without.lua` (a save opened without the mod) and `cart.lua` (the cartridge) say at their top how to run them.

Each game is imported once into the LOVE identity `adv-mods-drivers` and reused after that. LOVE 11.5, xvfb and, for `maps.sh`, Python's Pillow are needed (`apt-get install love luajit xvfb python3-pil`). What they write are pictures and data of the games: never commit it.
