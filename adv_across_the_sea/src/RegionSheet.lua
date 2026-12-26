-- A page of the map ready to be drawn in the POKéPAD's look: its ground, as
-- one picture, and which drawing goes on which square.  Each is made the
-- first time it is opened, and kept.
local folder = (...):gsub("[^.]+$", "")
local MapLand = require(folder .. "MapLand")
local MapMarks = require(folder .. "MapMarks")
local MapPainting = require(folder .. "MapPainting")
local MapRoads = require(folder .. "MapRoads")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local RegionSheet = {}
RegionSheet.__index = RegionSheet

local W, H, SQUARE = MapLand.WIDTH, MapLand.HEIGHT, MapLand.SQUARE
local COLUMNS, ROWS = W / SQUARE, H / SQUARE
local HOST = "hoenn"
-- Where the land is in the picture of Emerald's screen.
local LEFT, TOP = 8, 16
-- Where a game's picture tells land from sea wrong: a pier that is a route,
-- and two routes by sea with sand.
local SEAS = { kanto = { [112] = false, [120] = true, [121] = true } }
local FOREST = "FOREST"
local BUILT = { "TOWER", "WAREHOUSE", "POWER PLANT", "UNDERGROUND" } -- what is inside a square, and is no cave

-- `engine`: main.lua's; `isSecret(page, sec)`: a place that is not told yet.
function RegionSheet.new(engine, isSecret)
  return setmetatable({ engine = engine, isSecret = isSecret, pictures = {}, dull = {} }, RegionSheet)
end

local function regionOf(page) return page.region and page.region.id or HOST end

local function nameOf(self, page, sec)
  local place = page.chart and page.chart.byNumber[sec]
  return place and place.name or self.engine.MapScreen.mapName(sec)
end

-- The drawing of a place, and whether it is a city's.
local function markOf(self, page, sec, inside)
  local region = regionOf(page)
  local cities = MapMarks.CITIES[region] or {}
  local city = cities[sec] or page.chart and cities[nameOf(self, page, sec)]
  if city then return city, true end
  if page.map and page.map.landings[sec] then return MapMarks.CENTER, true end
  local name = nameOf(self, page, inside or sec)
  if name:find(FOREST, 1, true) then return MapMarks.FOREST end
  for _, word in ipairs(inside and BUILT or {}) do
    if name:find(word) then return nil end
  end
  return inside and MapMarks.CAVE or nil
end

-- By row * 28 + column: { sec, inside, mark, isCity, isMarked }.
function RegionSheet:squares(page, manifest)
  local out, nothing = {}, manifest.mapsecs.NONE
  for i = 0, COLUMNS * ROWS - 1 do
    local x, y = i % COLUMNS, math.floor(i / COLUMNS)
    local sec = manifest.layout[y + 1][x + 1]
    if sec ~= nothing and not (page.region and self.isSecret(page, sec)) then
      local inside = page.under and page.under[y + 1][x + 1]
      local mark, isCity = markOf(self, page, sec, inside ~= nothing and inside or nil)
      out[i] = { sec = sec, mark = mark, isCity = isCity, isMarked = mark ~= nil }
    end
  end
  return out
end

-- A picture of the engine's, a pixel at a time, as one number.
local function reader(image)
  local canvas = love.graphics.newCanvas(W, H)
  love.graphics.push("all")
  love.graphics.reset()
  love.graphics.setCanvas(canvas)
  love.graphics.draw(image, -LEFT, -TOP)
  love.graphics.pop()
  local data = canvas:newImageData()
  return function(x, y)
    local r, g, b = data:getPixel(x, y)
    return math.floor(r * 255 + 0.5) * 65536 + math.floor(g * 255 + 0.5) * 256 + math.floor(b * 255 + 0.5)
  end
end

