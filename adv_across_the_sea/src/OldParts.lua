-- The pieces of Johto's old buildings: shingled or tiled roofs, greenish
-- plaster between dark timbers over a skirt of slats, and windows with a red
-- frame, in the flat colours of the towns around them (src/HouseParts.lua).
-- Tones go from the light to the shade.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Pixels = require(folder .. "Pixels")

local OldParts = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local LILAC = { { 181, 148, 222 }, { 140, 107, 198 }, { 115, 82, 173 }, { 90, 57, 140 }, { 66, 41, 107 } }
local PLUM = { { 206, 156, 206 }, { 173, 115, 181 }, { 140, 82, 156 }, { 107, 57, 132 }, { 74, 41, 99 } }
local SLATE = { { 165, 173, 231 }, { 132, 140, 206 }, { 107, 115, 181 }, { 82, 90, 156 }, { 66, 66, 123 } }
local BARK = { { 239, 198, 148 }, { 198, 148, 99 }, { 165, 115, 74 }, { 123, 82, 66 }, { 90, 57, 57 } }
local TIMBER = { { 173, 132, 90 }, { 132, 99, 66 }, { 82, 57, 49 } }
local PLASTER, SHADED, DIM = { 214, 231, 198 }, { 181, 206, 173 }, { 140, 165, 140 }
local FRAME, GLASS, SHINE = { 181, 74, 57 }, { 115, 165, 222 }, { 173, 214, 247 }
local STONE = { { 206, 214, 222 }, { 165, 173, 189 } }
local GOLD = { { 255, 231, 132 }, { 222, 173, 66 } }
local RED = { { 255, 165, 132 }, { 222, 99, 74 }, { 189, 66, 58 } }
local INDIGO = { { 156, 206, 239 }, { 66, 115, 189 }, { 49, 82, 148 } }
local MOSS = { { 156, 189, 90 }, { 123, 156, 66 }, { 82, 115, 49 } }
local OAK = { { 222, 181, 107 }, { 181, 132, 66 }, { 123, 82, 49 } }

local TILE, LIFT, RIDGE = 8, 3, 5 -- pixels: a tile's width, the corners, and the ridge

OldParts.LILAC, OldParts.PLUM, OldParts.BARK, OldParts.TIMBER = LILAC, PLUM, BARK, TIMBER
OldParts.STONE, OldParts.GOLD, OldParts.RED, OldParts.INDIGO = STONE, GOLD, RED, INDIGO
OldParts.MOSS, OldParts.OAK, OldParts.SLATE = MOSS, OAK, SLATE
OldParts.SHINE = SHINE
OldParts.FLOOR = 26 -- pixels between the roofs of a tower

local function round(value) return math.floor(value + 0.5) end

-- How far in the roof's side is at a line: it curves out towards the eaves.
local function inset(roof, line) return round(roof.top * math.max(0, 1 - line / (roof.h - 6)) ^ 1.7) end

-- The tiles, from the light on their left to the seam between two of them.
local function tileTone(roof, tones, column, line)
  local across = (column - math.floor(roof.w / 2)) % TILE
  if across == 0 then return tones[4] elseif across == 1 then return tones[1] end
  if line % TILE == TILE - 1 then return tones[3] end
  return across == TILE - 1 and tones[3] or tones[2]
end

-- The last lines, whose tiles end in a round face.
local function eaveTone(roof, tones, column, below)
  local across = (column - math.floor(roof.w / 2)) % TILE
  if below == 0 then return INK elseif below == 1 then return tones[5] end
  return across > 1 and across < TILE - 1 and tones[1] or tones[4]
end

-- `roof`: { w, h, top }, `top` how much narrower each side of the ridge is.
function OldParts.slopes(c, tones, x, y, roof)
  for column = 0, roof.w - 1 do
    local edge = math.min(column, roof.w - 1 - column)
    local foot = roof.h - 1 - round(LIFT * math.max(0, 1 - edge / 10) ^ 1.6)
    for line = RIDGE - 1, foot do
      local start = inset(roof, line - RIDGE + 1)
      if edge >= start then
        local below = foot - line
        local tone = below < 4 and eaveTone(roof, tones, column, below) or tileTone(roof, tones, column, line)
        if edge == start then tone = INK elseif edge == start + 1 then tone = tones[column < roof.w / 2 and 1 or 4] end
        c:dot(tone, x + column, y + line)
      end
    end
  end
