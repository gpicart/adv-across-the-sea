-- Who lives in the water of Johto.  First those one meets on it: { species,
-- lowest level, highest }, which come up 60, 30 and 10 times in a hundred.
-- Then those of the rods, by day and, when they are others, by night.

local OLD, GOOD, SUPER = 10, 20, 40 -- the level of what each rod takes out
local function hook(out, level, names)
  for name in names:gmatch("%S+") do out[#out + 1] = { name, level } end
end

-- The ten slots of the rods: the old one's two come up 70 and 30 times in a
-- hundred, the good one's three 60, 20 and 20, and the super one's five 40,
-- 40, 15, 4 and 1.
local function rods(old, good, super)
  local out = {}
  hook(out, OLD, old)
  hook(out, GOOD, good)
  hook(out, SUPER, super)
  return out
end

-- `rare`: who comes by day, and who by night.
local function shore(rare)
  return rods("MAGIKARP KRABBY", "KRABBY MAGIKARP " .. rare, "KRABBY " .. rare .. " KRABBY KINGLER KINGLER")
end

local AT_SHORE = { shore("CORSOLA"), shore("STARYU") }
local AT_SEA = { rods("MAGIKARP TENTACOOL", "TENTACOOL CHINCHOU SHELLDER",
  "CHINCHOU SHELLDER TENTACRUEL LANTURN LANTURN") }
local AT_POND = { rods("MAGIKARP POLIWAG", "POLIWAG MAGIKARP POLIWAG", "POLIWAG MAGIKARP POLIWAG POLIWHIRL POLIWHIRL") }
local AT_LAKE = { rods("MAGIKARP GOLDEEN", "GOLDEEN MAGIKARP GOLDEEN", "GOLDEEN MAGIKARP GOLDEEN SEAKING SEAKING") }
local AT_WHIRL = { rods("MAGIKARP KRABBY", "KRABBY MAGIKARP HORSEA", "KRABBY HORSEA HORSEA KINGLER SEADRA") }
local AT_DRAGONS = { rods("MAGIKARP MAGIKARP", "MAGIKARP DRATINI MAGIKARP",
  "MAGIKARP DRATINI MAGIKARP DRAGONAIR DRAGONAIR") }
local AT_RAGE = { rods("MAGIKARP MAGIKARP", "MAGIKARP GYARADOS MAGIKARP",
  "MAGIKARP GYARADOS MAGIKARP GYARADOS GYARADOS") }
local AT_BRIDGE = { rods("MAGIKARP TENTACOOL", "TENTACOOL MAGIKARP QWILFISH",
  "TENTACOOL QWILFISH TENTACOOL QWILFISH QWILFISH") }
local AT_REEDS = { rods("MAGIKARP POLIWAG", "POLIWAG MAGIKARP REMORAID",
  "POLIWAG REMORAID MAGIKARP REMORAID REMORAID") }

local SEA = { { "TENTACOOL", 15, 24 }, { "TENTACOOL", 10, 19 }, { "TENTACRUEL", 20, 24 } }
local BAY = { { "TENTACOOL", 20, 24 }, { "TENTACOOL", 15, 19 }, { "TENTACRUEL", 20, 24 } }
local POND = { { "POLIWAG", 15, 24 }, { "POLIWAG", 10, 19 }, { "POLIWHIRL", 20, 24 } }
local CAVE = { { "WOOPER", 15, 24 }, { "QUAGSIRE", 20, 24 }, { "QUAGSIRE", 15, 19 } }
local KARP = { { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "MAGIKARP", 5, 9 } }
local MORTAR = { { "GOLDEEN", 15, 19 }, { "MARILL", 20, 24 }, { "SEAKING", 20, 24 } }

return {
  JO_NEW_BARK_TOWN = { SEA, AT_SEA },
  JO_CHERRYGROVE_CITY = { SEA, AT_SHORE },
  JO_ROUTE_30 = { POND, AT_POND },
  JO_ROUTE_31 = { POND, AT_POND },
  JO_VIOLET_CITY = { POND, AT_POND },
  JO_ROUTE_32 = { { { "TENTACOOL", 15, 24 }, { "QUAGSIRE", 20, 24 }, { "TENTACRUEL", 20, 24 } }, AT_BRIDGE },
  JO_UNION_CAVE_1F = { CAVE, AT_LAKE },
  JO_UNION_CAVE_B1F = { CAVE, AT_LAKE },
  JO_UNION_CAVE_B2F = { { { "TENTACOOL", 15, 19 }, { "QUAGSIRE", 20, 24 }, { "TENTACRUEL", 20, 24 } }, AT_LAKE },
  JO_RUINS_OF_ALPH = { CAVE, AT_POND },
  JO_ILEX_FOREST = { { { "PSYDUCK", 15, 19 }, { "PSYDUCK", 10, 14 }, { "GOLDUCK", 15, 19 } }, AT_POND },
  JO_ROUTE_34 = { BAY, AT_SHORE },
  JO_GOLDENROD_CITY = { BAY, AT_SHORE },
  JO_SLOWPOKE_WELL_B1F = { { { "SLOWPOKE", 15, 24 }, { "SLOWPOKE", 20, 24 }, { "SLOWPOKE", 10, 19 } }, AT_LAKE },
  JO_SLOWPOKE_WELL_B2F = { { { "SLOWPOKE", 15, 19 }, { "SLOWPOKE", 20, 24 }, { "SLOWBRO", 20, 24 } }, AT_LAKE },
  JO_ROUTE_35 = { { { "PSYDUCK", 15, 24 }, { "PSYDUCK", 10, 19 }, { "GOLDUCK", 20, 24 } }, AT_POND },
  JO_NATIONAL_PARK = { nil, AT_SHORE },
  JO_ECRUTEAK_CITY = { POND, AT_POND },
  JO_OLIVINE_CITY = { SEA, AT_SHORE },
  JO_ROUTE_40 = { SEA, AT_SHORE },
  JO_WHIRL_ISLAND_SW = { { { "TENTACOOL", 20, 24 }, { "HORSEA", 15, 19 }, { "TENTACRUEL", 20, 24 } }, AT_WHIRL },
  JO_WHIRL_ISLAND_B2F = { { { "HORSEA", 15, 19 }, { "HORSEA", 20, 24 }, { "TENTACRUEL", 20, 24 } }, AT_WHIRL },
  JO_WHIRL_ISLAND_CHAMBER = { { { "HORSEA", 20, 24 }, { "TENTACRUEL", 20, 24 }, { "SEADRA", 20, 24 } }, AT_WHIRL },
  JO_ROUTE_41 = { { { "TENTACOOL", 20, 24 }, { "TENTACRUEL", 20, 24 }, { "MANTINE", 20, 24 } }, AT_SEA },
  JO_CIANWOOD_CITY = { SEA, AT_SHORE },
  JO_ROUTE_42 = { { { "GOLDEEN", 20, 24 }, { "GOLDEEN", 15, 19 }, { "SEAKING", 20, 24 } }, AT_LAKE },
  JO_ROUTE_43 = { { { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 } }, AT_POND },
  JO_LAKE_OF_RAGE = { { { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "GYARADOS", 15, 19 } }, AT_RAGE },
  JO_ROUTE_44 = { { { "POLIWAG", 25, 29 }, { "POLIWAG", 20, 24 }, { "POLIWHIRL", 25, 29 } }, AT_REEDS },
  JO_BLACKTHORN_CITY = { KARP, AT_POND },
  JO_DRAGONS_DEN_B1F = { { { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 }, { "DRATINI", 10, 14 } }, AT_DRAGONS },
  JO_ROUTE_45 = { { { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 }, { "MAGIKARP", 5, 9 } }, AT_DRAGONS },
  JO_DARK_CAVE_WEST = { KARP, AT_LAKE },
  JO_DARK_CAVE_EAST = { KARP, AT_LAKE },
  JO_MT_MORTAR_1F = { MORTAR, AT_LAKE },
  JO_MT_MORTAR_2F = { { { "GOLDEEN", 20, 24 }, { "MARILL", 25, 29 }, { "SEAKING", 25, 29 } }, AT_LAKE },
  JO_MT_MORTAR_B1F = { MORTAR, AT_LAKE },
  JO_ROUTE_27 = { BAY, AT_SEA },
  JO_ROUTE_26 = { { { "TENTACOOL", 30, 34 }, { "TENTACOOL", 25, 29 }, { "TENTACRUEL", 30, 34 } }, AT_SEA },
  JO_TOHJO_FALLS = { { { "GOLDEEN", 20, 24 }, { "SLOWPOKE", 20, 24 }, { "SEAKING", 20, 24 } }, AT_LAKE },
  JO_ROUTE_28 = { { { "POLIWAG", 40, 44 }, { "POLIWAG", 35, 39 }, { "POLIWHIRL", 40, 44 } }, AT_POND },
  JO_MT_SILVER = { { { "POLIWHIRL", 35, 39 }, { "POLIWHIRL", 40, 44 }, { "POLIWAG", 35, 39 } }, AT_POND },
  JO_MT_SILVER_2F = { { { "SEAKING", 35, 39 }, { "GOLDUCK", 35, 39 }, { "GOLDEEN", 35, 39 } }, AT_LAKE },
}
