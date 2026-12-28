-- The tall buildings of a big city, as src/CityThings.lua has them: a tower of
-- offices, two blocks of flats and a house with a terrace on top.  They stand
-- close together, one before another, so of many only the upper part is seen
-- (`behind`).
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local Flats = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local SHEET = { { 239, 239, 247 }, { 206, 206, 222 }, { 173, 173, 198 }, { 132, 132, 165 } }
local STEEL = { { 206, 222, 239 }, { 156, 181, 214 }, { 115, 140, 181 }, { 82, 99, 148 } }
local CREAM = { { 255, 247, 206 }, { 247, 222, 156 }, { 222, 189, 115 }, { 173, 140, 82 } }
local BRICK = { { 222, 148, 123 }, { 198, 115, 99 }, { 165, 82, 82 }, { 123, 57, 74 } }
local WOOD = { { 222, 173, 123 }, { 189, 132, 90 }, { 148, 99, 74 }, { 107, 66, 58 } }
local GLASS = { { 206, 239, 255 }, { 140, 206, 247 }, { 90, 165, 230 }, { 58, 115, 189 } }
local RED = { 231, 90, 74 }

local function pane(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(GLASS[2], x + 1, y + 1, w - 2, h - 2)
  c:box(GLASS[3], x + 1, y + 1, w - 2, 1)
  c:box(GLASS[1], x + 2, y + 2, 2, h - 4)
  c:light("light", x + 1, y + 1, w - 2, h - 2)
end

-- The water tank or the machines on a rooftop, with their shadow.
local function machine(c, x, y, w, shade)
  c:box(shade, x + 2, y + 15, w, 3)
  c:box(shade, x + w, y + 3, 3, 14)
  c:box(INK, x, y, w, 16)
  c:box(SHEET[1], x + 1, y + 1, w - 2, 7)
  c:box(SHEET[2], x + 3, y + 3, w - 6, 3)
  c:box(SHEET[4], x + 1, y + 8, w - 2, 7)
  for column = x + 3, x + w - 4, 3 do c:box(INK, column, y + 9, 1, 5) end
end

-- A flat top seen from above: { w, deep, rim = <its low wall>, floor = <tones> },
-- the rim's front one storey's edge over the wall below.
local function rooftop(c, roof)
  local w, deep, rim, floor = roof.w, roof.deep, roof.rim, roof.floor
  c:box(INK, 0, 0, w, deep)
  c:box(rim[2], 1, 1, w - 2, deep - 2)
  c:box(rim[1], 1, 1, w - 2, 2)
  c:box(rim[1], 1, 1, 2, deep - 8)
  c:box(rim[1], 1, deep - 9, w - 2, 1)
  c:box(rim[3], 1, deep - 6, w - 2, 3)
  c:box(rim[4], 1, deep - 3, w - 2, 2)
  c:box(INK, 5, 5, w - 10, deep - 15)
  c:box(floor[2], 6, 6, w - 12, deep - 17)
  for line = 13, deep - 14, 6 do c:box(floor[3], 6, line, w - 12, 1) end
  for column = 14, w - 9, 9 do c:box(floor[3], column, 6, 1, deep - 17) end
  c:box(floor[4], 6, 6, w - 12, 3)
  c:box(floor[4], w - 9, 6, 3, deep - 17)
end

-- A wall from `y` down, lit on the left, under a rooftop as wide as `w`.
local function body(c, tones, y, w, h)
  c:box(INK, 2, y, w - 5, h)
  c:box(tones[2], 3, y, w - 7, h - 1)
  c:box(tones[1], 3, y, 3, h - 1)
  c:box(tones[3], w - 11, y, 7, h - 1)
  c:box(tones[4], 3, y, w - 7, 3)
  c:box(tones[4], 3, y + h - 6, w - 7, 5)
  c:box(GRAY, w - 3, y + 5, 2, h - 4)
  c:box(GRAY, 4, y + h, w - 5, 1)
end

-- Offices: floor over floor of glass, posts between them.
local function offices(H)
  local W, TOP = 79, 45
  return Picture.draw(80, H, function(c)
    body(c, STEEL, TOP, W, H - TOP - 2)
    for line = TOP + 6, H - 28, 11 do
      c:box(INK, 8, line, 58, 8)
      c:box(GLASS[3], 9, line + 1, 56, 6)
      c:box(GLASS[4], 9, line + 1, 56, 1)
      c:box(GLASS[2], 9, line + 4, 56, 3)
      for column = 17, 57, 8 do c:box(INK, column, line, 1, 8) end
      for column = 11, 59, 16 do c:box(GLASS[1], column, line + 3, 2, 3) end
      c:box(STEEL[1], 8, line + 8, 58, 1)
      c:light("wall", 9, line + 1, 56, 6)
    end
    pane(c, 27, H - 20, 21, 17)
    c:box(INK, 37, H - 20, 1, 17)
    c:box(RED, 24, H - 23, 27, 3)
    rooftop(c, { w = W, deep = TOP, rim = STEEL, floor = SHEET })
    machine(c, 12, 10, 21, STEEL[2])
    machine(c, 46, 14, 17, STEEL[2])
  end)
end

function Flats.offices() return offices(112) end

local function bricks(c, x, y, w, h)
  for line = 0, h - 1, 3 do
    c:box(BRICK[3], x, y + line, w, 1)
    for column = line % 2 * 3, w - 1, 6 do c:box(BRICK[3], x + column, y + line, 1, 3) end
  end
end

-- Flats of brick, a balcony at every other window.
function Flats.brick()
  local W, TOP, H = 63, 39, 112
  return Picture.draw(64, H, function(c)
    body(c, BRICK, TOP, W, H - TOP - 2)
    bricks(c, 6, TOP + 4, 46, H - TOP - 12)
    for floor = 0, 3 do
      local line = TOP + 6 + floor * 15
      for i, x in ipairs({ 8, 24, 40 }) do
        if floor < 3 or i ~= 2 then pane(c, x, line, 12, 9) end
        if floor < 3 and (i + floor) % 2 == 0 then
          c:box(INK, x - 1, line + 6, 14, 6)
          c:box(WHITE, x, line + 7, 12, 1)
          for column = x, x + 11, 2 do c:box(SHEET[2], column, line + 8, 1, 3) end
        else
          c:box(CREAM[2], x, line + 9, 12, 1)
        end
      end
    end
    c:box(INK, 23, H - 20, 14, 17)
    c:box(WOOD[2], 24, H - 19, 12, 16)
    c:box(WOOD[1], 24, H - 19, 12, 1)
    c:box(WOOD[4], 30, H - 19, 1, 16)
    rooftop(c, { w = W, deep = TOP, rim = CREAM, floor = SHEET })
    machine(c, 34, 9, 17, SHEET[4])
  end)
end

-- A narrow block of pale flats.
local function slim(H)
  local W, TOP = 47, 37
  return Picture.draw(48, H, function(c)
    body(c, CREAM, TOP, W, H - TOP - 2)
    for line = TOP + 6, H - 24, 12 do
      pane(c, 8, line, 11, 8)
      pane(c, 23, line, 11, 8)
      c:box(CREAM[4], 6, line + 9, 30, 1)
    end
    c:box(INK, 14, H - 19, 15, 16)
    c:box(GLASS[2], 15, H - 18, 13, 15)
    c:box(GLASS[1], 16, H - 18, 2, 12)
    c:box(INK, 21, H - 18, 1, 15)
    rooftop(c, { w = W, deep = TOP, rim = BRICK, floor = CREAM })
    machine(c, 21, 8, 15, CREAM[4])
  end)
end

function Flats.slim() return slim(128) end
function Flats.slimLow() return slim(80) end

-- A timber house with a terrace for a roof.
function Flats.terrace()
  local W, TOP, H = 63, 41, 80
  return Picture.draw(64, H, function(c)
    body(c, WOOD, TOP, W, H - TOP - 2)
    for line = TOP + 6, H - 10, 4 do c:box(WOOD[3], 6, line, 46, 1) end
    pane(c, 35, TOP + 14, 16, 11)
    c:box(INK, 11, TOP + 12, 15, 25)
    c:box(CREAM[4], 12, TOP + 13, 13, 23)
    c:box(CREAM[3], 12, TOP + 13, 13, 1)
    c:box(CREAM[3], 14, TOP + 16, 9, 6)
    c:box(INK, 22, TOP + 25, 2, 3)
    rooftop(c, { w = W, deep = TOP, rim = WOOD, floor = CREAM })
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
