-- The POKéMON a story begins with: three of any generation, a different
-- generation in each region.  Which trio was taken where is kept in the save.
-- A region's own rival has nothing to do with it: he goes by the type, in the
-- game's own variable, and always fights with his region's.
local Starters = {}
Starters.__index = Starters

local KEY = "starters"

-- In the order they are shown.  A species is the number the games give it, and
-- the two after it are what it grows into, at the levels of `grows`.
Starters.TYPES = { "grass", "fire", "water" }
Starters.TRIOS = {
  { id = "kanto", name = "KANTO", species = { grass = 1, fire = 4, water = 7 },
    grows = { grass = { 16, 32 }, fire = { 16, 36 }, water = { 16, 36 } } },
  { id = "johto", name = "JOHTO", species = { grass = 152, fire = 155, water = 158 },
    grows = { grass = { 16, 32 }, fire = { 14, 36 }, water = { 18, 30 } } },
  { id = "hoenn", name = "HOENN", species = { grass = 277, fire = 280, water = 283 },
    grows = { grass = { 16, 36 }, fire = { 16, 36 }, water = { 16, 36 } } },
}

-- Emerald's own region, beside those of src/Regions.lua.  `trio` is the one
-- its game has; `order`, how `var` counts the types, from 0.
Starters.HOST = {
  id = "hoenn",
  starters = { trio = "hoenn", var = "VAR_STARTER_MON", order = { "grass", "fire", "water" } },
}

local function trioById(id)
  for _, trio in ipairs(Starters.TRIOS) do
    if trio.id == id then return trio end
  end
end

-- `save`: the mod's own values in the save, with get and set.
function Starters.new(regions, save)
  local self = setmetatable({ save = save, regions = { [Starters.HOST.id] = Starters.HOST } }, Starters)
  for _, region in ipairs(regions) do self.regions[region.id] = region end
  return self
end

-- Those no other region has given yet, in order.
function Starters:offered(regionId)
  local taken, out = {}, {}
  for id, trio in pairs(self.save:get(KEY) or {}) do
    if id ~= regionId then taken[trio] = true end
  end
  for _, trio in ipairs(Starters.TRIOS) do
    if not taken[trio.id] then out[#out + 1] = trio end
  end
  return out
end

function Starters:choose(regionId, trio)
  local kept = {}
  for id, other in pairs(self.save:get(KEY) or {}) do kept[id] = other end
  kept[regionId] = trio.id
  self.save:set(KEY, kept)
end

-- The trio chosen in a region, or nil.
function Starters:chosen(regionId)
  return trioById((self.save:get(KEY) or {})[regionId])
end

-- The trio of a region: until one is chosen, its game's own.
function Starters:trio(regionId)
  return self:chosen(regionId) or trioById(self.regions[regionId].starters.trio)
end

-- What `number`, as the region's variable counts, is.  What is not one of the
-- three is the first, as in both games.
function Starters:kindOf(regionId, number)
  local order = self.regions[regionId].starters.order
  return order[(tonumber(number) or 0) + 1] or order[1]
end

-- The species of a trio that `number`, as the region's variable counts, is.
function Starters:species(regionId, number)
  return self:trio(regionId).species[self:kindOf(regionId, number)]
end

-- One of a region's trio as it is at `level`.
function Starters:grown(regionId, kind, level)
  local trio = self:trio(regionId)
  local species = trio.species[kind]
  for _, at in ipairs(trio.grows[kind]) do
    if level >= at then species = species + 1 end
  end
  return species
end

-- How a region's variable counts a type.
function Starters:numberOf(regionId, kind)
  for i, name in ipairs(self.regions[regionId].starters.order) do
    if name == kind then return i - 1 end
  end
end

return Starters
