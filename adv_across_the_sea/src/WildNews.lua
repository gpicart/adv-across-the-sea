-- Where a wild POKéMON is right now, for whoever tells it on the RADIO: read
-- from the game's own tables, so what other mods put in them is told too.
local WildNews = {}
WildNews.__index = WildNews

-- `roads`: a list of { map, place }, as "on ROUTE 1"; `random(n)` as
-- math.random.
function WildNews.new(engine, roads, random)
  return setmetatable({ engine = engine, roads = roads, random = random or math.random }, WildNews)
end

-- The roads among the maps with wild POKéMON; `nameOf(map)`: its place, "ROUTE 29".
function WildNews.roads(maps, nameOf)
  local out = {}
  for map in pairs(maps) do
    local place = nameOf(map)
    if place and place:find("^ROUTE") then out[#out + 1] = { map = map, place = "on " .. place } end
  end
  table.sort(out, function(a, b) return a.map < b.map end)
  return out
end

function WildNews:slots(map)
  local wild = self.engine.Encounters.tableFor(map)
  return wild and wild.land and wild.land.slots or {}
end

-- { species, place }: the last one told does not come twice.
function WildNews:pick()
  local found = {}
  for _, road in ipairs(self.roads) do
    if road.place ~= self.last and #self:slots(road.map) > 0 then found[#found + 1] = road end
  end
  if #found == 0 then return end
  local road = found[self.random(#found)]
  local slots = self:slots(road.map)
  self.last = road.place
  return { species = slots[self.random(#slots)].species, place = road.place }
end

return WildNews
