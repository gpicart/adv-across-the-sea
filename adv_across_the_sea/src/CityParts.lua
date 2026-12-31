-- What the houses of a big city are drawn with, by the habits of the cities of
-- Kanto and Hoenn: walls with a small pattern between two posts, windows with
-- the sky on them and a pale sill, doors that stand in a porch of their own,
-- and flat roofs with a low wall around.  Tones go from the light to the shade.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")

local CityParts = {}

local INK, GRAY, DUSK, WHITE = Parts.INK, Parts.GRAY, Parts.DUSK, Parts.WHITE
local SKY = { { 99, 165, 222 }, { 115, 189, 247 }, { 156, 214, 255 } }
local GLARE = { 206, 222, 239 }
local SILL, SILL_SIDE = { 206, 181, 107 }, { 173, 189, 214 }
local STEEL = { { 222, 222, 239 }, { 181, 181, 206 }, { 140, 140, 173 } }
local LEAF = { { 140, 214, 107 }, { 82, 165, 82 }, { 57, 123, 74 } }

-- The patterns of a wall: whether a pixel of it is a tone darker.
local PATTERNS = {}
CityParts.PATTERNS = PATTERNS

function PATTERNS.dots(x, y) return x % 3 == 1 and y % 3 == 1 end

function PATTERNS.boards(_, y) return y % 4 == 3 end

-- A few of the bricks, half a brick further on every other row.
function PATTERNS.bricks(x, y)
  local row = math.floor(y / 3)
  local at = x + row % 2 * 4
  if y % 3 == 2 then return false end
  return at % 8 < 5 and (math.floor(at / 8) * 3 + row * 5) % 4 < 2
end

function PATTERNS.sheets(x) return x % 6 == 5 end

-- A post at a corner of a wall, five wide.
local function post(c, tones, x, y, h, lit)
  c:box(tones[lit and 1 or 3], x, y, 4, h)
  c:box(tones[lit and 2 or 4], x + (lit and 3 or 0), y, 1, h)
end

-- `wall`: { x, y, w, h, tones = <four>, pattern, foot = <three tones> }: from
-- the roof's shade at its top to the course of stone at its foot.
function CityParts.wall(c, wall)
  local x, y, w, h, tones, foot = wall.x, wall.y, wall.w, wall.h, wall.tones, wall.foot
  c:box(INK, x, y, w, h)
  c:box(GRAY, x + 1, y, w - 2, h - 1)
  c:box(tones[2], x + 2, y, w - 4, h - 2)
  for line = 0, h - 8 do
    for column = 6, w - 7 do
      if wall.pattern(column - 6, line) then c:dot(tones[3], x + column, y + line) end
    end
  end
  post(c, tones, x + 2, y, h - 2, true)
  post(c, tones, x + w - 6, y, h - 2, false)
  c:box(foot[1], x + 2, y + h - 7, w - 4, 1)
  c:box(foot[2], x + 2, y + h - 6, w - 4, 4)
  c:box(foot[3], x + w - 6, y + h - 6, 4, 4)
  c:box(GRAY, x + w, y + 5, 2, h - 4)
  c:box(GRAY, x + 2, y + h, w - 1, 1)
end

-- What a flat roof darkens of a wall.
function CityParts.eaves(c, wall)
  c:box(DUSK, wall.x + 1, wall.y, wall.w - 2, 1)
  c:box(GRAY, wall.x + 1, wall.y + 1, wall.w - 2, 1)
  c:box(wall.tones[4], wall.x + 2, wall.y + 2, wall.w - 4, 1)
end

-- The line between two storeys.
function CityParts.belt(c, wall, y)
  c:box(wall.tones[1], wall.x + 2, y, wall.w - 4, 1)
  c:box(wall.tones[2], wall.x + 2, y + 1, wall.w - 4, 1)
  c:box(wall.tones[4], wall.x + 2, y + 2, wall.w - 4, 1)
end

