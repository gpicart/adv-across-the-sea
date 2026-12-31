-- What is seen from the inside of Olivine City's lighthouse: the sea, whose
-- horizon is lower the higher one is, with the sun that glitters on it, and at
-- the top nothing but glass.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "LighthouseTones")

local LighthouseWindows = { FRAMES = 8 }

local CELL = 16
local INK, WHITE, LIME, SKY, SEA = T.INK, T.WHITE, T.LIME, T.SKY, T.SEA
local HORIZON = { 12, 14, 15, 17, 18, 21 } -- the line, by floor

local function cloud(c, x, y, w)
  c:box(WHITE, x + 2, y - 1, w - 6, 1)
  c:box(WHITE, x + 1, y, w - 2, 1)
  c:box(SKY[4], x, y + 1, w, 1)
end

local function gull(c, x, y)
  for column = 0, 4 do c:dot(WHITE, x + column, y - column % 2) end
end

-- The view, from line `top` to `foot`.
local function view(c, x, w, top, foot, horizon, frame)
  for y = top, foot do
    local tone = SKY[math.max(1, math.min(4, 1 + math.floor((y - top) / (horizon - top) * 4)))]
    if y >= horizon then tone = SEA[y == horizon and 1 or 2] end
    c:box(tone, x, y, w, 1)
  end
  for y = horizon + 1, foot do
    for column = x, x + w - 1 do
      local isWave = (column + y * 5) % 11 < 3 and y % 2 == 0
      local isGlint = c.chance(column, y, 4) > 0.88 and (math.floor(c.chance(column, y, 7) * 8) + frame) % 8 < 3
      if isGlint then c:dot(SEA[3], column, y) elseif isWave then c:dot(SEA[1], column, y) end
    end
  end
end

-- How far the round top of the window lets one see at a line, from its middle.
local function halfAt(line, half)
  local up = half - line
  return up > 0 and math.floor(math.sqrt(half * half - up * up) + 0.5) or half
end

local HALF, HEAD = 9, 4 -- of the arch, and its first line

local function arch(c)
  for line = 0, 20 do
    local half = halfAt(line + 1, HALF + 2)
    c:box(INK, CELL - half - 1, HEAD - 2 + line, half * 2 + 2, 1)
    c:box(line < 9 and LIME[4] or LIME[1], CELL - half, HEAD - 2 + line, half * 2, 1)
  end
end

-- One on floor `number`, two cells wide.
local function window(number, frame)
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    arch(c)
    local seen = Picture.draw(CELL * 2, CELL * 2, function(d)
      view(d, 0, CELL * 2, HEAD, 22, HORIZON[number], frame)
      if number > 1 then cloud(d, 8 + number * 5 % 9, 8 + number % 2 * 2, 11) end
      if number % 2 == 0 then gull(d, 19, 13) end
    end)
    for line = 1, 17 do
      local half = halfAt(line, HALF)
      for x = CELL - half, CELL + half - 1 do
        c:dot({ Picture.rgb(seen.pixels[(HEAD + line - 1) * CELL * 2 + x]) }, x, HEAD + line - 1)
      end
    end
    c:box(INK, CELL - HALF - 1, HEAD + 17, HALF * 2 + 2, 1)
    c:box(LIME[1], CELL - 1, HEAD, 2, 17)
    c:box(LIME[1], CELL - HALF, 13, HALF * 2, 1)
    c:box(LIME[4], CELL - HALF, 14, HALF * 2, 1)
    c:box(INK, 3, 22, 26, 5)
    c:box(LIME[1], 4, 23, 24, 2)
    c:box(LIME[4], 4, 25, 24, 1)
  end)
end

-- All of the wall of the top, `cells` wide: panes between posts, the rail of
-- the gallery behind them.
local function gallery(cells, frame)
  local w = cells * CELL
  return Picture.draw(w, CELL * 2, function(c)
    c:box(INK, 0, 4, w, 23)
    view(c, 0, w, 6, 24, HORIZON[6], frame)
    for i = 0, math.floor(cells / 3) do cloud(c, 5 + i * 47, 9 + i * 5 % 6, 15 + i % 2 * 6) end
    gull(c, 36, 15)
    gull(c, 43, 12)
    gull(c, 131, 14)
    c:box(LIME[4], 0, 18, w, 1)
    for x = 5, w - 1, 6 do c:box(LIME[4], x, 19, 1, 5) end
    for x = 0, w, CELL * 2 do
      c:box(INK, x - 3, 5, 6, 20)
      c:box(LIME[1], x - 2, 5, 3, 20)
      c:box(LIME[4], x + 1, 5, 1, 20)
    end
    c:box(LIME[1], 0, 5, w, 1)
    c:box(INK, 0, 24, w, 1)
    c:box(LIME[1], 0, 25, w, 1)
    c:box(LIME[4], 0, 26, w, 1)
    c:box(INK, 0, 27, w, 1)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function LighthouseWindows.add(pieces)
  for number = 1, 5 do
    pieces["seaWindow" .. number] = { draw = function(frame) return window(number, frame or 0) end, high = 2,
      frames = LighthouseWindows.FRAMES }
  end
  pieces.lanternGlass = { draw = function(frame) return gallery(12, frame or 0) end, high = 2,
    frames = LighthouseWindows.FRAMES }
  return pieces
end

return LighthouseWindows
