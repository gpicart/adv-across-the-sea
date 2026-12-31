-- Every POKéMON of Johto lives in Johto: those of Gold, Silver and Crystal
-- together, in its grass and caves, on its water, and by its rods and rocks.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, OwnWilds = Kit.module("Johto"), Kit.module("OwnWilds")
local _, emerald = Kit.constants()
local SLOTS = { land = 12, water = 5, fishing = 10, rocks = 5 }
local PARTS = { "morning", "day", "night" }

local own = setmetatable({ species = emerald.species.byName, region = Johto }, OwnWilds)
local tables = {} -- by part of the day and map
for _, part in ipairs(PARTS) do
  tables[part] = {}
  for map, wild in pairs(Johto.wilds) do tables[part][map] = own:tableOf(wild, part) end
end

-- Every slot has somebody, of a level that can be.
local where, highest = {}, 0
for part, maps in pairs(tables) do
  for map, wild in pairs(maps) do
    for kind, area in pairs(wild) do
      t.equal(#area.slots, SLOTS[kind], ("%s, %s of the %s"):format(map, kind, part))
      for _, slot in ipairs(area.slots) do
        where[slot.species] = map
        highest = math.max(highest, slot.maxLevel)
        if slot.minLevel > slot.maxLevel or slot.minLevel < 2 then t.check(false, map .. ": a level of " .. kind) end
      end
    end
  end
end
t.check(highest < 60, "nobody is stronger than on MT. SILVER")

-- One of each family is met there: the others evolve from it, or hatch.
-- Those of the story, the eggs and the gifts are not here: the first three,
-- TOGEPI, SUDOWOODO, TYROGUE, EEVEE, PORYGON and the legendary ones.
local FAMILIES = [[
  HOOTHOOT SENTRET LEDYBA SPINARAK ZUBAT CHINCHOU PIKACHU CLEFAIRY JIGGLYPUFF NATU MAREEP ODDISH MARILL POLIWAG
  HOPPIP AIPOM SUNKERN YANMA WOOPER MURKROW SLOWPOKE MISDREAVUS UNOWN WOBBUFFET GIRAFARIG PINECO DUNSPARCE GLIGAR
  ONIX SNUBBULL QWILFISH SCYTHER SHUCKLE HERACROSS SNEASEL TEDDIURSA SLUGMA SWINUB CORSOLA REMORAID DELIBIRD
  MANTINE SKARMORY HOUNDOUR HORSEA PHANPY STANTLER SMEARGLE JYNX ELECTABUZZ MAGMAR MILTANK CHANSEY LARVITAR
  VULPIX GROWLITHE MANKEY MEOWTH NIDORAN_F NIDORAN_M EKANS SANDSHREW PARAS VENONAT PSYDUCK ABRA MACHOP BELLSPROUT
  TENTACOOL GEODUDE PONYTA MAGNEMITE FARFETCHD DODUO SEEL SHELLDER GASTLY DROWZEE KRABBY EXEGGCUTE LICKITUNG
  KOFFING RHYHORN TANGELA GOLDEEN STARYU PINSIR TAUROS DITTO DRATINI MAGIKARP CATERPIE WEEDLE PIDGEY RATTATA
  SPEAROW CUBONE VOLTORB]]
local GIVEN = { CUBONE = true, VOLTORB = true } -- for coins, and by TIM of Olivine
for name in FAMILIES:gmatch("%S+") do
  local species = emerald.species.byName["SPECIES_" .. name]
  t.check(species and (where[species] or GIVEN[name]), name .. " lives in Johto")
end
local prizes = {}
for _, row in ipairs(Kit.module("CornerPrizes").LISTS.monPrizes) do prizes[row.name] = row.level end
t.check(prizes.PORYGON and prizes.CUBONE, "the GAME CORNER has the ones nobody meets")

-- Who comes to the shore, by the hour.
local function has(part, map, kind, name)
  for _, slot in ipairs(tables[part][map][kind].slots) do
    if slot.species == emerald.species.byName["SPECIES_" .. name] then return true end
  end
  return false
end
t.check(has("day", "JO_OLIVINE_CITY", "fishing", "CORSOLA")
  and not has("night", "JO_OLIVINE_CITY", "fishing", "CORSOLA"),
  "CORSOLA by day")
t.check(has("night", "JO_OLIVINE_CITY", "fishing", "STARYU"), "STARYU at night")
t.check(has("day", "JO_ROUTE_36", "land", "VULPIX") and has("day", "JO_ROUTE_36", "land", "GROWLITHE"),
  "VULPIX and GROWLITHE on Route 36")
t.check(has("day", "JO_CIANWOOD_CITY", "rocks", "SHUCKLE"), "SHUCKLE under the rocks")

-- The POKéDEX looks at the whole day.
local function anyTime(kind, map, name)
  for _, slot in ipairs(own:wholeDay()[map][kind].slots) do
    if slot.species == emerald.species.byName["SPECIES_" .. name] then return true end
  end
  return false
end
t.check(anyTime("fishing", "JO_OLIVINE_CITY", "STARYU") and anyTime("fishing", "JO_OLIVINE_CITY", "CORSOLA"),
  "the POKéDEX knows both of the shore")
t.check(anyTime("land", "JO_ROUTE_37", "MURKROW"), "and those of the night")
t.finish()
