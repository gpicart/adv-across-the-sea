-- The POKéMON of Johto's grass and water, as in its own games: { species,
-- level }, seven for each part of the day and three for the water.  The first
-- of a list are the ones seen most (src/OwnWilds.lua).
-- Those of the day and of the night are the morning's when they are not said.
local function grass(morning, day, night)
  return { morning = morning, day = day or morning, night = night or morning }
end
local function water(wild, ...)
  wild.water = { ... }
  return wild
end

-- Where they come out on any cell, but few times.
local function tower()
  local wild = grass(
    { { "RATTATA", 3 }, { "RATTATA", 4 }, { "RATTATA", 5 }, { "RATTATA", 3 }, { "RATTATA", 6 }, { "RATTATA", 5 },
      { "RATTATA", 5 } }, nil,
    { { "GASTLY", 3 }, { "GASTLY", 4 }, { "GASTLY", 5 }, { "RATTATA", 3 }, { "GASTLY", 6 }, { "RATTATA", 5 },
      { "RATTATA", 5 } })
  wild.inside, wild.rate = true, 5
  return wild
end

-- The TIN TOWER's.
local function tinTower()
  local dark = { { "RATTATA", 22 }, { "RATTATA", 23 }, { "RATTATA", 24 }, { "RATTATA", 24 } }
  local function of(first)
    return { { first, 20 }, { first, 21 }, { first, 22 }, unpack(dark) }
  end
  local wild = grass(of("RATTATA"), nil, of("GASTLY"))
  wild.inside, wild.rate = true, 5
  return wild
end

-- In a cave, and in a dark wood, they are on any cell, too.
local function cave(...)
  local wild = grass(...)
  wild.inside, wild.rate = true, 7
  return wild
end

-- The ICE PATH's, a bit higher on each floor: SWINUB by day, DELIBIRD by night,
-- and the last two, which may be another at night.
local function iceCave(more, sixth, last, dark)
  local function of(first, a, b)
    return { { first, 21 + more }, { "ZUBAT", 22 + more }, { "GOLBAT", 22 + more }, { first, 23 + more },
      { "GOLBAT", 24 + more }, { a, 22 }, { b, 22 + more } }
  end
  local night = dark and { sixth == "GOLBAT" and sixth or dark, dark } or { sixth, last }
  return cave(of("SWINUB", sixth, last), nil, of("DELIBIRD", night[1], night[2]))
end

-- The WHIRL ISLANDS', a bit higher on each floor: SEEL by day, GOLBAT by night.
local function whirlCave(more)
  local function of(...)
    local out = { { "KRABBY", 22 + more }, { "ZUBAT", 23 + more } }
    for i, name in ipairs({ ... }) do out[i + 2] = { name, (i == 1 and 22 or i == 3 and 25 or 24) + more } end
    return out
  end
  return cave(of("SEEL", "KRABBY", "GOLBAT", "SEEL", "SEEL"), nil, of("KRABBY", "KRABBY", "GOLBAT", "GOLBAT", "GOLBAT"))
end

local SEA = { { "TENTACOOL", 15, 24 }, { "TENTACOOL", 10, 19 }, { "TENTACRUEL", 20, 24 } }
local CONTEST = { { "CATERPIE", 7, 18 }, { "WEEDLE", 7, 18 }, { "METAPOD", 9, 18 }, { "KAKUNA", 9, 18 },
  { "BUTTERFREE", 12, 15 }, { "BEEDRILL", 12, 15 }, { "VENONAT", 10, 16 }, { "PARAS", 10, 17 },
  { "SCYTHER", 13, 14 }, { "PINSIR", 13, 14 }, { "SCYTHER", 13, 14 }, { "PINSIR", 13, 14 } }
local POND = { { "POLIWAG", 15, 24 }, { "POLIWAG", 10, 19 }, { "POLIWHIRL", 20, 24 } }
local UNOWN = { "UNOWN", 5 } -- which letter, says src/RuinSecrets.lua
local CAVE_POND = { { "WOOPER", 15, 24 }, { "QUAGSIRE", 20, 24 }, { "QUAGSIRE", 15, 19 } }

