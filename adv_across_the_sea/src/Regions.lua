-- The regions that live inside Emerald, one row each.  Whatever tells one
-- region from another is a value here; the other modules never name one.
--
--   games       the imports it can be read from, the first found wins
--   mapPrefixes how its map ids start; no other region uses them
--   tag         put before its tileset pairs and doors, so that they never
--               share a name with Emerald's
--   flags, vars, trainers, heals, mapGroups, layouts, lists, specials,
--   classes, sprites
--               added to its numbers, so that two regions never write over
--               each other's.  Fixed: the first four go into the save.
--               Emerald's scripts carry a flag's number in a variable, so
--               flags stay under 0x4000; `sprites` moves the pictures of
--               trainers too.
--   lastSprite, badSprite
--               past the last number its game shows badSprite
--               (pokefirered/src/event_object_movement.c:2045)
--   sharedFlags, sharedVars
--               what there is one of in the whole adventure: these are
--               Emerald's own; a pair is what the region and Emerald call it
--   opening     the professor who tells it: their picture in its import, and
--               how far down it the feet are, and the picture of the rival
--               they talk of
--   rival       the kinds of trainer that are its own rival, whom the player
--               names, and his name until then
--   starters    the trio of its game, how `var` counts the types from 0, and
--               where one is given: the map, who gives it, what `scene` is at
--               while it may be taken, and the special that says which it was
--   characters  who the player can be (src/Characters.lua)
--   league      what its game forgets when the player loses, so that its
--               Elite Four are fought again from the first
--               (pokefirered/data/scripts/hall_of_fame.inc:24)
--   lesson      who shows how to catch: the map, what `var` is at while he
--               waits and once he has shown it, and what he gives then
--   roamers     the Pokemon that walk along its routes, one at a time
--   dex         how many of the first Pokemon of the national list are its own
--   items       its items that do nothing in Emerald and are given back what
--               they do
--   errands     what both regions ask to carry to someone: Emerald's flags
--               for having got it and for having given it
--   files       read from its import when Emerald has none by that name
--   safariMaps  how the maps of its Safari Zone start
--   fieldModules
--               pieces of the engine that Emerald keeps off and its maps need
--   ownTexts    texts both games have, and the region says its own way
--   hostSpecials
--               what a script calls that Emerald must do its own way
--   bareSpecials
--               the ones that write its flags without saying which script
--               they run for
--   writtenText where its game keeps what a script says that is written then
--               and there (gStringVar4)
--   songs       Emerald's songs that its own import calls otherwise than
--               MUS_RG_<name>; legendSongs, by the Pokemon met
--   encounterSongs
--               by the number a trainer carries; [0] is the usual one
return {
  {
    id = "kanto",
    name = "Kanto",
    games = { "firered", "leafgreen" },
    gamesText = "FireRed or LeafGreen",
    mapPrefixes = { "FR_", "SEVII_" },
    tag = "kanto.",
    flags = 0x2000,
    vars = 0x20000,
    trainers = 8000,
    heals = 1000,
    mapGroups = 300,
    layouts = 10000,
    lists = 1000,
    specials = 20000,
    classes = 1000,
    sprites = 10000,
    lastSprite = 151,
    badSprite = 16,
    sharedFlags = {
      "FLAG_SYS_POKEMON_GET", "FLAG_SYS_POKEDEX_GET", "FLAG_SYS_B_DASH", "FLAG_SYS_RIBBON_GET",
      { "FLAG_GOT_COIN_CASE", "FLAG_RECEIVED_COIN_CASE" },
      -- What the engine asks for by Emerald's number, and Kanto's scripts set.
      "FLAG_SYS_USE_STRENGTH", { "FLAG_SYS_FLASH_ACTIVE", "FLAG_SYS_USE_FLASH" },
      { "FLAG_SYS_WHITE_FLUTE_ACTIVE", "FLAG_SYS_ENC_UP_ITEM" },
      { "FLAG_SYS_BLACK_FLUTE_ACTIVE", "FLAG_SYS_ENC_DOWN_ITEM" },
    },
    sharedVars = { "VAR_NATIONAL_DEX" },
    opening = { picture = "data/generated/gba/intro/oak.png", feet = 93, rival = "TRAINER_PIC_RIVAL_EARLY" },
    rival = {
      name = "BLUE",
      classes = { "TRAINER_CLASS_RIVAL_EARLY", "TRAINER_CLASS_RIVAL_LATE", "TRAINER_CLASS_CHAMPION" },
    },
    starters = {
      trio = "kanto", var = "VAR_STARTER_MON", order = { "grass", "water", "fire" },
      map = "FR_OAKS_LAB", giver = 4, species = "GetStarterSpecies",
      scene = { var = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", value = 2 },
    },
    characters = {
      {
        id = "red", name = "RED", gender = 0, front = "TRAINER_PIC_RED", back = 2, stands = "OBJ_EVENT_GFX_RED",
        walks = "OBJ_EVENT_GFX_RED_", mapIcon = "data/generated/gba/region_map/player_red.png",
      },
      {
        id = "leaf", name = "LEAF", gender = 1, front = "TRAINER_PIC_LEAF", back = 3, stands = "OBJ_EVENT_GFX_LEAF",
        walks = "OBJ_EVENT_GFX_GREEN_", mapIcon = "data/generated/gba/region_map/player_leaf.png",
      },
    },
    league = {
      flags = {
        "FLAG_DEFEATED_LORELEI", "FLAG_DEFEATED_BRUNO", "FLAG_DEFEATED_AGATHA", "FLAG_DEFEATED_LANCE",
        "FLAG_DEFEATED_CHAMP",
      },
      trainers = { 438, 439, 440, 739, 740, 741 },
      var = "VAR_MAP_SCENE_POKEMON_LEAGUE",
    },
    files = { "trainer_tower", "seagallop/", "museum/", "fame_checker/", "teachy_tv/", "field_effects/", "credits/" },
    safariMaps = "FR_SAFARI_ZONE_",
    fieldModules = { "vsSeeker", "renewableHiddenItems", "deoxys", "ssAnne" },
    ownTexts = {
      "SafariZone_Text_TimesUp", "SafariZone_Text_OutOfBalls", "SafariZone_Text_WouldYouLikeToExit",
      "gText_SafariZoneMenu",
    },
    map = {
      pages = {
        { name = "KANTO" },
        { name = "SEVII 1-3", flag = "FLAG_SYS_SEVII_MAP_123" },
        { name = "SEVII 4-5", flag = "FLAG_SYS_SEVII_MAP_4567" },
        { name = "SEVII 6-7", flag = "FLAG_SYS_SEVII_MAP_4567" },
      },
      secrets = {
        { page = 3, sec = 174, cover = "navel_rock_patch.png", x = 104, y = 88 },
        { page = 4, sec = 187, cover = "birth_island_patch.png", x = 168, y = 128 },
      },
    },
    lesson = {
      map = "FR_VIRIDIAN_CITY", var = "VAR_MAP_SCENE_VIRIDIAN_CITY_OLD_MAN", waits = 1, done = 2,
      gift = "ITEM_TEACHY_TV",
    },
    roamers = { "SPECIES_RAIKOU", "SPECIES_ENTEI", "SPECIES_SUICUNE" },
    dex = 151,
    items = {
      "ITEM_POKE_FLUTE", "ITEM_BICYCLE", "ITEM_TOWN_MAP", "ITEM_VS_SEEKER", "ITEM_FAME_CHECKER", "ITEM_TEACHY_TV",
    },
    errands = { { item = "ITEM_METEORITE", got = "FLAG_RECEIVED_METEORITE", done = "FLAG_RECEIVED_TM_RETURN" } },
    cyclingRoad = { flag = "FLAG_SYS_ON_CYCLING_ROAD", var = "VAR_MAP_SCENE_ROUTE16" },
    hostSpecials = { "SetUnlockedPokedexFlags" },
    bareSpecials = { "EnterHallOfFame", "DoDeoxysTriangleInteraction", "SetDeoxysTrianglePalette" },
    writtenText = 0x02021D18,
    songs = {
      SE_RS_DOOR = "SE_DOOR",
      SE_RS_SHOP = "SE_SHOP",
      MUS_VS_ELITE_FOUR = "MUS_RG_VS_GYM_LEADER",
      MUS_VICTORY_LEAGUE = "MUS_RG_VICTORY_GYM_LEADER",
    },
    legendSongs = {
      [144] = "MUS_RG_VS_LEGEND",
      [145] = "MUS_RG_VS_LEGEND",
      [146] = "MUS_RG_VS_LEGEND",
      [150] = "MUS_RG_VS_MEWTWO",
      [243] = "MUS_RG_VS_DEOXYS",
      [244] = "MUS_RG_VS_DEOXYS",
      [245] = "MUS_RG_VS_DEOXYS",
      [249] = "MUS_RG_VS_LEGEND",
      [250] = "MUS_RG_VS_LEGEND",
      [410] = "MUS_RG_VS_DEOXYS",
    },
    encounterSongs = {
      [0] = "MUS_RG_ENCOUNTER_BOY",
      [1] = "MUS_RG_ENCOUNTER_GIRL",
      [2] = "MUS_RG_ENCOUNTER_GIRL",
      [3] = "MUS_RG_ENCOUNTER_ROCKET",
      [6] = "MUS_RG_ENCOUNTER_ROCKET",
      [7] = "MUS_RG_ENCOUNTER_ROCKET",
      [9] = "MUS_RG_ENCOUNTER_GIRL",
    },
  },
}
