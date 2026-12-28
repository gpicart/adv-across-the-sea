-- The boats of Olivine City's harbour, and its buoys: they go up and down with
-- the water, and it is broken where they end (src/HarbourThings.lua).
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local HarbourBoats = { FRAMES = 8 }

local INK, WHITE = Parts.INK, Parts.WHITE
local PAINT = { { 255, 255, 255 }, { 231, 231, 247 }, { 198, 206, 231 }, { 156, 165, 206 } }
local BLUE = { { 115, 173, 247 }, { 82, 140, 222 }, { 57, 107, 189 }, { 41, 66, 132 } }
local RED = { { 255, 148, 123 }, { 222, 82, 66 }, { 173, 49, 57 }, { 115, 41, 66 } }
local WOOD = { { 231, 189, 132 }, { 198, 148, 99 }, { 156, 107, 74 }, { 107, 74, 66 } }
local GLASS = { { 206, 239, 255 }, { 99, 173, 239 } }
local GOLD = { { 255, 239, 148 }, { 247, 206, 74 } }
local CANVAS = { { 255, 255, 247 }, { 247, 235, 214 }, { 222, 206, 189 } }
local FOAM, WET = { 206, 239, 255 }, { 49, 99, 181 }

local RISE = { [0] = 0, 0, 1, 1, 1, 1, 0, 0 } -- how much lower each picture has it

-- `boat`: { x, w, y, deep, bow, stern }: from `y` its side goes `deep` down,
-- its bow is `bow` higher and its stern `stern`.
local function sheer(boat, column)
  local share = column / (boat.w - 1)
  local back, front = math.max(0, 0.35 - share) / 0.35, math.max(0, share - 0.45) / 0.55
  return math.floor(boat.y - boat.stern * back ^ 2 - boat.bow * front ^ 2 + 0.5)
end

-- How far down its side goes at a column: the bow leans out over the water.
local function keel(boat, column)
  local left = boat.w - 1 - column
  local cut = math.max(0, 9 - left) * 1.3 + math.max(0, 3 - column) * 1.5
  return math.floor(boat.y + boat.deep - cut + 0.5)
end

local function hull(c, boat, tones, stripe)
  for column = 0, boat.w - 1 do
    local top, foot = sheer(boat, column), keel(boat, column)
    for line = top, foot do
      local tone = line < top + 2 and stripe[1] or line == top + 2 and stripe[3] or line > foot - 3 and RED[3]
        or line > foot - 5 and tones[4] or column > boat.w * 0.7 and tones[1] or tones[2]
      if line == top or line == foot or column == 0 or column == boat.w - 1 then tone = INK end
      c:dot(tone, boat.x + column, line)
    end
  end
end

-- The water around: its shade, and foam that comes and goes.
local function wash(c, boat, frame, rise)
  local y = boat.y + boat.deep - rise
  for column = -2, boat.w + 1 do c:box(WET, boat.x + column, y, 1, column > 3 and column < boat.w - 8 and 4 or 2) end
  for column = 1, boat.w - 6 do
    local at = (column + frame * 2) % 16
    if at < 7 then c:dot(FOAM, boat.x + column, y + 1 + (at < 2 and 1 or 0)) end
  end
end

