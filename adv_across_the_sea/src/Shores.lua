-- Where the boat sails between: one row a region, Emerald's own the last.
--
--   region      its row in Regions.lua; none for Emerald's own
--   sails       which way the boat goes to get there, on the crossing's
--               picture
--   own         the numbers this mod keeps for it among the save's flags
--               and variables: no game uses them
--   badges      its first badge's flag; the other seven follow it
--   begun       the variable that says its opening is over, and from when
--   harbour     the pier the boat sails from after three of its badges
--   landing     where it lands before them, near the start of its story: the
--               boat stays there, so that the player can always go back
--   welcome     what its professor says on the landing: `first` offers the
--               first POKéMON of the region; `ask` ends with a question
--               that the player answers with the rival's name;
--               `levels` is said when SecondRegion.lua turned something on,
--               `badges` when the badges made the region stronger
--   rest        the heal place until the player rests somewhere
--   after       what its opening leaves behind, by the names of its game.
--               Read from a game played with tests/drivers/opening.lua: what
--               was different between NEW GAME and the POKéDEX with the
--               first rival beaten.  `girl` is what changes for her.
--
-- A place has the player's cell (`lands`), the captain's and the boat's.
return {
  {
    region = "kanto",
    name = "KANTO",
    sails = "east",
    own = { seeded = 0x2F00, noBoat = 0x2F01, noProfessor = 0x2F02, welcome = 0x2FF00 },
    badges = "FLAG_BADGE01_GET",
    begun = { var = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", from = 6 },
    harbour = {
      map = "FR_VERMILION_CITY",
      lands = { x = 26, y = 29, facing = "down" },
      captain = { x = 26, y = 30, facing = "up" },
      boat = { x = 28, y = 31 },
    },
    landing = {
      map = "FR_PALLET_TOWN",
      lands = { x = 9, y = 16, facing = "up" },
      captain = { x = 8, y = 16, facing = "right" },
      boat = { x = 9, y = 18 },
      professor = { x = 9, y = 15, facing = "down", sprite = "OBJ_EVENT_GFX_PROF_OAK" },
    },
    welcome = {
      hello = "OAK: Welcome to KANTO, {PLAYER}!\nPROF. BIRCH told me about you.\\p"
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
      badges = "OAK: The TRAINERS here heard\nabout your BADGES from HOENN!\\p"
        .. "The more you have, the stronger\nKANTO is.\\p"
        .. "You can change that in OPTIONS, on\nthe REGIONS page.",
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
    sails = "west",
    own = { seeded = 0x2F10, noBoat = 0x2F11, noProfessor = 0x2F12, welcome = 0x2FF10 },
    badges = "FLAG_BADGE01_GET",
    begun = { var = "VAR_BIRCH_LAB_STATE", from = 5 },
    harbour = {
      map = "EM_SLATEPORT_CITY",
      lands = { x = 30, y = 46, facing = "right" },
      captain = { x = 31, y = 46, facing = "left" },
      boat = { x = 33, y = 48 },
    },
    landing = {
      map = "EM_ROUTE104",
      lands = { x = 16, y = 57, facing = "up" },
      captain = { x = 15, y = 57, facing = "right" },
      boat = { x = 12, y = 57 },
      professor = { x = 16, y = 56, facing = "down", sprite = "OBJ_EVENT_GFX_PROF_BIRCH" },
    },
    welcome = {
      hello = "BIRCH: Hi there! You're {PLAYER}!\nWelcome to HOENN!\\p"
        .. "PROF. OAK told me about you.\nYour POKéDEX works here, too.",
      first = "BIRCH: I never go out without\nmy BAG!\\p"
        .. "Take one of these POKéMON.\nIt will show you around HOENN.",
      gift = "BIRCH: My kid {RIVAL} is out here\nsomewhere, helping me with my work.\\p"
        .. "You two should have a battle!\\pHere, take these with you!",
      levels = "BIRCH: Your team is far ahead of\nthe TRAINERS here!\\p"
        .. "From now on, TRAINERS and wild\nPOKéMON keep up with your levels.\\p"
        .. "You can change that in OPTIONS, on\nthe CHALLENGE page.",
      badges = "BIRCH: The TRAINERS here heard\nabout your BADGES from KANTO!\\p"
        .. "The more you have, the stronger\nHOENN is.\\p"
        .. "You can change that in OPTIONS, on\nthe REGIONS page.",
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
        "FLAG_RECEIVED_RUNNING_SHOES", "FLAG_SYS_B_DASH",
      },
      clear = {
        "FLAG_HIDE_LITTLEROOT_TOWN_BIRCHS_LAB_BIRCH", "FLAG_HIDE_LITTLEROOT_TOWN_MOM_OUTSIDE",
        "FLAG_HIDE_LITTLEROOT_TOWN_FAT_MAN", "FLAG_HIDE_LITTLEROOT_TOWN_BIRCHS_LAB_RIVAL", "FLAG_HIDE_ROUTE_101_BOY",
      },
      vars = {
        VAR_LITTLEROOT_TOWN_STATE = 4, VAR_OLDALE_TOWN_STATE = 1, VAR_ROUTE101_STATE = 3, VAR_BIRCH_LAB_STATE = 5,
        VAR_LITTLEROOT_HOUSES_STATE_BRENDAN = 2, VAR_LITTLEROOT_RIVAL_STATE = 4, VAR_LITTLEROOT_INTRO_STATE = 7,
        VAR_OLDALE_RIVAL_STATE = 2,
      },
      girl = { BRENDAN = "MAY", MAY = "BRENDAN" },
    },
  },
}
