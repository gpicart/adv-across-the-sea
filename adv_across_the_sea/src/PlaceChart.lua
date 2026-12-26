-- The places of a region that is read from no game (src/JohtoPlaces.lua),
-- told by a number as Emerald's are: which place each map is, what it is
-- called and where it is on the region's page.
local PlaceChart = {}
PlaceChart.__index = PlaceChart

local WIDTH, HEIGHT = 28, 15
-- The numbers.  A cartridge keeps where a Pokémon was met in a byte: these
-- leave there one between Emerald's last place and the first of its own
-- marks (253), which it reads as nowhere.
local FIRST, STEP, FREE = 1024, 256, { from = 214, count = 39 }
local THEME = "wood" -- of Emerald's sign

local function numberOf(index)
  local lap = math.floor((index - 1) / FREE.count)
  return FIRST + lap * STEP + FREE.from + (index - 1) % FREE.count
end

local function squaresOf(row)
  if row.under then return { row.under } end
  local out = {}
  for _, box in ipairs(row.at) do
    for y = box[2], box[2] + (box[4] or 1) - 1 do
      for x = box[1], box[1] + (box[3] or 1) - 1 do out[#out + 1] = { x, y } end
    end
  end
  return out
end

-- `region.map.places`: the list; `region.places`: its maps.
function PlaceChart.new(region)
  local self = setmetatable({ region = region, list = {}, byNumber = {}, maps = {}, ids = {} }, PlaceChart)
  for i, row in ipairs(region.map.places) do
    local place = setmetatable({ number = numberOf(i), squares = squaresOf(row) }, { __index = row })
    self.list[i], self.byNumber[place.number] = place, place
  end
  for _, map in ipairs(region.places) do self.maps[map.id] = map end
  return self
end

-- The place of a map: the one whose name for its maps is the longest that fits.
function PlaceChart:of(mapId)
  if self.ids[mapId] ~= nil then return self.ids[mapId] or nil end
  local prefix, best, length = self.region.mapPrefixes[1], false, 0
  for _, place in ipairs(self.list) do
    for _, start in ipairs(place.maps) do
      local full = prefix .. start
      if #full > length and mapId:sub(1, #full) == full then best, length = place, #full end
    end
  end
  self.ids[mapId] = best
  return best or nil
end

function PlaceChart:numberOf(mapId)
  local place = self:of(mapId)
  return place and place.number
end

-- The grid of the page and the one of what is under it, as those of
-- src/RegionMapPages.lua: rows and columns from 0.
function PlaceChart:grids()
  local over, under = {}, {}
  for y = 0, HEIGHT - 1 do over[y], under[y] = {}, {} end
  for _, place in ipairs(self.list) do
    local grid = place.under and under or over
    for _, square in ipairs(place.squares) do
      assert(square[1] < WIDTH and not grid[square[2]][square[1]], place.name .. " is on another place")
      grid[square[2]][square[1]] = place.number
    end
  end
  return over, under
end

-- The door of a map outside that leads to `to`.
local function doorTo(map, to)
  for _, door in ipairs(map.doors or {}) do
    if door.to == to then return door end
  end
end

-- Where Fly lands, by the number of the place.
function PlaceChart:landings()
  local out, prefix = {}, self.region.mapPrefixes[1]
  for _, place in ipairs(self.list) do
    for _, map in ipairs(place.town and self.region.places or {}) do
      local door = map.mapType ~= PlaceChart.INSIDE and doorTo(map, prefix .. place.town)
      if door then out[place.number] = { mapsec = place.number, map = map.id, x = door[1], y = door[2] + 1 } end
    end
  end
  return out
end

PlaceChart.INSIDE = 8 -- the kind of map of a house (constants/map_types.h)

-- Where in its place a map is: a house is where its door is.  Returns the map
-- outside and the cell there, or nil.
function PlaceChart:outside(mapId)
  local place = self:of(mapId)
  for _, map in ipairs(self.region.places) do
    if map.mapType ~= PlaceChart.INSIDE and self:of(map.id) == place then
      local door = doorTo(map, mapId)
      if door then return map.id, door[1], door[2] end
    end
  end
end

-- The square the player is in: a map outside is spread over the squares of
-- its place.  `size(mapId)` gives a map's width and height.
function PlaceChart:square(mapId, x, y, size)
  local place = self:of(mapId)
  if not place then return nil end
  local map = self.maps[mapId]
  if map and map.mapType == PlaceChart.INSIDE then mapId, x, y = self:outside(mapId) end
  if #place.squares == 1 or not mapId then return place.squares[1][1], place.squares[1][2] end
  local box = { left = WIDTH, top = HEIGHT, right = 0, bottom = 0 }
  for _, one in ipairs(place.squares) do
    box.left, box.right = math.min(box.left, one[1]), math.max(box.right, one[1])
    box.top, box.bottom = math.min(box.top, one[2]), math.max(box.bottom, one[2])
  end
  local width, height = size(mapId)
  local column = box.left + (x + 0.5) / width * (box.right - box.left + 1) - 0.5
  local row = box.top + (y + 0.5) / height * (box.bottom - box.top + 1) - 0.5
  local best, least
  for _, one in ipairs(place.squares) do
    local far = (one[1] - column) ^ 2 + (one[2] - row) ^ 2
    if not least or far < least then best, least = one, far end
  end
  return best[1], best[2]
end

-- As Emerald writes a place in its list.
local function entryOf(place)
  local square = place.squares[1]
  return { name = place.name, theme = THEME, x = square[1], y = square[2], width = 1, height = 1 }
end

-- What goes to another player has a byte for the place, and the engine would
-- write one of the marks for a number that is larger.
local function wrapTrades(protocol)
  local pack = protocol.packMon3
  function protocol.packMon3(mon)
    local out = pack(mon)
    local met = tonumber(mon.metLocation)
    if out and met and met >= FIRST then out.metLocation = met % STEP end
    return out
  end
end

-- The engine's lists of places know these too: for the sign, DEXNAV, the
-- summary and what a save says.
function PlaceChart:install(engine)
  local names, kit, entries = engine.Mapsec, engine.Kit, {}
  for number, place in pairs(self.byNumber) do entries[number] = entryOf(place) end
  local entry, theme, load, mapName = names.entry, names.theme, kit.loadLua, engine.MapScreen.mapName
  function names.entry(sec) return entries[tonumber(sec)] or entry(sec) end
  function names.theme(sec) return entries[tonumber(sec)] and THEME or theme(sec) end
  function engine.MapScreen.mapName(sec) return entries[sec] and entries[sec].name or mapName(sec) end
  function kit.loadLua(path)
    local out = load(path)
    if out and out.sections and tostring(path):find("region_map/map_sections.lua", 1, true) then
      for number, own in pairs(entries) do out.sections[number] = out.sections[number] or own end
    end
    return out
  end
  wrapTrades(engine.Protocol)
end

return PlaceChart
