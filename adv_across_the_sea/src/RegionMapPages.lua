-- The pages of a region's map, as Emerald's map screen reads them: what is
-- drawn, which place each square is and where Fly lands.  Everything comes
-- from the region's import; the places' names, which Emerald has too, are
-- the engine's.
local RegionMapPicture = require((...):gsub("[^.]+$", "") .. "RegionMapPicture")

local RegionMapPages = {}
RegionMapPages.__index = RegionMapPages

-- Where the region's grid goes in Emerald's: its squares count from
-- 0 and Emerald's cursor from (1, 2).
local HEIGHT = 15
local HOST_WIDTH = 28
RegionMapPages.X, RegionMapPages.Y = 2, 2

-- A region's number for "nothing here".
local NOTHING = 197
local ALWAYS = 0xFFFF -- the flag of a landmark that is always told

-- Emerald's lists that the region has nothing in.
local EMPTY = {
  "specialPlaces", "marineCaveMapSecIds", "multiNameFlyDestinations", "redOutlineFlyDestinations", "offMap",
  "aquaHideoutOld",
}

local function row(cells, nothing)
  local out = {}
  for x = 1, HOST_WIDTH do
    local id = cells[x - RegionMapPages.X]
    out[x] = id and id ~= NOTHING and id or nothing
  end
  return out
end

-- One of the region's grids with Emerald's numbering of rows and columns.
function RegionMapPages.grid(cells, nothing)
  local out = {}
  for y = 1, HEIGHT do out[y] = row(cells[y - 1], nothing) end
  return out
end

-- Every place of a grid: { sec, x, y, pos }, with the cursor's numbers;
-- `pos` counts the squares of one place, as Emerald does.
function RegionMapPages.cells(layout, nothing)
  local out, seen = {}, {}
  for y = 1, HEIGHT do
    for x = 1, HOST_WIDTH do
      local sec = layout[y][x]
      if sec ~= nothing then
        out[#out + 1] = { sec = sec, x = x, y = y - 1 + RegionMapPages.Y, pos = seen[sec] or 0 }
        seen[sec] = (seen[sec] or 0) + 1
      end
    end
  end
  return out
end

-- Emerald's manifest with the page's own drawing and squares.
local function manifest(host, layout, picture)
  local out, mapsecs = {}, {}
  for key, value in pairs(host) do out[key] = value end
  for name, id in pairs(host.mapsecs) do mapsecs[name] = id end
  -- Emerald's towns are the ones between these two: here, none.
  mapsecs.LITTLEROOT_TOWN, mapsecs.EVER_GRANDE_CITY = 1, 0
  for _, name in ipairs(EMPTY) do out[name] = {} end
  out.mapsecs, out.layout = mapsecs, layout
  out.layers = { map = { png = picture }, frame = host.layers.frame }
  return out
end

-- A page of `map`, a region's.  `source`: { over, under, picture }, the grid
-- of its places, the one of the caves in them and the name of its drawing.
function RegionMapPages.page(map, index, host, source)
  local nothing, words = host.mapsecs.NONE, map.region.map.pages[index]
  local layout = RegionMapPages.grid(source.over, nothing)
  return {
    region = map.region, map = map, index = index, picture = source.picture, name = words.name, opens = words.flag,
    manifest = manifest(host, layout, source.picture),
    cells = RegionMapPages.cells(layout, nothing),
    under = RegionMapPages.grid(source.under, nothing),
  }
end

local function newPage(self, index, host)
  local source = self.layouts[index - 1]
  local page = RegionMapPages.page(self, index, host,
    { over = source.map, under = source.dungeon, picture = self.region.id .. ".map:" .. index })
  page.drawing = source.name .. "_map.png"
  return page
end

-- `host` is Emerald's manifest.
function RegionMapPages.new(region, import, host)
  local self = setmetatable({
    region = region, import = import,
    layouts = import:table("region_map/layouts.lua"),
    geometry = import:table("region_map/section_geometry.lua"),
    landings = {},
  }, RegionMapPages)
  for _, place in pairs(import:table("region_map/fly_destinations.lua").fly_destinations) do
    self.landings[place.mapsec] = place
  end
  self.pages = {}
  for index in ipairs(region.map.pages) do self.pages[index] = newPage(self, index, host) end
  return self
end

-- The place inside another (a cave, a tower) at the cursor's square.
function RegionMapPages.inside(page, x, y)
  local line = page.under[y - RegionMapPages.Y + 1]
  local sec = line and line[x]
  return sec ~= page.manifest.mapsecs.NONE and sec or nil
end

-- What the PokeNav tells of each square: the places inside it that `seen`
-- knows, named "<region>.place:<number>".
function RegionMapPages.landmarks(page, seen)
  local out = {}
  for _, cell in ipairs(page.cells) do
    local sec = RegionMapPages.inside(page, cell.x, cell.y)
    if sec and seen(sec) then
      local name = page.region.id .. ".place:" .. sec
      out[#out + 1] = { mapSec = cell.sec, id = cell.pos, landmarks = { { flag = ALWAYS, name = name } } }
    end
  end
  table.sort(out, function(a, b)
    if a.mapSec ~= b.mapSec then return a.mapSec < b.mapSec end
    return a.id < b.id
  end)
  out[#out + 1] = { mapSec = page.manifest.mapsecs.NONE }
  return out
end

-- The page's drawing.  `isSecret(sec)`: a place that is not told yet, and is
-- covered with sea.
function RegionMapPages.image(page, isSecret)
  if page.paint then
    page.painted = page.painted or page.paint()
    return page.painted
  end
  local import, patches = page.map.import, {}
  for _, secret in ipairs(page.region.map.secrets) do
    if secret.page == page.index and isSecret(secret.sec) then
      patches[#patches + 1] = { data = import:pixels("region_map/" .. secret.cover), x = secret.x, y = secret.y }
    end
  end
  page.images = page.images or {}
  if not page.images[#patches] then
    page.images[#patches] = RegionMapPicture.compose(import:pixels("region_map/" .. page.drawing), patches)
  end
  return page.images[#patches]
end

return RegionMapPages
