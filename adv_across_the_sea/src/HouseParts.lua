-- The pieces Johto's houses are drawn with, on a canvas of src/Pixels.lua, by
-- the habits of the towns around them: flat colours, a dark blue outline that
-- turns grey in the light, and the light from the left.  Tones go from the
-- light to the shade.
local HouseParts = {}

local INK, GRAY, DUSK, WHITE = { 66, 74, 107 }, { 123, 123, 132 }, { 90, 90, 115 }, { 247, 247, 255 }
local SKY = { { 99, 165, 222 }, { 115, 189, 247 }, { 156, 214, 255 } }
local SILL = { 206, 181, 107 }
local PANE = { { 99, 156, 239 }, { 156, 206, 247 } }

HouseParts.INK, HouseParts.GRAY, HouseParts.DUSK, HouseParts.WHITE = INK, GRAY, DUSK, WHITE

local function round(value) return math.floor(value + 0.5) end

-- A window of `panes` side by side, each `w` wide.
function HouseParts.window(c, x, y, panes, w, h)
  c:box(INK, x, y, panes * (w + 2) + 1, h)
  c:box(WHITE, x, y + h, panes * (w + 2) + 1, 1)
  for pane = 0, panes - 1 do
    local wide = pane == panes - 1 and w + 1 or w
    for line = 0, h - 3 do
      local tone = line == h - 3 and SILL or SKY[math.min(3, math.floor(line * 3 / (h - 3)) + 1)]
      c:box(tone, x + 1 + pane * (w + 2), y + 1 + line, wide, 1)
    end
  end
  c:light("light", x + 1, y + 1, panes * (w + 2) - 1, h - 3)
end

-- A door of a cell; `glass`: with a window in it.
function HouseParts.door(c, tones, x, y, h, glass)
  c:box(INK, x, y, 16, h)
  c:box(tones[2], x + 1, y + 1, 14, h - 2)
  c:box(GRAY, x + 1, y + 1, 14, 1)
  c:box(tones[3], x + 1, y + h - 5, 14, 4)
  c:box(tones[1], x + 13, y + 3, 2, 5)
  if glass then
    c:box(DUSK, x + 2, y + 2, 12, 7)
    c:box(PANE[1], x + 3, y + 3, 10, 3)
    c:box(PANE[2], x + 3, y + 6, 10, 2)
  else
    c:box(tones[3], x + 5, y + 2, 1, h - 3)
    c:box(tones[3], x + 10, y + 2, 1, h - 3)
  end
  c:box(WHITE, x + 1, y + h - 6, 2, 3)
  c:box(DUSK, x + 3, y + h - 5, 1, 2)
  c:door("swing", x + 1, y + 1, 14, h - 2)
end

-- A roof whose ridge comes towards us: a flat middle, `flat` wide, and two
-- sides that go down `high` pixels.  It is { w, flat, high, deep, seam, lines };
-- `lines`: boards that lie across the middle.
function HouseParts.edge(roof, column)
  local side = (roof.w - roof.flat) / 2
  local away = math.max(0, side - column, column - (roof.w - 1 - side))
  return round(roof.high * away / side)
end

local function sideTone(tones, left, away, seam)
  if away % seam == 0 or not left and away <= 1 then return tones[left and 2 or 4] end
  return tones[left and 1 or 3]
end

local function middleTone(roof, tones, column, line)
  if not roof.lines then return column == roof.flat / 2 and tones[1] or tones[2] end
  return line % 8 == 3 and column > 3 and column < roof.flat - 4 and tones[3] or tones[2]
end

local function roofTone(roof, tones, column, line)
  local side = (roof.w - roof.flat) / 2
  local left, right = column < side, column >= roof.w - side
  if line == roof.deep - 1 then return INK end
  if line == 0 then return right and INK or GRAY end
  if column == 0 then return line < roof.deep - 8 and GRAY or INK end
  if column == roof.w - 1 then return INK end
  if line >= roof.deep - 3 then return tones[5] elseif line == roof.deep - 4 then return tones[4] end
  if left or right then
    return sideTone(tones, left, left and side - column or column - (roof.w - 1 - side), roof.seam)
  end
  return middleTone(roof, tones, column - side, line)
end

function HouseParts.roof(c, tones, x, y, roof)
  for column = 0, roof.w - 1 do
    local top = y + HouseParts.edge(roof, column)
    for line = 0, roof.deep - 1 do c:dot(roofTone(roof, tones, column, line), x + column, top + line) end
  end
end

-- Boards from the roof's edge down to `foot`; `inset`: how far the wall starts
-- from the roof's side.
function HouseParts.wall(c, tones, x, y, wall)
  for column = 0, wall.w - 1 do
    local top = y + HouseParts.edge(wall.roof, column + wall.inset) + wall.roof.deep
    for line = top, wall.foot do
      local tone = (wall.foot - line) % 4 == 0 and tones[2] or tones[1]
      if line - top < 3 then tone = GRAY elseif line - top == 3 then tone = tones[4] end
      if column == 0 or column == wall.w - 1 or line == wall.foot then tone = INK end
      c:dot(tone, x + column, line)
    end
  end
  c:box(GRAY, x + wall.w, wall.foot - 26, 2, 28)
  c:box(GRAY, x + 1, wall.foot + 1, wall.w, 1)
end

function HouseParts.post(c, tones, x, y, h, foot)
  c:box(tones[2], x, y, 6, h)
  c:box(tones[1], x, y, 2, h)
  c:box(tones[4], x + 5, y, 1, h)
  c:box(foot, x, y + h - 3, 6, 3)
end

-- A striped cloth over a door or a window.
function HouseParts.awning(c, tones, x, y, w)
  c:box(INK, x, y, w, 6)
  for column = 0, w - 3 do
    c:box(math.floor(column / 4) % 2 == 1 and tones[2] or WHITE, x + 1 + column, y + 1, 1, 4)
  end
  c:box(tones[3], x + 1, y + 4, w - 2, 1)
end

return HouseParts
