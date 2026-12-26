-- The map of a region that is read from no game, as src/RegionMapScreen.lua
-- and src/RegionTravel.lua ask it of a region with one.
local folder = (...):gsub("[^.]+$", "")
local OwnMapPicture = require(folder .. "OwnMapPicture")
local PlaceChart = require(folder .. "PlaceChart")
local OwnTravel = require(folder .. "OwnTravel")
local RegionMapPages = require(folder .. "RegionMapPages")

local OwnMapRow = {}
OwnMapRow.__index = OwnMapRow

local CAVE = 4 -- the kind of map where Emerald makes the player's face blink

-- `region`: its `map` has the list of places and the land.  `own`: what is
-- known of it: { owns(mapId), isSet(flag's name), won(), save, wilds() }.
function OwnMapRow.new(region, engine, own)
  local places = PlaceChart.new(region)
  return setmetatable({
    region = region, engine = engine, owns = own.owns, won = own.won,
    here = function() return own.owns(engine.Map.current) end, wildsOf = own.wilds, places = places,
    travel = OwnTravel.new(places, own.save, own.isSet), picture = region.id .. ".map:1",
  }, OwnMapRow)
end

-- The other regions' drawings are moved, with their grids, to make room for
-- Emerald's first column (RegionMapPages.X); this one fills it all.
local SHIFT = 1 - RegionMapPages.X

local function moved(grid)
  local out = {}
  for y, line in pairs(grid) do
    out[y] = {}
    for x, number in pairs(line) do out[y][x + SHIFT] = number end
  end
  return out
end

-- `host` is Emerald's manifest.
function OwnMapRow:newMap(host)
  local over, under = self.places:grids()
  local map = { region = self.region, landings = self.places:landings() }
  local page = RegionMapPages.page(map, 1, host, { over = moved(over), under = moved(under), picture = self.picture })
  page.paint = function() return OwnMapPicture.paint(self.region.map.land, self.places) end
  page.chart = self.places
  page.land = function() return OwnMapPicture.land(self.region.map.land) end
  map.pages = { page }
  return map
end

function OwnMapRow:seen(sec) return self.travel:seen(sec) end

-- The page's number, the player's square and whether it is in a cave.
function OwnMapRow:find()
  local engine, maps = self.engine, self.engine.Field._game.data.maps
  local id = engine.Map.current
  local x, y = self.places:square(id, engine.Player.cellX, engine.Player.cellY, function(mapId)
    return maps[mapId].width, maps[mapId].height
  end)
  return 1, x and x + SHIFT, y, maps[id].mapType == CAVE
end

-- The Pokédex asks where a Pokémon lives (src/RegionDexArea.lua).
function OwnMapRow:wildTables() return self.wildsOf() end

function OwnMapRow:install()
  self.places:install(self.engine)
end

return OwnMapRow
