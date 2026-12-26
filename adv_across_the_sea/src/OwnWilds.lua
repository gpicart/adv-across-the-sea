-- The POKéMON that live in a region written here (src/JohtoWilds.lua): by the
-- hour, and only where a map's letters say (src/MapGrid.lua), or on every
-- cell of an `inside` (src/OwnImport.lua).  A list with twelve rows is one for each slot.
local MapGrid = require((...):gsub("[^.]+$", "") .. "MapGrid")

local OwnWilds = {}
OwnWilds.__index = OwnWilds

-- Which row of a list each of the engine's slots is: those of the land come up
-- 20, 20, 10, 10, 10, 10, 5, 5, 4, 4, 1 and 1 times in a hundred, and those of
-- the water 60, 30, 5, 4 and 1.
local LAND, WATER = { 1, 2, 1, 2, 3, 3, 4, 4, 5, 6, 5, 7 }, { 1, 2, 3, 3, 3 }
local GRASS_RATE, WATER_RATE = 21, 2

function OwnWilds.part(hour)
  return (hour < 4 or hour >= 18) and "night" or hour < 10 and "morning" or "day"
end

-- `hour()`: from 0 to 23.
function OwnWilds.new(region, engine, hour)
  local species = engine.Constants.of(engine.GameVersion.get()).species.byName
  return setmetatable({ region = region, encounters = engine.Encounters, species = species, hour = hour }, OwnWilds)
end

function OwnWilds:area(list, slots, rate)
  local out = { rate = rate, slots = {} }
  for i, at in ipairs(slots) do
    if #list == #slots then at = i end
    local row = assert(list[at], "a list of the wild is short")
    out.slots[i] = { species = assert(self.species["SPECIES_" .. row[1]], row[1]), minLevel = row[2],
      maxLevel = row[3] or row[2] }
  end
  return out
end

-- A map's table at an hour of the day.
function OwnWilds:tableOf(wild, part)
  return { land = wild[part] and self:area(wild[part], LAND, wild.rate or GRASS_RATE),
    water = wild.water and self:area(wild.water, WATER, WATER_RATE) }
end

-- Each map's, with those of the whole day together.
function OwnWilds:wholeDay()
  local out = {}
  for mapId, wild in pairs(self.region.wilds) do
    local all = self:tableOf(wild, "morning")
    for _, part in ipairs({ "day", "night" }) do
      local land = self:tableOf(wild, part).land
      for _, slot in ipairs(all.land and land and land.slots or {}) do all.land.slots[#all.land.slots + 1] = slot end
    end
    out[mapId] = all
  end
  return out
end

function OwnWilds:refresh()
  local part = OwnWilds.part(self.hour())
  if part == self.current then return end
  self.current = part
  for mapId, wild in pairs(self.region.wilds) do self.encounters._tables[mapId] = self:tableOf(wild, part) end
end

-- `blocks`: those of each map, by its name.
function OwnWilds:install(blocks)
  self.encounters.ensureLoaded()
  local types = self.encounters._encounterTypes or {}
  for mapId in pairs(self.region.wilds) do
    local row = {}
    for id, behavior in pairs(blocks[mapId]:behaviors()) do
      row[id] = MapGrid.WILDS[behavior]
    end
    types[self.region.tag .. mapId] = row
  end
  self.encounters.installEncounterTypes(types)
  self:refresh()
end

return OwnWilds