end

function OldParts.ridge(c, tones, x, y, w)
  c:box(INK, x, y, w, RIDGE)
  c:box(tones[1], x + 1, y + 1, w - 2, 1)
  c:box(tones[3], x + 1, y + 2, w - 2, RIDGE - 3)
  for _, side in ipairs({ x - 2, x + w - 2 }) do
    c:box(INK, side, y - 1, 4, RIDGE + 2)
    c:box(tones[1], side + 1, y, 2, 2)
    c:box(tones[2], side + 1, y + 2, 2, RIDGE - 2)
  end
end

function OldParts.roofed(c, tones, x, y, roof)
  OldParts.slopes(c, tones, x, y, roof)
  OldParts.ridge(c, tones, x + roof.top, y, roof.w - roof.top * 2)
end

-- A roof of shingles, by the line of its edge: { w, high, deep }, `high` how
-- much lower its sides are than its middle, where a ridge comes towards us.
-- One that is `even` is as light everywhere.
local function fall(roof, column)
  local middle = (roof.w - 1) / 2
  return round(roof.high * math.abs(column - middle) / middle)
end

local SHINGLE, ROW = 9, 7

-- Shingles, darker the further they are from the ridge, and never all alike.
local function shingleTone(roof, tones, column, line)
  local away = math.abs(column - (roof.w - 1) / 2)
  local row = math.floor(line / ROW)
  local along = away + row % 2 * 4
  if line % ROW == ROW - 1 or along % SHINGLE < 1 and line % ROW > 2 then return tones[4] end
  local odd = Pixels.chance(math.floor(along / SHINGLE) + (column < roof.w / 2 and 0 or 20), row, 5)
  local depth = (roof.even and 1.2 or away / (roof.w / 2) * 2.2) + (odd > 0.7 and -0.8 or odd < 0.25 and 0.6 or 0)
  return tones[math.max(1, math.min(3, 1 + math.floor(depth)))]
end

function OldParts.shingles(c, tones, x, y, roof)
  for column = 0, roof.w - 1 do
    local top = y + fall(roof, column)
    for line = 0, roof.deep - 1 do
      local left = roof.deep - 1 - line
      local tone = left < 4 and tones[5] or left == 4 and tones[4] or shingleTone(roof, tones, column, line)
      if line == 0 or left == 0 or column == 0 or column == roof.w - 1 then tone = INK end
      c:dot(tone, x + column, top + line)
    end
  end
end

local BEAM = 14 -- the width of the one along a ridge

-- The beam over a ridge that comes towards us, in rounds, and its end.
function OldParts.beam(c, x, y, h)
  for column = 0, BEAM - 1 do
    local away = math.abs(column - (BEAM - 1) / 2)
    local curve = round((away / 7) ^ 2 * 3)
    for line = curve, h - 1 do
      local seam = (line - curve) % 8 == 7 and line < h - 7
      local tone = away < 2 and GOLD[1] or away < 5 and GOLD[2] or OAK[3]
      if seam then tone = OAK[3] end
      if away > 6 or line == curve or line == h - 1 then tone = INK end
      c:dot(tone, x + column, y + line)
    end
  end
  c:box(OAK[3], x + 3, y + h - 6, 8, 4)
  c:box(GOLD[2], x + 4, y + h - 5, 6, 3)
end

-- The wall under such a roof, down to the beam it rests on.
function OldParts.gableWall(c, x, y, roof, foot)
  for column = 5, roof.w - 6 do
    local top = y + fall(roof, column) + roof.deep
    for line = top, foot do c:dot(line - top < 3 and DIM or SHADED, x + column, line) end
  end
  for _, post in ipairs({ -16, -1, 14 }) do
    local column = math.floor(roof.w / 2) + post
    local top = y + fall(roof, column) + roof.deep
    c:box(TIMBER[2], x + column, top, 3, foot - top + 1)
    c:box(TIMBER[3], x + column + 2, top, 1, foot - top + 1)
  end
