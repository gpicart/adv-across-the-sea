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

local SEA = { { "TENTACOOL", 20, 29 }, { "TENTACOOL", 15, 24 }, { "TENTACRUEL", 25, 29 } }
local BAY = { { "TENTACOOL", 25, 29 }, { "TENTACOOL", 20, 24 }, { "TENTACRUEL", 25, 29 } }
local POND = { { "POLIWAG", 20, 29 }, { "POLIWAG", 15, 24 }, { "POLIWHIRL", 25, 29 } }
local CAVE = { { "WOOPER", 20, 29 }, { "QUAGSIRE", 25, 29 }, { "QUAGSIRE", 20, 24 } }
local KARP = { { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 }, { "MAGIKARP", 10, 14 } }
local MORTAR = { { "GOLDEEN", 20, 24 }, { "MARILL", 25, 29 }, { "SEAKING", 25, 29 } }

return {
  JO_NEW_BARK_TOWN = { SEA, AT_SEA },
  JO_CHERRYGROVE_CITY = { SEA, AT_SHORE },
  JO_ROUTE_30 = { POND, AT_POND },
  JO_ROUTE_31 = { POND, AT_POND },
  JO_VIOLET_CITY = { POND, AT_POND },
  JO_ROUTE_32 = { { { "TENTACOOL", 20, 29 }, { "QUAGSIRE", 25, 29 }, { "TENTACRUEL", 25, 29 } }, AT_BRIDGE },
  JO_UNION_CAVE_1F = { CAVE, AT_LAKE },
  JO_UNION_CAVE_B1F = { CAVE, AT_LAKE },
  JO_UNION_CAVE_B2F = { { { "TENTACOOL", 20, 24 }, { "QUAGSIRE", 25, 29 }, { "TENTACRUEL", 25, 29 } }, AT_LAKE },
  JO_RUINS_OF_ALPH = { CAVE, AT_POND },
  JO_ILEX_FOREST = { { { "PSYDUCK", 20, 24 }, { "PSYDUCK", 15, 19 }, { "GOLDUCK", 20, 24 } }, AT_POND },
  JO_ROUTE_34 = { BAY, AT_SHORE },
  JO_GOLDENROD_CITY = { BAY, AT_SHORE },
  JO_SLOWPOKE_WELL_B1F = { { { "SLOWPOKE", 20, 29 }, { "SLOWPOKE", 25, 29 }, { "SLOWPOKE", 15, 24 } }, AT_LAKE },
  JO_SLOWPOKE_WELL_B2F = { { { "SLOWPOKE", 20, 24 }, { "SLOWPOKE", 25, 29 }, { "SLOWBRO", 25, 29 } }, AT_LAKE },
  JO_ROUTE_35 = { { { "PSYDUCK", 20, 29 }, { "PSYDUCK", 15, 24 }, { "GOLDUCK", 25, 29 } }, AT_POND },
  JO_NATIONAL_PARK = { nil, AT_SHORE },
  JO_ECRUTEAK_CITY = { POND, AT_POND },
  JO_OLIVINE_CITY = { SEA, AT_SHORE },
  JO_ROUTE_40 = { SEA, AT_SHORE },
  JO_WHIRL_ISLAND_SW = { { { "TENTACOOL", 25, 29 }, { "HORSEA", 20, 24 }, { "TENTACRUEL", 25, 29 } }, AT_WHIRL },
  JO_WHIRL_ISLAND_B2F = { { { "HORSEA", 20, 24 }, { "HORSEA", 25, 29 }, { "TENTACRUEL", 25, 29 } }, AT_WHIRL },
  JO_WHIRL_ISLAND_CHAMBER = { { { "HORSEA", 25, 29 }, { "TENTACRUEL", 25, 29 }, { "SEADRA", 25, 29 } }, AT_WHIRL },
  JO_ROUTE_41 = { { { "TENTACOOL", 25, 29 }, { "TENTACRUEL", 25, 29 }, { "MANTINE", 25, 29 } }, AT_SEA },
  JO_CIANWOOD_CITY = { SEA, AT_SHORE },
  JO_ROUTE_42 = { { { "GOLDEEN", 25, 29 }, { "GOLDEEN", 20, 24 }, { "SEAKING", 25, 29 } }, AT_LAKE },
  JO_ROUTE_43 = { { { "MAGIKARP", 25, 29 }, { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 } }, AT_POND },
  JO_LAKE_OF_RAGE = { { { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 }, { "GYARADOS", 20, 24 } }, AT_RAGE },
  JO_ROUTE_44 = { { { "POLIWAG", 30, 34 }, { "POLIWAG", 25, 29 }, { "POLIWHIRL", 30, 34 } }, AT_REEDS },
  JO_BLACKTHORN_CITY = { KARP, AT_POND },
  JO_DRAGONS_DEN_B1F = { { { "MAGIKARP", 20, 24 }, { "MAGIKARP", 15, 19 }, { "DRATINI", 15, 19 } }, AT_DRAGONS },
  JO_ROUTE_45 = { { { "MAGIKARP", 25, 29 }, { "MAGIKARP", 20, 24 }, { "MAGIKARP", 10, 14 } }, AT_DRAGONS },
  JO_DARK_CAVE_WEST = { KARP, AT_LAKE },
  JO_DARK_CAVE_EAST = { KARP, AT_LAKE },
  JO_MT_MORTAR_1F = { MORTAR, AT_LAKE },
  JO_MT_MORTAR_2F = { { { "GOLDEEN", 25, 29 }, { "MARILL", 30, 34 }, { "SEAKING", 30, 34 } }, AT_LAKE },
  JO_MT_MORTAR_B1F = { MORTAR, AT_LAKE },
  JO_ROUTE_27 = { BAY, AT_SEA },
  JO_ROUTE_26 = { { { "TENTACOOL", 35, 39 }, { "TENTACOOL", 30, 34 }, { "TENTACRUEL", 35, 39 } }, AT_SEA },
  JO_TOHJO_FALLS = { { { "GOLDEEN", 25, 29 }, { "SLOWPOKE", 25, 29 }, { "SEAKING", 25, 29 } }, AT_LAKE },
  JO_ROUTE_28 = { { { "POLIWAG", 40, 44 }, { "POLIWAG", 35, 39 }, { "POLIWHIRL", 40, 44 } }, AT_POND },
  JO_MT_SILVER = { { { "POLIWHIRL", 35, 39 }, { "POLIWHIRL", 40, 44 }, { "POLIWAG", 35, 39 } }, AT_POND },
  JO_MT_SILVER_2F = { { { "SEAKING", 35, 39 }, { "GOLDUCK", 35, 39 }, { "GOLDEEN", 35, 39 } }, AT_LAKE },
}