local function pane(c, x, y, w, h)
  for line = 0, h - 1 do
    c:box(SKY[math.min(3, math.floor(line * 3 / h) + 1)], x, y + line, w, 1)
    for _, ray in ipairs({ { 0, 2, WHITE }, { 5, 1, GLARE } }) do
      local from = h - 1 - line + ray[1]
      for column = from, from + ray[2] - 1 do
        if column < w then c:dot(line < h / 3 and GLARE or ray[3], x + column, y + line) end
      end
    end
  end
end

-- A window `w` by `h`, its frame included, over a sill two lines deep.
-- `panes`: how many sheets of glass side by side.
function CityParts.window(c, x, y, w, h, panes)
  c:box(DUSK, x, y, w, h)
  panes = panes or 1
  local each = math.floor((w - 1) / panes)
  for i = 0, panes - 1 do
    local wide = i == panes - 1 and w - 2 - i * each or each - 1
    pane(c, x + 1 + i * each, y + 1, wide, h - 3)
    c:box(SILL, x + 1 + i * each, y + h - 2, wide, 1)
  end
  c:box(WHITE, x, y + h, w, 2)
  c:box(SILL_SIDE, x, y + h, w, 1)
  c:box(SILL_SIDE, x, y + h + 1, 1, 1)
  c:box(SILL_SIDE, x + w - 1, y + h + 1, 1, 1)
  c:light("light", x + 1, y + 1, w - 2, h - 3)
end

-- The porch around a door whose own picture is `x, y, w` and ends at `foot`.
function CityParts.porch(c, tones, x, y, w, foot)
  local h = foot - y + 4
  c:box(GRAY, x - 4, y - 4, w + 8, h)
  c:box(tones[2], x - 3, y - 3, w + 6, h - 1)
  c:box(tones[1], x - 3, y - 3, w + 6, 1)
  c:box(tones[1], x - 3, y - 3, 1, h - 1)
  c:box(tones[3], x + w + 1, y - 2, 2, h - 2)
  c:box(tones[3], x - 1, y - 1, w + 2, 1)
end

-- A door of wood in panels.
function CityParts.woodDoor(c, tones, x, y, h)
  c:box(INK, x, y, 16, h)
  c:box(tones[2], x + 1, y + 1, 14, h - 2)
  c:box(GRAY, x + 1, y + 1, 14, 1)
  c:box(tones[3], x + 13, y + 2, 2, h - 3)
  c:box(DUSK, x + 3, y + 3, 9, h - 5)
  local each = math.floor((h - 6) / 3)
  for panel = 0, 2 do
    local tall = panel == 2 and h - 7 - panel * each or each - 1
    c:box(tones[1], x + 4, y + 4 + panel * each, 7, tall)
  end
  c:box(WHITE, x + 1, y + math.floor(h / 2) + 1, 2, 2)
  c:door("swing", x + 1, y + 1, 14, h - 2)
end

-- Two sheets of glass that slide.
function CityParts.glassDoor(c, x, y, h)
  c:box(INK, x, y, 16, h)
  for _, leaf in ipairs({ x + 1, x + 8 }) do
    pane(c, leaf + (leaf > x + 1 and 1 or 0), y + 2, 6, h - 6)
    c:box(SILL_SIDE, leaf + (leaf > x + 1 and 1 or 0), y + h - 4, 6, 3)
  end
  c:box(DUSK, x + 1, y + 1, 14, 1)
  c:light("light", x + 1, y + 2, 14, h - 6)
  c:door("glass", x + 1, y + 1, 14, h - 2)
end

-- A small roof over a window.
function CityParts.canopy(c, tones, x, y, w)
  c:box(INK, x, y, w, 6)
  c:box(tones[1], x + 1, y + 1, w - 2, 2)
  c:box(tones[2], x + 1, y + 3, w - 2, 1)
  c:box(tones[3], x + 1, y + 4, w - 2, 1)
  c:box(GRAY, x + 1, y + 6, w - 2, 1)