end

-- A roof that goes up to a point from its four sides, seen from high up.
-- `roof`: { w, h, point }, `point` the line it ends on.
local RIB = 4

local function sideOf(roof, column, line)
  local across = (column - (roof.w - 1) / 2) / (roof.w / 2)
  local down = line - roof.point
  local along = down > 0 and down / (roof.h - roof.point) or down / roof.point
  if math.abs(math.abs(across) - math.abs(along)) < 0.025 then return "hip" end
  if math.abs(across) > math.abs(along) then return across < 0 and "left" or "right" end
  return down > 0 and "front" or "back"
end

local function pointedTone(roof, tones, column, line)
  local side = sideOf(roof, column, line)
  if side == "hip" then return tones[(column + line) % 5 == 0 and 3 or 1] end
  if side == "front" then
    local rib = (column - math.floor(roof.w / 2)) % RIB
    return tones[rib == 0 and 4 or rib == 1 and 1 or line % 6 == 5 and 3 or 2]
  end
  if side == "back" then return tones[column % RIB == 0 and 5 or 4] end
  local slant = side == "left" and column or -column
  local rib = (line + math.floor(slant / 3)) % RIB
  return tones[(rib == 0 and 4 or rib == 1 and 2 or 3) + (side == "right" and 1 or 0)]
end

function OldParts.pointed(c, tones, x, y, roof)
  for column = 0, roof.w - 1 do
    local edge = math.min(column, roof.w - 1 - column)
    local cut = math.max(0, 3 - edge)
    for line = cut, roof.h - 1 - cut do
      local left = roof.h - 1 - cut - line
      local tone = left < 4 and tones[5] or pointedTone(roof, tones, column, line)
      if left == 0 or line == cut or edge == 0 then tone = INK end
      c:dot(tone, x + column, y + line)
    end
  end
end

