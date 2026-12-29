-- The few POKéMON of Kanto's and Hoenn's maps that have no cry
-- when they are spoken to: here they cry first, as all the others
-- do.  Those of Johto have it among their steps (src/OwnScripts.lua), and
-- tests/drivers/cries.lua looks for any without it.
--
-- The dolls of LORELEI and COPYCAT stay silent, and so do BILL when he is a
-- CLEFAIRY, a SNORLAX that sleeps and the MEOWTH of JESSIE and JAMES, who
-- speaks as people do.
local MapCries = {}

local KEY = "sea:cry:"

-- By map and species, the people of the map that are one, by their number.
-- Those of the DAY CARES' gardens did nothing at all.
MapCries.SILENT = {
  FR_CERULEAN_CITY = { SLOWBRO = { 5 } },
  FR_PEWTER_CITY_POKEMON_CENTER_1F = { JIGGLYPUFF = { 1 } },
  FR_FOUR_ISLAND = { DODUO = { 2 }, NIDORAN_F = { 3 }, NIDORAN_M = { 4 }, PSYDUCK = { 5 } },
  EM_MT_CHIMNEY = { POOCHYENA = { 11, 12, 14, 15, 18, 19, 20, 21, 23, 24 } },
  EM_ROUTE117 = { ZIGZAGOON = { 4 }, KECLEON = { 5 }, AZUMARILL = { 6 }, PIKACHU = { 7 } },
}

-- `script`: what it says after it, if it says anything.
local function withCry(species, script)
  local cry = { op = "playmoncry", [1] = species, [2] = 0 }
  if script then return { cry, { op = "goto", target = script, [1] = script } } end
  return { { op = "lock" }, { op = "faceplayer" }, cry, { op = "waitmoncry" }, { op = "release" }, { op = "end" } }
end

local function byNumber(objects)
  local out = {}
  for _, one in ipairs(objects) do out[one.localId] = one end
  return out
end

-- A script may be of several of them: each one's leads to it.
local function addTo(bundle, map, numbers, species)
  local people = byNumber(bundle.events[map].objects)
  for _, number in ipairs(numbers) do
    local one, key = people[number], KEY .. map .. ":" .. number
    if one and one.scriptKey ~= key then
      rawset(bundle.scripts, key, withCry(species, one.scriptKey))
      one.scriptKey, one.scriptPtr = key, nil
    end
  end
end

-- When the game is ready.  `species`: the numbers by name; `maps`: the game's.
function MapCries.install(space, species, maps)
  local bundle, touched = space.ensureBundle(nil), {}
  for map, rows in pairs(MapCries.SILENT) do
    if bundle.events[map] then
      for name, numbers in pairs(rows) do addTo(bundle, map, numbers, species["SPECIES_" .. name]) end
      touched[map] = maps[map]
    end
  end
  space.attachEventsToMaps(touched, bundle)
end

return MapCries
