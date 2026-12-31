-- The POKéMON that live in a region written here (src/JohtoWilds.lua): by the
-- hour, and only where a map's letters say (src/MapGrid.lua), or on every
-- cell of an `inside` (src/OwnImport.lua).  A list has one row for each of
-- the engine's slots: twelve on land, five in the rocks and ten for the rods.
local MapGrid = require((...):gsub("[^.]+$", "") .. "MapGrid")

local OwnWilds = {}
OwnWilds.__index = OwnWilds

-- The water's have three rows, and this is which one each of its slots is:
-- they come up 60, 30, 5, 4 and 1 times in a hundred.
local WATER = { 1, 2, 3, 3, 3 }
local GRASS_RATE, WATER_RATE, ROCKS_RATE, RODS_RATE = 21, 2, 20, 30
local BY_HOUR = { "land", "fishing" } -- those that are not the same all day

function OwnWilds.part(hour)
  return (hour < 4 or hour >= 18) and "night" or hour < 10 and "morning" or "day"
end

-- `hour()`: from 0 to 23.
function OwnWilds.new(region, engine, hour)
  local species = engine.Constants.of(engine.GameVersion.get()).species.byName
  return setmetatable({ region = region, encounters = engine.Encounters, species = species, hour = hour }, OwnWilds)
end

-- `slots`: which row each one is, when it is not one for each.
function OwnWilds:area(list, rate, slots)
  local out = { rate = rate, slots = {} }
  for i = 1, slots and #slots or #list do
    local row = assert(list[slots and slots[i] or i], "a list of the wild is short")
    out.slots[i] = { species = assert(self.species["SPECIES_" .. row[1]], row[1]), minLevel = row[2],
      maxLevel = row[3] or row[2] }
  end
  return out
end

-- A map's table at an hour of the day.
function OwnWilds:tableOf(wild, part)
  local rods = wild.fishing and wild.fishing[part == "night" and "night" or "day"]
  return { land = wild[part] and self:area(wild[part], wild.rate or GRASS_RATE),
    water = wild.water and self:area(wild.water, WATER_RATE, WATER),
    fishing = rods and self:area(rods, RODS_RATE),
    rocks = wild.rocks and self:area(wild.rocks, ROCKS_RATE) }
end

local function add(all, more)
  for _, slot in ipairs(all and more and more.slots or {}) do all.slots[#all.slots + 1] = slot end
end

-- Each map's, with those of the whole day together.
function OwnWilds:wholeDay()
  local out = {}
  for mapId, wild in pairs(self.region.wilds) do
    local all = self:tableOf(wild, "morning")
    for _, part in ipairs({ "day", "night" }) do
      local other = self:tableOf(wild, part)
      for _, kind in ipairs(BY_HOUR) do add(all[kind], other[kind]) end
    end
    out[mapId] = all
  end
  return out
end

-- Whether two tables have the same POKéMON, in the same slots.
local function same(one, other)
  if type(one) ~= "table" or type(other) ~= "table" then return one == other end
  for key, value in pairs(one) do if not same(value, other[key]) then return false end end
  for key in pairs(other) do if one[key] == nil then return false end end
  return true
end

-- A map's tables by the part of the day, { parts, tables }: without "morning"
-- when it is as "day".  False when the hour changes nothing.
function OwnWilds:partsOf(mapId)
  local wild, tables = self.region.wilds[mapId], {}
  if not wild then return false end
  for _, part in ipairs({ "morning", "day", "night" }) do tables[part] = self:tableOf(wild, part) end
  local isPlain = same(tables.morning, tables.day)
  if isPlain and same(tables.day, tables.night) then return false end
  return { parts = isPlain and { "day", "night" } or { "morning", "day", "night" }, tables = tables }
end

-- For other mods: those of a map with the part it is `now`, nil where the
-- hour changes nothing.
function OwnWilds:hours(mapId)
  self.byHour = self.byHour or {}
  if self.byHour[mapId] == nil then self.byHour[mapId] = self:partsOf(mapId) end
  local own = self.byHour[mapId]
  if not own then return nil end
  self:refresh()
  local now = self.current
  return { parts = own.parts, tables = own.tables, now = now == "morning" and #own.parts == 2 and "day" or now }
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