local function post(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(TIMBER[2], x + 1, y, w - 2, h - 1)
  c:box(TIMBER[1], x + 1, y, 1, h - 1)
end

local SKIRT = 10 -- the slats at the foot of a wall

-- What the roof darkens of a wall is its first lines.
function OldParts.wall(c, x, y, w, h, posts)
  c:box(INK, x, y, w, h)
  c:box(PLASTER, x + 1, y, w - 2, h - SKIRT)
  c:box(DIM, x + 1, y, w - 2, 3)
  c:box(SHADED, x + 1, y + 3, w - 2, 2)
  c:box(TIMBER[1], x + 1, y + h - SKIRT, w - 2, 2)
  c:box(INK, x + 1, y + h - SKIRT + 2, w - 2, 1)
  c:box(TIMBER[2], x + 1, y + h - SKIRT + 3, w - 2, SKIRT - 4)
  for column = x + 3, x + w - 2, 3 do c:box(TIMBER[3], column, y + h - SKIRT + 3, 1, SKIRT - 4) end
  for _, at in ipairs(posts) do post(c, x + at, y, 4, h) end
  post(c, x, y, 6, h)
  post(c, x + w - 6, y, 6, h)
  c:box(GRAY, x + w, y + 6, 2, h - 5)
  c:box(GRAY, x + 2, y + h, w - 1, 1)
end

-- A window in its red frame, with as many panes as it has room for.
-- `kind`: how it shines at night, if not as one of a house.
function OldParts.window(c, x, y, w, h, kind)
  c:box(INK, x, y, w, h)
  c:box(FRAME, x + 1, y + 1, w - 2, h - 2)
  local count = math.max(1, math.floor((w - 2) / 7))
  local wide = math.floor((w - 3) / count) - 1
  local first = x + 1 + math.floor((w - 2 - count * (wide + 1) + 1) / 2)
  for i = 0, count - 1 do
    local left = first + i * (wide + 1)
    c:box(GLASS, left, y + 2, wide, h - 4)
    c:light(kind or "light", left, y + 2, wide, h - 4)
    for line = 0, h - 5 do
      local shine = math.max(0, math.min(wide, wide - 1 - line))
      c:box(SHINE, left, y + 2 + line, shine, 1)
    end
  end
end

-- A door that slides, of upright boards.
function OldParts.door(c, tones, x, y, h)
  c:box(INK, x, y, 16, h)
  c:box(tones[2], x + 1, y + 1, 14, h - 2)
  for column = x + 1, x + 13, 4 do c:box(tones[1], column, y + 1, 2, h - 2) end
  c:box(tones[3], x + 1, y + 1, 14, 2)
  c:box(tones[3], x + 1, y + h - 2, 14, 1)
  c:box(tones[3], x + 3, y + math.floor(h / 2), 2, 4)
end

-- One of two leaves, with a ring on each.
function OldParts.doubleDoor(c, tones, x, y, h, w)
  local half = (w or 16) / 2
  c:box(INK, x, y, half * 2, h)
  for _, leaf in ipairs({ x + 1, x + half + 1 }) do
    c:box(tones[2], leaf, y + 1, half - 2, h - 2)
    c:box(tones[3], leaf + 1, y + 3, half - 4, h - 6)
    c:box(tones[1], leaf + 2, y + 4, half - 6, h - 8)
  end
  c:box(TIMBER[3], x + half - 1, y + 1, 2, h - 2)
  c:box(INK, x + half - 3, y + math.floor(h / 2), 2, 3)
  c:box(INK, x + half + 1, y + math.floor(h / 2), 2, 3)
end

-- What shows of a side of the roof that comes towards us.
function OldParts.gable(c, x, y, w, h, tones)
  local middle = (w - 1) / 2
  for line = 0, h - 1 do
    local half = (line / (h - 1)) ^ 1.2 * (w / 2 - 1) + 1
    for column = 0, w - 1 do
      local inside = half - math.abs(column - middle)
      local tone = inside < 1 and INK or inside < 2 and tones[1] or inside < 4 and tones[3] or inside < 5 and INK
        or PLASTER
      if inside >= 0 then c:dot(tone, x + column, y + line) end
    end
  end
end

local RAIL = 5

-- A floor of the tower, from the roof below it: a wall with lit windows
-- behind a rail.
function OldParts.storey(c, x, y, w)
  c:box(INK, x, y, w, 14)
  c:box(PLASTER, x + 1, y, w - 2, 14)
  c:box(GRAY, x + 1, y, w - 2, 2)
  local count = math.floor((w - 8) / 12)
  local first = x + math.floor((w - count * 12 + 3) / 2)
  for i = 0, count - 1 do OldParts.window(c, first + i * 12, y + 3, 9, 6, "small") end
  c:box(RED[3], x - 3, y + 9, w + 6, 1)
  c:box(RED[2], x - 3, y + 9 + RAIL - 1, w + 6, 1)
  for column = x - 3, x + w + 2, 5 do c:box(RED[2], column, y + 9, 1, RAIL) end
end

function OldParts.finial(c, x, y)
  c:box(INK, x - 1, y, 4, 17)
  c:box(GOLD[1], x, y + 1, 1, 16)
  c:box(GOLD[2], x + 1, y + 1, 1, 16)
  for line = y + 3, y + 12, 3 do
    c:box(INK, x - 4, line, 10, 2)
    c:box(GOLD[2], x - 3, line, 8, 1)
  end
end

-- The one of a tower, on its stone.
function OldParts.spire(c, x, y)
  c:box(INK, x - 1, y, 3, 8)
  c:box(GOLD[1], x, y + 1, 1, 7)
  c:box(INK, x - 11, y + 25, 23, 14)
  c:box(WHITE, x - 10, y + 26, 21, 10)
  c:box(STONE[2], x - 10, y + 36, 21, 2)
  for line = 0, 26 do
    local half = math.min(7, 3 + math.floor(line / 5))
    c:box(INK, x - half - 1, y + 7 + line, half * 2 + 3, 1)
    if line > 0 and line < 26 then
      c:box(line % 6 == 5 and OAK[3] or GOLD[2], x - half, y + 7 + line, half * 2 + 1, 1)
      c:box(line % 6 == 5 and OAK[3] or GOLD[1], x - 1, y + 7 + line, 3, 1)
    end
  end
end

return OldParts
