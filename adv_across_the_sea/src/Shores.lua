-- Where the boat sails between: one row a region.
--
--   region      its row in Regions.lua, or Johto.lua's; none for Emerald's own
--   east        how far to the east it is among them: the crossing's picture
--               goes that way or the other
--   own         the numbers this mod keeps for it among the save's flags
--               and variables: no game uses them
--   badges      its first badge's flag; the other seven follow it
--   won         the flag of its CHAMPION, when it is not the games' own
--   starter     the variable that says which of the three was the first
--               POKéMON there
--   begun       the variable that says its opening is over, and from when
--   harbour     the pier the boat sails from: the first trip of all takes
--               three of the region's badges, and the others none
--   landing     where it lands until the player knows the way to the pier (or
--               has three badges there), near the start of its story: the
--               boat stays there, so that the player can always go back, until
--               then (Voyage:hasMoved)
--   welcome     what its professor says on the landing: `first` offers the
--               first POKéMON of the region; `ask` ends with a question
--               that the player answers with the rival's name;
--               `levels` is said when SecondRegion.lua turned something on,
--               `badges` when the badges made the region stronger
--   rest        the heal place until the player rests somewhere: in a region
--               that is read from no game, a place of its own
--   taken       the balls that are not on its professor's table any more, by
--               the kind of the first POKéMON: the rival took one
--   after       what its opening leaves behind, by the names of its game.
--               Read from a game played with tests/drivers/opening.lua: what
--               was different between NEW GAME and the POKéDEX with the
--               first rival beaten.  `girl` is what changes for her.  In
--               Johto, what its scenes write until Elm has the EGG.
--   mended      what every save has to have, for those of before `after` was
--               right: the flag `set` once `var` got to `from`
--
-- A place has the player's cell (`lands`), the captain's and the boat's: the
-- ship is drawn around that one (FerryHull.lua says how far).  With `facing`
-- "down" it is seen from its bow, and with `isMoored` too that cell is the edge
-- of a pier on its left, with a cell of water between them: who surfs along the
-- pier has a way.  `over` is the next map, where that ship lies on the water,
-- and the boat's cell as that map counts.  `name` is what the captain calls the place,
-- and on a landing it comes after "I'll leave you".  A pier's `known` is the
-- flag that says that the player can get to it by land.
return {
  {
    region = "kanto",
    name = "KANTO",
    east = 3,
    own = { seeded = 0x2F00, noBoat = 0x2F01, noProfessor = 0x2F02, welcome = 0x2FF00 },
    badges = "FLAG_BADGE01_GET",
    starter = "VAR_STARTER_MON",
    begun = { var = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", from = 6 },
    harbour = {
      map = "FR_VERMILION_CITY",
      name = "VERMILION CITY",
      known = "FLAG_WORLD_MAP_VERMILION_CITY",
      lands = { x = 35, y = 29, facing = "down" },
      captain = { x = 35, y = 30, facing = "up" },
      boat = { x = 35, y = 33 },
    },
    landing = {
      map = "FR_PALLET_TOWN",
      name = "in PALLET TOWN",
      lands = { x = 9, y = 16, facing = "up" },
      captain = { x = 8, y = 16, facing = "right" },
      boat = { x = 8, y = 19, facing = "down" },
      professor = { x = 9, y = 15, facing = "down", sprite = "OBJ_EVENT_GFX_PROF_OAK" },
    },
    welcome = {
      hello = "OAK: Welcome to KANTO, {PLAYER}!\nThe other professors wrote to me.\\p"
        .. "Your POKéDEX is ready for the\nPOKéMON of this region, too.",
      first = "OAK: Every TRAINER in KANTO sets\nout with a POKéMON from me.\\p"
        .. "So will you!\nWhich one will it be?",
      ask = "OAK: You will meet my grandson.\nHe is a TRAINER, like you.\\p"
        .. "…Erm, what was his name now?",
      gift = "OAK: That's right! It's {RIVAL}!\\p"
        .. "He heard that you were coming, and\nhe can't wait to battle you.\\pTake these with you!",
      levels = "OAK: Your team is far ahead of\nthe TRAINERS here!\\p"
        .. "From now on, TRAINERS and wild\nPOKéMON keep up with your levels.\\p"
        .. "You can change that in OPTIONS, on\nthe CHALLENGE page.",
      badges = "OAK: The TRAINERS here heard\nabout all your BADGES!\\p"
        .. "The more you have, the stronger\nKANTO is.\\p"
        .. "You can change that in OPTIONS: it's\ncalled LEVELS.",
      bye = "OAK: The first GYM you can enter is\nin PEWTER CITY, to the north.\\p"
        .. "My LAB is right here in town.\nCome and see me any time!",
    },
    rest = "HEAL_LOCATION_PALLET_TOWN",
    after = {
      set = {
        "FLAG_BEAT_RIVAL_IN_OAKS_LAB", "FLAG_HIDE_BULBASAUR_BALL", "FLAG_HIDE_SQUIRTLE_BALL",
        "FLAG_HIDE_CHARMANDER_BALL", "FLAG_PALLET_LADY_NOT_BLOCKING_SIGN", "FLAG_VISITED_OAKS_LAB",
        "FLAG_HIDE_RIVAL_IN_LAB", "FLAG_HIDE_POKEDEX", "FLAG_OPENED_START_MENU",
      },
      clear = { "FLAG_HIDE_OAK_IN_HIS_LAB" },
      vars = {
        VAR_MAP_SCENE_PALLET_TOWN_OAK = 1, VAR_MAP_SCENE_VIRIDIAN_CITY_OLD_MAN = 1, VAR_MAP_SCENE_ROUTE22 = 1,
        VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB = 6, VAR_MAP_SCENE_VIRIDIAN_CITY_MART = 2,
        VAR_MAP_SCENE_PALLET_TOWN_RIVALS_HOUSE = 1, VAR_MAP_SCENE_PALLET_TOWN_SIGN_LADY = 2,
        VAR_MAP_SCENE_POKEMON_CENTER_TEALA = 1,
      },
    },
  },
  {
    name = "HOENN",
    east = 1,
    own = { seeded = 0x2F10, noBoat = 0x2F11, noProfessor = 0x2F12, welcome = 0x2FF10 },
    badges = "FLAG_BADGE01_GET",
    starter = "VAR_STARTER_MON",
    begun = { var = "VAR_BIRCH_LAB_STATE", from = 5 },
    harbour = {
      map = "EM_SLATEPORT_CITY",
      name = "SLATEPORT CITY",
      known = "FLAG_VISITED_SLATEPORT_CITY",
      lands = { x = 36, y = 40, facing = "right" },
      captain = { x = 37, y = 40, facing = "left" },
      boat = { x = 38, y = 39, facing = "down", isMoored = true, over = { map = "EM_ROUTE134", x = -2, y = 39 } },
    },
    landing = {
      map = "EM_ROUTE104",
      name = "near PETALBURG CITY",
      lands = { x = 16, y = 57, facing = "up" },
      captain = { x = 15, y = 57, facing = "right" },
      boat = { x = 13, y = 59, facing = "down" },
      professor = { x = 16, y = 56, facing = "down", sprite = "OBJ_EVENT_GFX_PROF_BIRCH" },
    },
    welcome = {
      hello = "BIRCH: Hi there! You're {PLAYER}!\nWelcome to HOENN!\\p"
        .. "The other professors wrote to me.\nYour POKéDEX works here, too.",
      first = "BIRCH: I never go out without\nmy BAG!\\p"
        .. "Take one of these POKéMON.\nIt will show you around HOENN.",
      gift = "BIRCH: My kid {RIVAL} is out here\nsomewhere, helping me with my work.\\p"
        .. "You two should have a battle!\\pHere, take these with you!",
      levels = "BIRCH: Your team is far ahead of\nthe TRAINERS here!\\p"
        .. "From now on, TRAINERS and wild\nPOKéMON keep up with your levels.\\p"
        .. "You can change that in OPTIONS, on\nthe CHALLENGE page.",
      badges = "BIRCH: The TRAINERS here heard\nabout all your BADGES!\\p"
        .. "The more you have, the stronger\nHOENN is.\\p"
        .. "You can change that in OPTIONS: it's\ncalled LEVELS.",
      bye = "BIRCH: PETALBURG CITY is just east\nof here. Its GYM LEADER is NORMAN.\\p"
        .. "My LAB is farther on, in LITTLEROOT\nTOWN. Come and see me any time!",
    },
    rest = "HEAL_LOCATION_PETALBURG_CITY",
    after = {
      set = {
        "FLAG_RIVAL_LEFT_FOR_ROUTE103", "FLAG_HIDE_ROUTE_101_BIRCH_STARTERS_BAG",
        "FLAG_HIDE_ROUTE_101_BIRCH_ZIGZAGOON_BATTLE", "FLAG_HIDE_ROUTE_103_RIVAL",
        "FLAG_HIDE_LITTLEROOT_TOWN_BRENDANS_HOUSE_RIVAL_SIBLING", "FLAG_HIDE_ROUTE_101_ZIGZAGOON",
        "FLAG_HIDE_LITTLEROOT_TOWN_PLAYERS_HOUSE_VIGOROTH_1", "FLAG_HIDE_LITTLEROOT_TOWN_PLAYERS_HOUSE_VIGOROTH_2",
        "FLAG_HIDE_LITTLEROOT_TOWN_MAYS_HOUSE_MOM", "FLAG_HIDE_LITTLEROOT_TOWN_BRENDANS_HOUSE_TRUCK",
        "FLAG_HIDE_LITTLEROOT_TOWN_MAYS_HOUSE_TRUCK", "FLAG_HIDE_LITTLEROOT_TOWN_BRENDANS_HOUSE_RIVAL_MOM",
        "FLAG_HIDE_LITTLEROOT_TOWN_BRENDANS_HOUSE_2F_POKE_BALL", "FLAG_HIDE_LITTLEROOT_TOWN_MAYS_HOUSE_2F_POKE_BALL",
        "FLAG_SET_WALL_CLOCK", "FLAG_RESCUED_BIRCH", "FLAG_MET_RIVAL_MOM", "FLAG_ADVENTURE_STARTED",
        "FLAG_DEFEATED_RIVAL_ROUTE103", "FLAG_SYS_TV_HOME", "FLAG_SYS_CLOCK_SET", "FLAG_RECEIVED_POKEDEX_FROM_BIRCH",
        "FLAG_RECEIVED_RUNNING_SHOES", "FLAG_SYS_B_DASH", "FLAG_HIDE_LITTLEROOT_TOWN_MOM_OUTSIDE",
      },
      clear = {
        "FLAG_HIDE_LITTLEROOT_TOWN_BIRCHS_LAB_BIRCH", "FLAG_HIDE_LITTLEROOT_TOWN_FAT_MAN",
        "FLAG_HIDE_LITTLEROOT_TOWN_BIRCHS_LAB_RIVAL", "FLAG_HIDE_ROUTE_101_BOY",
      },
      vars = {
        VAR_LITTLEROOT_TOWN_STATE = 4, VAR_OLDALE_TOWN_STATE = 1, VAR_ROUTE101_STATE = 3, VAR_BIRCH_LAB_STATE = 5,
        VAR_LITTLEROOT_HOUSES_STATE_BRENDAN = 2, VAR_LITTLEROOT_RIVAL_STATE = 4, VAR_LITTLEROOT_INTRO_STATE = 7,
        VAR_OLDALE_RIVAL_STATE = 2,
      },
      girl = { BRENDAN = "MAY", MAY = "BRENDAN" },
    },
    -- MOM goes back inside once she has given the RUNNING SHOES.
    mended = {
      { var = "VAR_LITTLEROOT_TOWN_STATE", from = 4, set = "FLAG_HIDE_LITTLEROOT_TOWN_MOM_OUTSIDE" },
    },
  },
  {
    region = "johto",
    name = "JOHTO",
    east = 2,
    own = { seeded = 0x2F30, noBoat = 0x2F31, noProfessor = 0x2F32, welcome = 0x2FF30 },
    badges = "ZEPHYR_BADGE",
    won = "CHAMPION",
    starter = "STARTER",
    begun = { var = "ELM", from = 2 },
    harbour = {
      map = "JO_OLIVINE_CITY",
      name = "OLIVINE CITY",
      known = "TREE_FELL", -- until then the odd tree of ROUTE 36 closes the way
      lands = { x = 24, y = 24, facing = "right" },
      captain = { x = 25, y = 24, facing = "left" },
      boat = { x = 27, y = 22 },
    },
    landing = {
      map = "JO_NEW_BARK_TOWN",
      name = "in NEW BARK TOWN",
      lands = { x = 32, y = 17, facing = "up" },
      captain = { x = 33, y = 17, facing = "left" },
      boat = { x = 36, y = 17 },
      professor = { x = 32, y = 16, facing = "down", sprite = "elm" },
    },
    welcome = {
      hello = "PROF. ELM: You're {PLAYER}! At last!\nWelcome to JOHTO!\\p"
        .. "The other professors wrote to me\nabout you. Your POKéDEX works here.",
      first = "PROF. ELM: I study what POKéMON and\npeople learn from each other.\\p"
        .. "So I can't let you go without a new\nfriend. Which one will it be?",
      gift = "PROF. ELM: What a pair you make!\\p"
        .. "But be careful. A boy with red hair\ntook a POKéMON from my laboratory.\\p"
        .. "He's called SILVER, and he fights\nwhoever he meets.\\pTake these with you!",
      levels = "PROF. ELM: Your team is far ahead of\nthe TRAINERS here!\\p"
        .. "From now on, TRAINERS and wild\nPOKéMON keep up with your levels.\\p"
        .. "You can change that in OPTIONS, on\nthe CHALLENGE page.",
      badges = "PROF. ELM: The TRAINERS here heard\nabout all your BADGES!\\p"
        .. "The more you have, the stronger\nJOHTO is.\\p"
        .. "You can change that in OPTIONS: it's\ncalled LEVELS.",
      bye = "PROF. ELM: The first GYM is in VIOLET\nCITY. ROUTE 29 starts to the west.\\p"
        .. "I'm going back to my laboratory. A\nfriend found an EGG, and I have it!\\p"
        .. "Come and see me any time!",
    },
    rest = "JO_CHERRYGROVE_CENTER",
    taken = { grass = "FIRE_TAKEN", fire = "WATER_TAKEN", water = "GRASS_TAKEN" },
    after = {
      set = { "SILVER_GONE", "SILVER_OFF_ROAD", "FRIEND_INSIDE", "OFFICER_GONE", "BALLS_GIVEN", "ROAD_QUIET",
        "OAK_LEFT" },
      clear = { "FRIEND_OUTSIDE", "ROAD_BUSY" },
      vars = { ELM = 5 },
    },
  },
}