end

-- Plants in a box, before a wall.
function CityParts.planter(c, tones, x, y, w)
  c:box(INK, x, y + 4, w, 7)
  c:box(tones[1], x + 1, y + 5, w - 2, 1)
  c:box(tones[2], x + 1, y + 6, w - 2, 3)
  c:box(tones[3], x + 1, y + 9, w - 2, 1)
  for at = 1, w - 6, 6 do
    c:box(LEAF[3], x + at, y + 2, 5, 3)
    c:box(LEAF[2], x + at + 1, y, 3, 4)
    c:box(LEAF[1], x + at + 1, y, 1, 2)
    c:box(LEAF[1], x + at + 3, y + 2, 1, 1)
  end
end

-- The machine that cools a building, on its roof.
function CityParts.machine(c, x, y)
  c:box(GRAY, x + 1, y + 13, 17, 4)
  c:box(GRAY, x + 16, y + 3, 3, 13)
  c:box(INK, x, y, 16, 15)
  c:box(STEEL[1], x + 1, y + 1, 14, 9)
  c:box(STEEL[2], x + 2, y + 2, 12, 7)
  c:box(DUSK, x + 5, y + 2, 6, 7)
  c:box(DUSK, x + 4, y + 3, 8, 5)
  c:box(STEEL[2], x + 7, y + 3, 2, 5)
  c:box(STEEL[2], x + 5, y + 5, 6, 1)
  c:box(STEEL[3], x + 1, y + 10, 14, 1)
  c:box(GRAY, x + 1, y + 11, 14, 3)
  for column = x + 3, x + 12, 3 do c:box(INK, column, y + 12, 1, 1) end
end

-- The way up to a roof: a small hut with its door.
function CityParts.stairHead(c, tones, x, y)
  c:box(GRAY, x + 2, y + 18, 18, 3)
  c:box(GRAY, x + 18, y + 4, 3, 16)
  c:box(INK, x, y, 18, 20)
  c:box(tones[1], x + 1, y + 1, 16, 7)
  c:box(tones[2], x + 3, y + 3, 12, 4)
  c:box(tones[3], x + 1, y + 8, 16, 1)
  c:box(tones[2], x + 1, y + 10, 16, 9)
  c:box(DUSK, x + 5, y + 10, 8, 9)
  c:box(STEEL[2], x + 6, y + 11, 6, 8)
  c:box(STEEL[1], x + 6, y + 11, 6, 1)
end

-- A flat roof seen from above: { w, deep, rim = <four tones>, floor = <three>,
-- tile = <how far its joints are> }, its low wall seen from the front too.
function CityParts.rooftop(c, roof)
  local w, deep, rim, floor = roof.w, roof.deep, roof.rim, roof.floor
  local tile = roof.tile or 8
  c:box(INK, 0, 0, w, deep)
  c:box(GRAY, 1, 0, w - 2, 1)
  c:box(GRAY, 0, 1, 1, deep - 6)
  c:box(rim[1], 1, 1, w - 2, deep - 2)
  c:box(rim[2], w - 3, 2, 2, deep - 8)
  c:box(GRAY, 4, 4, w - 8, deep - 13)
  c:box(floor[2], 5, 5, w - 10, deep - 15)
  c:box(floor[3], 5, 5, w - 10, 2)
  for line = 5 + tile, deep - 12, tile do c:box(floor[3], 5, line, w - 10, 1) end
  for column = 4 + tile, w - 7, tile do c:box(floor[3], column, 5, 1, deep - 15) end
  for line = 5 + tile, deep - 12, tile do
    for column = 4 + tile, w - 7, tile do c:dot(GRAY, column, line) end
  end
  c:box(rim[2], 1, deep - 5, w - 2, 1)
  c:box(rim[3], 1, deep - 4, w - 2, 2)
  c:box(rim[4], 1, deep - 2, w - 2, 1)
end

return CityParts