return {
  JO_NEW_BARK_TOWN = water({}, unpack(SEA)),
  JO_CHERRYGROVE_CITY = water({}, unpack(SEA)),
  JO_ROUTE_29 = grass(
    { { "PIDGEY", 2 }, { "SENTRET", 2 }, { "PIDGEY", 3 }, { "SENTRET", 3 }, { "RATTATA", 2 }, { "HOPPIP", 3 },
      { "HOPPIP", 3 } }, nil,
    { { "HOOTHOOT", 2 }, { "RATTATA", 2 }, { "HOOTHOOT", 3 }, { "RATTATA", 3 }, { "RATTATA", 2 }, { "HOOTHOOT", 3 },
      { "HOOTHOOT", 3 } }),
  JO_ROUTE_30 = water(grass(
    { { "LEDYBA", 3 }, { "CATERPIE", 3 }, { "CATERPIE", 4 }, { "PIDGEY", 4 }, { "WEEDLE", 3 }, { "HOPPIP", 4 },
      { "HOPPIP", 4 } },
    { { "PIDGEY", 3 }, { "CATERPIE", 3 }, { "CATERPIE", 4 }, { "PIDGEY", 4 }, { "WEEDLE", 3 }, { "HOPPIP", 4 },
      { "HOPPIP", 4 } },
    { { "SPINARAK", 3 }, { "HOOTHOOT", 3 }, { "POLIWAG", 4 }, { "HOOTHOOT", 4 }, { "ZUBAT", 3 }, { "HOOTHOOT", 4 },
      { "HOOTHOOT", 4 } }), unpack(POND)),
  JO_ROUTE_31 = water(grass(
    { { "LEDYBA", 4 }, { "CATERPIE", 4 }, { "BELLSPROUT", 5 }, { "PIDGEY", 5 }, { "WEEDLE", 4 }, { "HOPPIP", 5 },
      { "HOPPIP", 5 } },
    { { "PIDGEY", 4 }, { "CATERPIE", 4 }, { "BELLSPROUT", 5 }, { "PIDGEY", 5 }, { "WEEDLE", 4 }, { "HOPPIP", 5 },
      { "HOPPIP", 5 } },
    { { "SPINARAK", 4 }, { "POLIWAG", 4 }, { "BELLSPROUT", 5 }, { "HOOTHOOT", 5 }, { "ZUBAT", 4 }, { "GASTLY", 5 },
      { "GASTLY", 5 } }), unpack(POND)),
  JO_VIOLET_CITY = water({}, unpack(POND)),
  JO_SPROUT_TOWER_2F = tower(),
  JO_SPROUT_TOWER_3F = tower(),
  JO_ROUTE_32 = water(grass(
    { { "EKANS", 4 }, { "RATTATA", 5 }, { "BELLSPROUT", 7 }, { "HOPPIP", 6 }, { "PIDGEY", 7 },
      { "HOPPIP", 7 }, { "HOPPIP", 7 } }, nil,
    { { "WOOPER", 4 }, { "RATTATA", 5 }, { "BELLSPROUT", 7 }, { "ZUBAT", 6 }, { "HOOTHOOT", 7 },
      { "GASTLY", 7 }, { "GASTLY", 7 } }), { "TENTACOOL", 15, 24 }, { "QUAGSIRE", 20, 24 },
    { "TENTACRUEL", 20, 24 }),
  JO_UNION_CAVE_1F = water(cave(
    { { "GEODUDE", 6 }, { "SANDSHREW", 6 }, { "ZUBAT", 5 }, { "RATTATA", 4 }, { "ZUBAT", 7 },
      { "ONIX", 6 }, { "ONIX", 6 } }, nil,
    { { "GEODUDE", 6 }, { "RATTATA", 6 }, { "WOOPER", 5 }, { "RATTATA", 4 }, { "ZUBAT", 7 },
      { "ONIX", 6 }, { "ONIX", 6 } }), unpack(CAVE_POND)),
  JO_UNION_CAVE_B1F = water(cave(
    { { "GEODUDE", 8 }, { "ZUBAT", 6 }, { "ZUBAT", 8 }, { "ONIX", 8 }, { "RATTATA", 6 },
      { "RATTATA", 8 }, { "RATTATA", 8 } }, nil,
    { { "GEODUDE", 8 }, { "ZUBAT", 6 }, { "WOOPER", 8 }, { "ONIX", 8 }, { "RATTATA", 6 },
      { "RATTATA", 8 }, { "RATTATA", 8 } }), unpack(CAVE_POND)),
  JO_UNION_CAVE_B2F = water(cave(
    { { "ZUBAT", 22 }, { "GOLBAT", 22 }, { "ZUBAT", 22 }, { "RATICATE", 21 }, { "GEODUDE", 20 },
      { "ONIX", 23 }, { "ONIX", 23 } }, nil,
    { { "ZUBAT", 22 }, { "GOLBAT", 22 }, { "QUAGSIRE", 22 }, { "RATICATE", 21 }, { "GEODUDE", 20 },
      { "ONIX", 23 }, { "ONIX", 23 } }),
    { "TENTACOOL", 15, 19 }, { "QUAGSIRE", 20, 24 }, { "TENTACRUEL", 20, 24 }),
  JO_RUINS_OF_ALPH = water(grass(
    { { "NATU", 20 }, { "NATU", 22 }, { "NATU", 18 }, { "NATU", 24 }, { "SMEARGLE", 20 },
      { "SMEARGLE", 22 }, { "SMEARGLE", 22 } }, nil,
    { { "NATU", 20 }, { "NATU", 22 }, { "NATU", 18 }, { "NATU", 24 }, { "WOOPER", 22 },
      { "QUAGSIRE", 22 }, { "QUAGSIRE", 22 } }), unpack(CAVE_POND)),
  JO_RUINS_INNER_CHAMBER = cave({ UNOWN, UNOWN, UNOWN, UNOWN, UNOWN, UNOWN, UNOWN }),
  JO_ROUTE_33 = grass(
    { { "RATTATA", 6 }, { "SPEAROW", 6 }, { "GEODUDE", 6 }, { "HOPPIP", 6 }, { "EKANS", 7 },
      { "HOPPIP", 7 }, { "HOPPIP", 7 } }, nil,
    { { "RATTATA", 6 }, { "ZUBAT", 6 }, { "GEODUDE", 6 }, { "ZUBAT", 6 }, { "RATTATA", 7 },
      { "RATTATA", 7 }, { "RATTATA", 7 } }),
  JO_ILEX_FOREST = water(cave( -- it has no tall grass: they are all over the wood
    { { "CATERPIE", 5 }, { "WEEDLE", 5 }, { "METAPOD", 7 }, { "KAKUNA", 7 }, { "PIDGEY", 7 },
      { "PARAS", 6 }, { "PARAS", 6 } }, nil,
    { { "ODDISH", 5 }, { "VENONAT", 5 }, { "ODDISH", 7 }, { "PSYDUCK", 7 }, { "HOOTHOOT", 7 },
      { "PARAS", 6 }, { "PARAS", 6 } }), { "PSYDUCK", 15, 19 }, { "PSYDUCK", 10, 14 }, { "GOLDUCK", 15, 19 }),
  JO_ROUTE_34 = water(grass(
    { { "SNUBBULL", 10 }, { "RATTATA", 11 }, { "PIDGEY", 12 }, { "ABRA", 10 }, { "JIGGLYPUFF", 12 },
      { "DITTO", 10 }, { "DITTO", 10 } }, nil,
    { { "DROWZEE", 12 }, { "RATTATA", 11 }, { "HOOTHOOT", 12 }, { "ABRA", 10 }, { "JIGGLYPUFF", 12 },
      { "DITTO", 10 }, { "DITTO", 10 } }), { "TENTACOOL", 20, 24 }, { "TENTACOOL", 15, 19 }, { "TENTACRUEL", 20, 24 }),
  JO_GOLDENROD_CITY = water({}, { "TENTACOOL", 20, 24 }, { "TENTACOOL", 15, 19 }, { "TENTACRUEL", 20, 24 }),
  JO_SLOWPOKE_WELL_B1F = water(cave({ { "ZUBAT", 5 }, { "ZUBAT", 6 }, { "ZUBAT", 7 }, { "SLOWPOKE", 6 }, { "ZUBAT", 8 },
      { "SLOWPOKE", 8 }, { "SLOWPOKE", 8 } }), { "SLOWPOKE", 15, 24 }, { "SLOWPOKE", 20, 24 }, { "SLOWPOKE", 10, 19 }),
  JO_SLOWPOKE_WELL_B2F = water(cave({ { "ZUBAT", 21 }, { "ZUBAT", 23 }, { "ZUBAT", 19 }, { "SLOWPOKE", 21 },
      { "GOLBAT", 23 }, { "SLOWPOKE", 23 }, { "SLOWPOKE", 23 } }),
    { "SLOWPOKE", 15, 19 }, { "SLOWPOKE", 20, 24 }, { "SLOWBRO", 20, 24 }),
  JO_ROUTE_35 = water(grass(
    { { "SNUBBULL", 12 }, { "PIDGEY", 14 }, { "GROWLITHE", 13 }, { "ABRA", 10 }, { "JIGGLYPUFF", 12 },
      { "DITTO", 10 }, { "YANMA", 12 } }, nil,
    { { "DROWZEE", 12 }, { "HOOTHOOT", 14 }, { "PSYDUCK", 13 }, { "ABRA", 10 }, { "JIGGLYPUFF", 12 },
      { "DITTO", 10 }, { "YANMA", 12 } }), { "PSYDUCK", 15, 24 }, { "PSYDUCK", 10, 19 }, { "GOLDUCK", 20, 24 }),
  JO_NATIONAL_PARK = grass(
    { { "NIDORAN_M", 12 }, { "NIDORAN_F", 12 }, { "LEDYBA", 14 }, { "PIDGEY", 13 }, { "CATERPIE", 10 },
      { "WEEDLE", 10 }, { "WEEDLE", 10 } },
    { { "NIDORAN_F", 12 }, { "NIDORAN_M", 12 }, { "SUNKERN", 14 }, { "PIDGEY", 13 }, { "CATERPIE", 10 },
      { "WEEDLE", 10 }, { "WEEDLE", 10 } },
    { { "PSYDUCK", 12 }, { "HOOTHOOT", 13 }, { "SPINARAK", 14 }, { "HOOTHOOT", 15 }, { "VENONAT", 10 },
      { "VENONAT", 12 }, { "VENONAT", 12 } }),
  -- Twelve rows: how many times in a hundred is in src/OwnWilds.lua.
  JO_NATIONAL_PARK_CONTEST = grass(CONTEST, nil, CONTEST),
  JO_ROUTE_36 = grass(
    { { "LEDYBA", 4 }, { "PIDGEY", 4 }, { "BELLSPROUT", 5 }, { "GROWLITHE", 5 }, { "PIDGEY", 5 }, { "PIDGEY", 6 },
      { "PIDGEY", 6 } },
    { { "PIDGEY", 4 }, { "PIDGEY", 4 }, { "BELLSPROUT", 5 }, { "GROWLITHE", 5 }, { "PIDGEY", 5 }, { "PIDGEY", 6 },
      { "PIDGEY", 6 } },
    { { "SPINARAK", 4 }, { "HOOTHOOT", 4 }, { "BELLSPROUT", 5 }, { "HOOTHOOT", 5 }, { "HOOTHOOT", 5 },
      { "GASTLY", 5 }, { "GASTLY", 5 } }),
  JO_ROUTE_37 = grass(
    { { "LEDYBA", 13 }, { "GROWLITHE", 14 }, { "PIDGEY", 15 }, { "GROWLITHE", 16 }, { "PIDGEOTTO", 15 },
      { "LEDIAN", 15 }, { "LEDIAN", 15 } },
    { { "PIDGEY", 13 }, { "GROWLITHE", 14 }, { "PIDGEY", 15 }, { "GROWLITHE", 16 }, { "PIDGEOTTO", 15 },
      { "PIDGEY", 15 }, { "PIDGEY", 15 } },
    { { "SPINARAK", 13 }, { "STANTLER", 14 }, { "HOOTHOOT", 15 }, { "STANTLER", 16 }, { "NOCTOWL", 15 },
      { "ARIADOS", 15 }, { "ARIADOS", 15 } }),
  JO_ECRUTEAK_CITY = water({}, unpack(POND)),
  JO_TIN_TOWER_2F = tinTower(), JO_TIN_TOWER_3F = tinTower(), JO_TIN_TOWER_4F = tinTower(),
  JO_TIN_TOWER_5F = tinTower(), JO_TIN_TOWER_6F = tinTower(), JO_TIN_TOWER_7F = tinTower(),
  JO_TIN_TOWER_8F = tinTower(), JO_TIN_TOWER_9F = tinTower(),
  JO_BURNED_TOWER_1F = cave(
    { { "RATTATA", 13 }, { "KOFFING", 14 }, { "RATTATA", 15 }, { "ZUBAT", 14 }, { "RATTATA", 15 },
      { "RATICATE", 15 }, { "RATICATE", 15 } }),
  JO_BURNED_TOWER_B1F = cave(
    { { "RATTATA", 14 }, { "KOFFING", 14 }, { "KOFFING", 16 }, { "ZUBAT", 15 }, { "KOFFING", 12 },
      { "KOFFING", 16 }, { "WEEZING", 16 } }),
  JO_ROUTE_38 = grass(
    { { "RATTATA", 16 }, { "RATICATE", 16 }, { "MAGNEMITE", 16 }, { "PIDGEOTTO", 16 }, { "TAUROS", 13 },
      { "MILTANK", 13 }, { "MILTANK", 13 } }, nil,
    { { "MEOWTH", 16 }, { "RATICATE", 16 }, { "MAGNEMITE", 16 }, { "NOCTOWL", 16 }, { "MEOWTH", 16 },
      { "MEOWTH", 16 }, { "MEOWTH", 16 } }),
  JO_ROUTE_39 = grass(
    { { "RATTATA", 16 }, { "RATICATE", 16 }, { "MAGNEMITE", 16 }, { "PIDGEOTTO", 16 }, { "MILTANK", 15 },
      { "TAUROS", 15 }, { "TAUROS", 15 } }, nil,
    { { "MEOWTH", 16 }, { "RATICATE", 16 }, { "MAGNEMITE", 16 }, { "NOCTOWL", 16 }, { "MEOWTH", 18 },
      { "MEOWTH", 18 }, { "MEOWTH", 18 } }),
  JO_OLIVINE_CITY = water({}, unpack(SEA)),
  JO_ROUTE_40 = water({}, unpack(SEA)),
  JO_WHIRL_ISLAND_NW = whirlCave(0), JO_WHIRL_ISLAND_NE = whirlCave(0), JO_WHIRL_ISLAND_SE = whirlCave(0),
  JO_WHIRL_ISLAND_SW = water(whirlCave(0), { "TENTACOOL", 20, 24 }, { "HORSEA", 15, 19 }, { "TENTACRUEL", 20, 24 }),
  JO_WHIRL_ISLAND_CAVE = whirlCave(0), JO_WHIRL_ISLAND_B1F = whirlCave(1),
  JO_WHIRL_ISLAND_B2F = water(whirlCave(2), { "HORSEA", 15, 19 }, { "HORSEA", 20, 24 }, { "TENTACRUEL", 20, 24 }),
  JO_WHIRL_ISLAND_CHAMBER = water(whirlCave(3), { "HORSEA", 20, 24 }, { "TENTACRUEL", 20, 24 }, { "SEADRA", 20, 24 }),
  JO_ROUTE_41 = water({}, { "TENTACOOL", 20, 24 }, { "TENTACRUEL", 20, 24 }, { "MANTINE", 20, 24 }),
  JO_CIANWOOD_CITY = water({}, unpack(SEA)),
  JO_ROUTE_42 = water(grass(
    { { "EKANS", 13 }, { "SPEAROW", 14 }, { "RATTATA", 15 }, { "RATICATE", 16 }, { "ARBOK", 15 }, { "FEAROW", 16 },
      { "FEAROW", 16 } }, nil,
    { { "RATTATA", 13 }, { "ZUBAT", 14 }, { "RATICATE", 15 }, { "GOLBAT", 16 }, { "MARILL", 15 }, { "GOLBAT", 16 },
      { "GOLBAT", 16 } }), { "GOLDEEN", 20, 24 }, { "GOLDEEN", 15, 19 }, { "SEAKING", 20, 24 }),
  JO_ROUTE_43 = water(grass(
    { { "SENTRET", 15 }, { "PIDGEOTTO", 16 }, { "FARFETCHD", 16 }, { "FURRET", 15 }, { "RATICATE", 17 },
      { "FURRET", 17 }, { "FURRET", 17 } }, nil,
    { { "VENONAT", 15 }, { "NOCTOWL", 16 }, { "RATICATE", 16 }, { "VENONAT", 17 }, { "RATICATE", 17 },
      { "VENOMOTH", 17 }, { "VENOMOTH", 17 } }), { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10,
      14 }),
  JO_LAKE_OF_RAGE = water(grass(
    { { "SENTRET", 15 }, { "PIDGEOTTO", 16 }, { "FURRET", 15 }, { "FARFETCHD", 16 }, { "RATICATE", 17 },
      { "FURRET", 17 }, { "FURRET", 17 } }, nil,
    { { "VENONAT", 15 }, { "NOCTOWL", 16 }, { "RATICATE", 16 }, { "VENONAT", 17 }, { "NOCTOWL", 17 },
      { "VENOMOTH", 17 }, { "VENOMOTH", 17 } }), { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "GYARADOS", 15,
      19 }),
  JO_ROUTE_44 = water(grass(
    { { "TANGELA", 23 }, { "LICKITUNG", 22 }, { "BELLSPROUT", 22 }, { "WEEPINBELL", 24 }, { "LICKITUNG", 24 },
      { "LICKITUNG", 26 }, { "LICKITUNG", 26 } }, nil,
    { { "TANGELA", 23 }, { "POLIWAG", 22 }, { "BELLSPROUT", 22 }, { "WEEPINBELL", 24 }, { "POLIWHIRL", 24 },
      { "POLIWHIRL", 26 }, { "POLIWHIRL", 26 } }), { "POLIWAG", 25, 29 }, { "POLIWAG", 20, 24 }, { "POLIWHIRL", 25,
      29 }),
  JO_BLACKTHORN_CITY = water({}, { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "MAGIKARP", 5, 9 }),
  JO_DRAGONS_DEN_B1F = water({}, { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "DRATINI", 10, 14 }),
  JO_ICE_PATH_1F = iceCave(0, "GOLBAT", "GOLBAT"),
  JO_ICE_PATH_B1F = iceCave(1, "GOLBAT", "JYNX", "SNEASEL"),
  JO_ICE_PATH_B2F_WEST = iceCave(2, "JYNX", "JYNX", "SNEASEL"),
  JO_ICE_PATH_B2F_EAST = iceCave(2, "JYNX", "JYNX", "SNEASEL"),
  JO_ICE_PATH_B3F = iceCave(3, "JYNX", "JYNX", "SNEASEL"),
  JO_ROUTE_45 = water(grass(
    { { "GEODUDE", 23 }, { "GRAVELER", 23 }, { "GLIGAR", 24 }, { "DONPHAN", 25 }, { "PHANPY", 20 },
      { "SKARMORY", 27 }, { "SKARMORY", 27 } },
    { { "GEODUDE", 23 }, { "GRAVELER", 23 }, { "GLIGAR", 24 }, { "DONPHAN", 25 }, { "DONPHAN", 30 },
      { "SKARMORY", 27 }, { "SKARMORY", 27 } },
    { { "GEODUDE", 23 }, { "GRAVELER", 23 }, { "GLIGAR", 24 }, { "GRAVELER", 25 }, { "GRAVELER", 27 },
      { "GRAVELER", 27 }, { "GRAVELER", 27 } }),
    { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 }, { "MAGIKARP", 5, 9 }),
  JO_ROUTE_46 = grass(
    { { "GEODUDE", 2 }, { "SPEAROW", 2 }, { "GEODUDE", 3 }, { "RATTATA", 3 }, { "PHANPY", 2 },
      { "RATTATA", 2 }, { "RATTATA", 2 } },
    { { "GEODUDE", 2 }, { "SPEAROW", 2 }, { "GEODUDE", 3 }, { "RATTATA", 3 }, { "RATTATA", 2 },
      { "RATTATA", 2 }, { "RATTATA", 2 } },
    { { "GEODUDE", 2 }, { "RATTATA", 2 }, { "GEODUDE", 3 }, { "RATTATA", 3 }, { "RATTATA", 2 },
      { "RATTATA", 2 }, { "RATTATA", 2 } }),
  JO_DARK_CAVE_WEST = water(cave(
    { { "GEODUDE", 3 }, { "ZUBAT", 2 }, { "GEODUDE", 2 }, { "GEODUDE", 4 }, { "TEDDIURSA", 2 },
      { "ZUBAT", 4 }, { "DUNSPARCE", 4 } },
    { { "GEODUDE", 3 }, { "ZUBAT", 2 }, { "GEODUDE", 2 }, { "GEODUDE", 4 }, { "ZUBAT", 2 }, { "ZUBAT", 4 },
      { "DUNSPARCE", 4 } },
    { { "GEODUDE", 3 }, { "ZUBAT", 2 }, { "GEODUDE", 2 }, { "GEODUDE", 4 }, { "ZUBAT", 2 }, { "ZUBAT", 4 },
      { "DUNSPARCE", 4 } }),
    { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "MAGIKARP", 5, 9 }),
  JO_DARK_CAVE_EAST = water(cave(
    { { "GEODUDE", 23 }, { "ZUBAT", 23 }, { "GRAVELER", 25 }, { "URSARING", 25 }, { "TEDDIURSA", 20 },
      { "GOLBAT", 23 }, { "GOLBAT", 23 } },
    { { "GEODUDE", 23 }, { "ZUBAT", 23 }, { "GRAVELER", 25 }, { "URSARING", 25 }, { "URSARING", 30 },
      { "GOLBAT", 23 }, { "GOLBAT", 23 } },
    { { "GEODUDE", 23 }, { "ZUBAT", 23 }, { "GRAVELER", 25 }, { "WOBBUFFET", 20 }, { "WOBBUFFET", 25 },
      { "GOLBAT", 23 }, { "GOLBAT", 23 } }),
    { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "MAGIKARP", 5, 9 }),
  JO_MT_MORTAR_1F = water(cave(
    { { "RATTATA", 14 }, { "ZUBAT", 13 }, { "MACHOP", 14 }, { "GOLBAT", 13 },
      { "GEODUDE", 14 }, { "RATICATE", 16 }, { "RATICATE", 16 } }, nil,
    { { "RATTATA", 14 }, { "ZUBAT", 13 }, { "MARILL", 14 }, { "GOLBAT", 13 },
      { "GEODUDE", 14 }, { "RATICATE", 16 }, { "RATICATE", 16 } }),
    { "GOLDEEN", 15, 19 }, { "MARILL", 20, 24 }, { "SEAKING", 20, 24 }),
  JO_MT_MORTAR_1F_INSIDE = cave(
    { { "GEODUDE", 13 }, { "RATTATA", 14 }, { "MACHOP", 15 }, { "RATICATE", 14 },
      { "ZUBAT", 15 }, { "GOLBAT", 15 }, { "GOLBAT", 15 } }, nil,
    { { "GEODUDE", 13 }, { "RATTATA", 14 }, { "RATICATE", 15 }, { "ZUBAT", 14 },
      { "MARILL", 15 }, { "GOLBAT", 15 }, { "GOLBAT", 15 } }),
  JO_MT_MORTAR_2F = water(cave(
    { { "GRAVELER", 31 }, { "MACHOKE", 32 }, { "GEODUDE", 31 }, { "RATICATE", 30 },
      { "MACHOP", 28 }, { "GOLBAT", 30 }, { "GOLBAT", 30 } }, nil,
    { { "GRAVELER", 31 }, { "GEODUDE", 31 }, { "RATICATE", 30 }, { "GOLBAT", 30 },
      { "MARILL", 28 }, { "GOLBAT", 32 }, { "GOLBAT", 32 } }),
    { "GOLDEEN", 20, 24 }, { "MARILL", 25, 29 }, { "SEAKING", 25, 29 }),
  JO_MT_MORTAR_B1F = water(cave(
    { { "ZUBAT", 15 }, { "ZUBAT", 17 }, { "GOLBAT", 17 }, { "MACHOP", 16 },
      { "GEODUDE", 16 }, { "RATICATE", 18 }, { "RATICATE", 18 } }, nil,
    { { "ZUBAT", 15 }, { "ZUBAT", 17 }, { "GOLBAT", 17 }, { "MARILL", 16 },
      { "GEODUDE", 16 }, { "RATICATE", 18 }, { "RATICATE", 18 } }),
    { "GOLDEEN", 15, 19 }, { "MARILL", 20, 24 }, { "SEAKING", 20, 24 }),
  JO_ROUTE_27 = water(grass(
    { { "DODUO", 28 }, { "ARBOK", 28 }, { "RATICATE", 30 }, { "DODUO", 30 }, { "PONYTA", 32 },
      { "DODRIO", 30 }, { "DODRIO", 30 } }, nil,
    { { "QUAGSIRE", 28 }, { "NOCTOWL", 28 }, { "RATICATE", 30 }, { "QUAGSIRE", 30 }, { "NOCTOWL", 32 },
      { "NOCTOWL", 32 }, { "NOCTOWL", 32 } }),
    { "TENTACOOL", 20, 24 }, { "TENTACOOL", 15, 19 }, { "TENTACRUEL", 20, 24 }),
  JO_ROUTE_26 = water(grass(
    { { "DODUO", 28 }, { "SANDSLASH", 28 }, { "PONYTA", 32 }, { "RATICATE", 30 }, { "DODUO", 30 },
      { "ARBOK", 30 }, { "ARBOK", 30 } }, nil,
    { { "NOCTOWL", 28 }, { "RATICATE", 28 }, { "NOCTOWL", 32 }, { "RATICATE", 30 }, { "QUAGSIRE", 30 },
      { "QUAGSIRE", 30 }, { "QUAGSIRE", 30 } }),
    { "TENTACOOL", 30, 34 }, { "TENTACOOL", 25, 29 }, { "TENTACRUEL", 30, 34 }),
  JO_TOHJO_FALLS = water(cave(
    { { "ZUBAT", 22 }, { "RATICATE", 22 }, { "GOLBAT", 24 }, { "SLOWPOKE", 21 }, { "RATTATA", 20 },
      { "SLOWPOKE", 23 }, { "SLOWPOKE", 23 } }, nil,
    { { "ZUBAT", 22 }, { "RATICATE", 22 }, { "GOLBAT", 24 }, { "SLOWPOKE", 21 }, { "RATTATA", 20 },
      { "SLOWPOKE", 23 }, { "SLOWPOKE", 23 } }),
    { "GOLDEEN", 20, 24 }, { "SLOWPOKE", 20, 24 }, { "SEAKING", 20, 24 }),
  JO_VICTORY_ROAD = cave(
    { { "GRAVELER", 34 }, { "RHYHORN", 32 }, { "ONIX", 33 }, { "GOLBAT", 34 }, { "SANDSLASH", 35 },
      { "RHYDON", 35 }, { "RHYDON", 35 } }, nil,
    { { "GOLBAT", 34 }, { "GRAVELER", 34 }, { "ONIX", 32 }, { "GRAVELER", 36 }, { "GRAVELER", 38 },
      { "GRAVELER", 40 }, { "GRAVELER", 40 } }),
  JO_ROUTE_28 = water(grass(
    { { "TANGELA", 39 }, { "PONYTA", 40 }, { "RAPIDASH", 40 }, { "ARBOK", 42 },
      { "DODUO", 41 }, { "DODRIO", 43 }, { "DODRIO", 43 } }, nil,
    { { "TANGELA", 39 }, { "POLIWHIRL", 40 }, { "GOLBAT", 40 }, { "POLIWHIRL", 40 },
      { "GOLBAT", 42 }, { "GOLBAT", 42 }, { "GOLBAT", 42 } }),
    { "POLIWAG", 40, 44 }, { "POLIWAG", 35, 39 }, { "POLIWHIRL", 40, 44 }),
  JO_MT_SILVER = water(grass(
    { { "TANGELA", 41 }, { "PONYTA", 42 }, { "ARBOK", 42 }, { "RAPIDASH", 44 },
      { "DODUO", 41 }, { "DODRIO", 43 }, { "DODRIO", 43 } }, nil,
    { { "TANGELA", 41 }, { "POLIWHIRL", 42 }, { "GOLBAT", 42 }, { "POLIWHIRL", 44 },
      { "GOLBAT", 40 }, { "GOLBAT", 44 }, { "GOLBAT", 44 } }),
    { "POLIWHIRL", 35, 39 }, { "POLIWHIRL", 40, 44 }, { "POLIWAG", 35, 39 }),
  JO_MT_SILVER_1F = cave(
    { { "GRAVELER", 43 }, { "URSARING", 44 }, { "ONIX", 42 }, { "MAGMAR", 45 },
      { "GOLBAT", 45 }, { "LARVITAR", 20 }, { "LARVITAR", 15 } }, nil,
    { { "GRAVELER", 43 }, { "GOLBAT", 44 }, { "ONIX", 42 }, { "GOLBAT", 42 },
      { "GOLDUCK", 45 }, { "GOLBAT", 46 }, { "GOLBAT", 46 } }),
  JO_MT_SILVER_2F = water(cave(
    { { "GOLBAT", 48 }, { "MACHOKE", 48 }, { "URSARING", 47 }, { "PARASECT", 46 },
      { "PARASECT", 48 }, { "LARVITAR", 15 }, { "LARVITAR", 20 } }, nil,
    { { "GOLBAT", 48 }, { "GOLDUCK", 48 }, { "GOLBAT", 46 }, { "PARASECT", 46 },
      { "PARASECT", 48 }, { "MISDREAVUS", 45 }, { "MISDREAVUS", 45 } }),
    { "SEAKING", 35, 39 }, { "GOLDUCK", 35, 39 }, { "GOLDEEN", 35, 39 }),
  JO_MT_SILVER_TOP = cave(
    { { "GOLBAT", 51 }, { "ONIX", 48 }, { "GRAVELER", 48 }, { "URSARING", 50 },
      { "LARVITAR", 20 }, { "LARVITAR", 15 }, { "PUPITAR", 20 } }, nil,
    { { "GOLBAT", 51 }, { "ONIX", 48 }, { "GRAVELER", 48 }, { "GOLBAT", 49 },
      { "GOLDUCK", 45 }, { "GOLBAT", 53 }, { "GOLBAT", 53 } }),
  JO_MT_SILVER_ROOMS = cave(
    { { "GOLBAT", 48 }, { "GOLBAT", 46 }, { "GOLBAT", 50 }, { "PARASECT", 46 },
      { "PARASECT", 48 }, { "PARASECT", 50 }, { "PARASECT", 52 } }, nil,
    { { "MISDREAVUS", 45 }, { "GOLBAT", 48 }, { "GOLBAT", 50 }, { "PARASECT", 46 },
      { "PARASECT", 48 }, { "PARASECT", 50 }, { "PARASECT", 52 } }),
}