local function townsOf(squares)
  local out = {}
  for i, square in pairs(squares) do
    if square.isCity then out[#out + 1] = { i % COLUMNS, math.floor(i / COLUMNS) } end
  end
  return out
end

-- Returns the heights, and says which squares are sea.
function RegionSheet:survey(page, manifest, squares)
  if page.land then
    for _, square in pairs(squares) do square.isSea = page.chart.byNumber[square.sec].sea end
    return page.land()
  end
  local at = reader(self.engine.Kit.image(manifest.layers.map.png or manifest.layers.map))
  local told = SEAS[regionOf(page)] or {}
  for i, square in pairs(squares) do
    square.isSea = told[square.sec]
    if square.isSea == nil and not square.isCity then
      square.isSea = MapLand.isWet(at, i % COLUMNS, math.floor(i / COLUMNS))
    end
  end
  return MapLand.read(at, townsOf(squares))
end

local function imageOf(pixels)
  local data = love.image.newImageData(W, H)
  local colors = {}
  data:mapPixel(function(x, y)
    local hex = pixels[y * W + x]
    colors[hex] = colors[hex] or PassPainter.color(hex)
    return unpack(colors[hex])
  end)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

-- The drawings of the page: { sec, mark, isCity, x, y }, one for all the
-- squares of a city, and none out of the page.
local function marksOf(squares)
  local out, byCity = {}, {}
  for i = 0, COLUMNS * ROWS - 1 do
    local square = squares[i]
    if square and square.mark then
      local one = square.isCity and byCity[square.sec]
      if not one then
        one = { sec = square.sec, mark = square.mark, isCity = square.isCity, x = 0, y = 0, count = 0 }
        out[#out + 1] = one
        if square.isCity then byCity[square.sec] = one end
      end
      one.x, one.y, one.count = one.x + i % COLUMNS, one.y + math.floor(i / COLUMNS), one.count + 1
    end
  end
  for _, one in ipairs(out) do
    local shape = one.mark
    local x = math.floor((one.x / one.count + 0.5) * SQUARE + 0.5) + shape.x
    local y = math.floor((one.y / one.count + 0.5) * SQUARE + 0.5) + shape.y
    one.x = math.max(0, math.min(W - #shape.rows[1], x))
    one.y = math.max(0, math.min(H - #shape.rows, y))
  end
  -- The caves first: a city is in front of them.
  table.sort(out, function(a, b)
    if (a.isCity or false) ~= (b.isCity or false) then return not a.isCity end
    return a.y < b.y or a.y == b.y and a.x < b.x
  end)
  return out
end
RegionSheet.marksOf = marksOf

-- `manifest`: what the engine reads while the page is open.  With colours
-- that are not known, the ground is the game's own picture.
function RegionSheet:make(page, manifest)
  local squares = self:squares(page, manifest)
  local land = self:survey(page, manifest, squares)
  local out = { marks = marksOf(squares) }
  if land then
    out.ground = imageOf(MapPainting.paint(land, squares, MapRoads.RULES[regionOf(page)]))
    out.part = love.graphics.newQuad(0, 0, W, H, W, H)
  else
    out.ground = self.engine.Kit.image(manifest.layers.map.png or manifest.layers.map)
    out.part = love.graphics.newQuad(LEFT, TOP, W, H, out.ground:getDimensions())
  end
  return out
end

-- The page as it is now: a secret place makes it another when it is told.
function RegionSheet:of(page, manifest)
  local hidden = 0
  for _, secret in ipairs(page.region and page.region.map.secrets or {}) do
    if self.isSecret(page, secret.sec) then hidden = hidden + 1 end
  end
  page.sheets = page.sheets or {}
  page.sheets[hidden] = page.sheets[hidden] or self:make(page, manifest)
  return page.sheets[hidden]
end

function RegionSheet:drawMark(one, x, y, isDull)
  local kept = isDull and self.dull or self.pictures
  kept[one] = kept[one] or PadPainter.picture(isDull and MapMarks.dull(one) or one)
  love.graphics.draw(kept[one], x, y)
end

return RegionSheet
