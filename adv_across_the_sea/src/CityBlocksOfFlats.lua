-- The tall buildings of a big city, as src/CityThings.lua has them: a tower of
-- offices, blocks of flats and a house with a terrace on top.  They stand close
-- together, one before another, so of many only the upper part is seen
-- (`behind`).  The ground floor is the door's: no window comes near it.
local folder = (...):gsub("[^.]+$", "")
local CityParts = require(folder .. "CityParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local Flats = {}

local INK, DUSK, WHITE = Parts.INK, Parts.DUSK, Parts.WHITE
local PATTERNS = CityParts.PATTERNS
local PALE = { { 239, 239, 247 }, { 206, 206, 222 }, { 173, 173, 198 }, { 132, 132, 165 } }
local STEEL = { { 206, 222, 239 }, { 156, 181, 214 }, { 132, 156, 198 }, { 82, 99, 148 } }
local CREAM = { { 255, 247, 206 }, { 247, 222, 156 }, { 231, 198, 123 }, { 173, 140, 82 } }
local SAND = { { 239, 231, 206 }, { 214, 206, 173 }, { 181, 173, 140 }, { 140, 132, 107 } }
local BRICK = { { 222, 148, 123 }, { 198, 115, 99 }, { 173, 90, 82 }, { 123, 57, 74 } }
local WOOD = { { 222, 173, 123 }, { 189, 132, 90 }, { 165, 107, 74 }, { 107, 66, 58 } }
local SLATE = { { 156, 165, 206 }, { 115, 123, 165 }, { 99, 107, 148 }, { 66, 74, 115 } }
local TEAL = { { 156, 231, 222 }, { 82, 189, 189 }, { 49, 140, 156 }, { 41, 99, 123 } }
local GLASS = { { 206, 239, 255 }, { 140, 206, 247 }, { 90, 165, 230 }, { 58, 115, 189 } }
local RED = { { 255, 165, 132 }, { 231, 90, 74 }, { 181, 49, 58 } }
local OAK = { { 214, 173, 132 }, { 173, 123, 82 }, { 123, 82, 66 } }

-- A line of glass from post to post, and the slab under it.
local function ribbon(c, x, y, w)
  c:box(INK, x, y, w, 9)
  c:box(GLASS[4], x, y + 1, w, 2)
  c:box(GLASS[3], x, y + 3, w, 2)
  c:box(GLASS[2], x, y + 5, w, 3)
  for column = 0, w - 1, 9 do
    for line = 0, column < w - 1 and 5 or -1 do
      c:dot(line < 2 and GLASS[2] or GLASS[1], x + column + 7 - line, y + 2 + line)
    end
    c:box(INK, x + column, y, 1, 9)
  end
  c:box(INK, x + w - 1, y, 1, 9)
  c:box(WHITE, x, y + 9, w, 1)
  c:light("wall", x + 1, y + 1, w - 2, 7)
end

-- Offices: floor over floor of glass, the ground floor for the way in.
function Flats.offices()
  local wall = { x = 2, y = 45, w = 74, h = 65, tones = STEEL, pattern = PATTERNS.sheets, foot = SLATE }
  return Picture.draw(80, 112, function(c)
    CityParts.wall(c, wall)
    CityParts.eaves(c, wall)
    for floor = 0, 2 do ribbon(c, 11, 50 + floor * 12, 55) end
    CityParts.belt(c, wall, 86)
    CityParts.porch(c, PALE, 31, 93, 16, 109)
    CityParts.glassDoor(c, 31, 93, 16)
    CityParts.canopy(c, RED, 25, 87, 28)
    for _, x in ipairs({ 11, 55 }) do CityParts.window(c, x, 91, 11, 9) end
    CityParts.rooftop(c, { w = 79, deep = 45, rim = STEEL, floor = PALE, tile = 9 })
    CityParts.machine(c, 12, 11)
    CityParts.machine(c, 44, 11)
  end)
end

-- A balcony before a window at `x, y`.
local function balcony(c, x, y)
  c:box(INK, x - 2, y + 6, 16, 8)
  c:box(WHITE, x - 1, y + 7, 14, 1)
  c:box(DUSK, x - 1, y + 8, 14, 5)
  for column = x - 1, x + 12, 3 do c:box(PALE[1], column, y + 8, 2, 4) end
  c:box(PALE[3], x - 1, y + 12, 14, 1)
end

-- Flats of brick, a balcony at every other window.
function Flats.brick()
  local wall = { x = 2, y = 39, w = 58, h = 71, tones = BRICK, pattern = PATTERNS.bricks, foot = SAND }
  return Picture.draw(64, 112, function(c)
    CityParts.wall(c, wall)
    CityParts.eaves(c, wall)
    for floor = 0, 2 do
      for i, x in ipairs({ 9, 25, 41 }) do
        CityParts.window(c, x, 44 + floor * 15, 12, 9)
        if (i + floor) % 2 == 0 then balcony(c, x, 44 + floor * 15) end
      end
    end
    CityParts.belt(c, wall, 88)
    CityParts.porch(c, SAND, 23, 93, 16, 109)
    CityParts.woodDoor(c, OAK, 23, 93, 16)
    CityParts.window(c, 8, 93, 9, 8)
    CityParts.window(c, 45, 93, 9, 8)
    CityParts.rooftop(c, { w = 63, deep = 39, rim = SAND, floor = PALE })
    CityParts.machine(c, 36, 9)
  end)
end

-- A narrow block of pale flats, its last floor only for the door.
local function slim(H)
  local wall = { x = 2, y = 37, w = 42, h = H - 39, tones = CREAM, pattern = PATTERNS.dots, foot = BRICK }
  return Picture.draw(48, H, function(c)
    CityParts.wall(c, wall)
    CityParts.eaves(c, wall)
    for line = 42, H - 38, 15 do
      CityParts.window(c, 9, line, 11, 9)
      CityParts.window(c, 26, line, 11, 9)
    end
    CityParts.belt(c, wall, H - 25)
    CityParts.porch(c, CREAM, 15, H - 19, 16, H - 3)
    CityParts.woodDoor(c, OAK, 15, H - 19, 16)
    CityParts.rooftop(c, { w = 47, deep = 37, rim = BRICK, floor = SAND })
    CityParts.machine(c, 21, 8)
  end)
end

function Flats.slim() return slim(128) end
function Flats.slimLow() return slim(80) end

-- Flats behind a dark front, three storeys over the door's.
function Flats.wide()
  local wall = { x = 2, y = 45, w = 74, h = 49, tones = SLATE, pattern = PATTERNS.dots, foot = STEEL }
  return Picture.draw(80, 96, function(c)
    CityParts.wall(c, wall)
    CityParts.eaves(c, wall)
    for _, x in ipairs({ 10, 24, 41, 55 }) do CityParts.window(c, x, 51, 12, 9) end
    CityParts.belt(c, wall, 66)
    for _, x in ipairs({ 10, 55 }) do CityParts.window(c, x, 74, 12, 9) end
    CityParts.porch(c, PALE, 31, 76, 16, 93)
    CityParts.woodDoor(c, OAK, 31, 76, 17)
    CityParts.rooftop(c, { w = 79, deep = 46, rim = TEAL, floor = CREAM })
    CityParts.machine(c, 52, 14)
  end)
end

-- A chair and a table are too much for a terrace this small: two boxes with
-- plants, and the way down.
function Flats.terrace()
  local wall = { x = 2, y = 41, w = 58, h = 37, tones = WOOD, pattern = PATTERNS.boards, foot = SAND }
  return Picture.draw(64, 80, function(c)
    CityParts.wall(c, wall)
    CityParts.eaves(c, wall)
    CityParts.window(c, 34, 52, 19, 11, 2)
    CityParts.porch(c, CREAM, 12, 59, 16, 77)
    CityParts.woodDoor(c, TEAL, 12, 59, 18)
    CityParts.canopy(c, TEAL, 8, 50, 24)
    CityParts.rooftop(c, { w = 63, deep = 41, rim = WOOD, floor = CREAM })
    CityParts.stairHead(c, SAND, 36, 7)
    CityParts.planter(c, BRICK, 8, 17, 20)
  end)
end

-- What is seen of a building with another one right before it: its first
-- `cells` rows, of the last one only `lines` where the other begins lower.
function Flats.behind(draw, cells, lines)
  return function(...)
    local whole = draw(...)
    local high = (cells - 1) * 16 + (lines or 16)
    local pixels, last = {}, whole.width * high
    for at, color in pairs(whole.pixels) do
      if at < last then pixels[at] = color end
    end
    local lights = {}
    for _, light in ipairs(whole.lights or {}) do
      if light.y + light.h <= high then lights[#lights + 1] = light end
    end
    return { width = whole.width, height = cells * 16, pixels = pixels, lights = lights }
  end
end

return Flats