local function pane(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(GLASS[2], x + 1, y + 1, w - 2, h - 2)
  c:box(GLASS[1], x + 1, y + 1, 2, h - 3)
end

-- The house of the fishing boat, over its stern.
local function wheelhouse(c)
  c:box(INK, 12, 24, 26, 20)
  c:box(PAINT[1], 13, 25, 18, 18)
  c:box(PAINT[3], 31, 25, 6, 18)
  c:box(INK, 9, 20, 32, 5)
  c:box(BLUE[1], 10, 21, 22, 2)
  c:box(BLUE[2], 32, 21, 8, 2)
  c:box(BLUE[4], 10, 23, 30, 1)
  pane(c, 15, 28, 7, 8)
  pane(c, 23, 28, 7, 8)
  c:box(INK, 32, 28, 4, 15)
  c:box(WOOD[2], 33, 29, 2, 14)
  c:box(INK, 14, 12, 6, 9)
  c:box(RED[2], 15, 13, 4, 7)
  c:box(WHITE, 15, 15, 4, 2)
  c:light("light", 16, 29, 13, 6)
end

local function line(c, tone, x1, y1, x2, y2)
  local steps = math.max(math.abs(x2 - x1), math.abs(y2 - y1))
  for i = 0, steps do c:dot(tone, x1 + (x2 - x1) * i / steps + 0.5, y1 + (y2 - y1) * i / steps + 0.5) end
end

-- Its mast, with a net that hangs to dry and small floats on it.
local function rigging(c)
  line(c, Parts.GRAY, 48, 4, 76, 34)
  line(c, Parts.GRAY, 48, 4, 24, 20)
  for column = 0, 17 do
    local deep = 14 + math.floor(math.sin(column / 17 * math.pi) * 9)
    for down = 0, deep do
      if (column + down) % 4 == 0 or (column - down) % 4 == 0 then c:dot(BLUE[4], 50 + column, 15 + down) end
    end
    if column % 5 == 0 then c:box(GOLD[2], 50 + column, 14 + deep, 2, 2) end
  end
  c:box(INK, 46, 3, 4, 42)
  c:box(WOOD[1], 47, 4, 1, 40)
  c:box(WOOD[3], 48, 4, 1, 40)
  c:box(INK, 47, 12, 22, 3)
  c:box(WOOD[2], 48, 13, 20, 1)
  c:box(RED[2], 50, 3, 7, 4)
  c:box(RED[1], 50, 3, 7, 1)
end

local function deckLoad(c)
  for i, x in ipairs({ 52, 60 }) do
    c:box(INK, x, 37, 8, 8)
    c:box(WOOD[1], x + 1, 38, 6, 2)
    c:box(WOOD[i + 1], x + 1, 41, 6, 3)
  end
end

local function bobbing(w, h, boat, draw)
  return function(_, frame)
    frame = frame or 0
    local rise = RISE[frame]
    return Picture.draw(w, h + rise, function(c)
      wash(c, boat, frame, rise)
      draw(c)
    end)
  end
end

local FISHER = { x = 2, w = 76, y = 43, deep = 16, bow = 9, stern = 2 }

HarbourBoats.fishing = bobbing(80, 63, FISHER, function(c)
  deckLoad(c)
  rigging(c)
  wheelhouse(c)
  hull(c, FISHER, PAINT, BLUE)
  for _, x in ipairs({ 16, 32, 48 }) do
    c:box(INK, x, 47, 5, 7)
    c:box(Parts.GRAY, x + 1, 49, 3, 3)
  end
end)

local YACHT = { x = 2, w = 44, y = 64, deep = 12, bow = 5, stern = 1 }

-- A sail from the top of its mast: how wide it is on a line.
local function sail(c, x, top, foot, wide, way)
  for y = top, foot do
    local share = (y - top) / (foot - top)
    local reach = math.floor(wide * share ^ 0.9 + 0.5)
    for column = 0, reach do
      local isSeam = math.floor(y - column * 0.4) % 14 == 0
      local tone = (column == reach or y == foot or column == 0) and INK or isSeam and CANVAS[3]
        or CANVAS[way > 0 and column < reach * 0.6 and 1 or way > 0 and 2 or 3]
      c:dot(tone, x + way * column, y)
    end
  end
end

HarbourBoats.sailing = bobbing(48, 80, YACHT, function(c)
  sail(c, 23, 6, 56, 18, 1)
  sail(c, 19, 12, 56, 14, -1)
  c:box(INK, 20, 1, 3, 62)
  c:box(WOOD[1], 21, 2, 1, 60)
  c:box(RED[2], 23, 1, 6, 3)
  c:box(INK, 8, 57, 24, 7)
  c:box(WOOD[1], 9, 58, 22, 2)
  c:box(WOOD[2], 9, 60, 22, 4)
  hull(c, YACHT, WOOD, PAINT)
end)

local ROWBOAT = { x = 1, w = 30, y = 12, deep = 9, bow = 3, stern = 2 }

HarbourBoats.rowing = bobbing(32, 24, ROWBOAT, function(c)
  c:box(INK, 6, 8, 20, 5)
  c:box(WOOD[4], 7, 9, 18, 3)
  c:box(WOOD[1], 12, 9, 4, 3)
  c:box(WOOD[1], 20, 9, 3, 3)
  hull(c, ROWBOAT, WOOD, RED)
  line(c, INK, 8, 6, 20, 17)
  line(c, WOOD[1], 9, 6, 21, 17)
end)

local FLOAT = { x = 2, w = 12, y = 18, deep = 6, bow = 0, stern = 0 }

HarbourBoats.buoy = bobbing(16, 27, FLOAT, function(c)
  c:box(INK, 6, 3, 4, 6)
  c:box(GOLD[2], 7, 4, 2, 4)
  c:box(GOLD[1], 7, 4, 1, 2)
  c:light("small", 7, 4, 2, 4)
  for y = 9, 18 do
    local half = 2 + math.floor((y - 9) / 3)
    c:box(INK, 8 - half - 1, y, half * 2 + 2, 1)
    c:box(y > 12 and y < 16 and PAINT[1] or RED[2], 8 - half, y, half * 2, 1)
    c:box(y > 12 and y < 16 and PAINT[3] or RED[3], 8 + half - 2, y, 2, 1)
  end
  c:box(INK, 2, 19, 12, 5)
  c:box(RED[2], 3, 20, 10, 3)
  c:box(RED[1], 3, 20, 5, 1)
end)

return HarbourBoats
