-- What gives a building its body, for the houses of Johto: walls
-- whose two sides are seen turning away, roofs with a face for each side, the
-- thick edge of the thatch, and the shadow each piece throws on the next.  The
-- light comes from the left, so the left side is the lightest and the right one
-- in the shade.  Tones go from the light to the shade.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Pixels = require(folder .. "Pixels")

local SolidParts = {}

local INK, GRAY = Parts.INK, Parts.GRAY

local function round(value) return math.floor(value + 0.5) end

-- One of `tones`, the nearest there is.
local function toneAt(tones, at) return tones[math.max(1, math.min(#tones, at))] end

-- How much a face is darker than the front.
local FACES = { left = -1, front = 0, right = 1 }

-- Where a column is on something `w` wide whose sides, `side` wide, turn away:
-- its face, and how far from the front it is, from 0 to 1.
local function faceOf(column, w, side)
  if column < side then return "left", (side - column) / side end
  if column >= w - side then return "right", (column - (w - side - 1)) / side end
  return "front", 0
end

-- A colour between two others.
function SolidParts.mixed(a, b, share)
  local out = {}
  for i = 1, 3 do out[i] = math.floor(a[i] + (b[i] - a[i]) * share + 0.5) end
  return out
end

-- The `skins` of a wall from its four tones and that of its foot.
function SolidParts.skins(walls, trim)
  local mixed, WHITE = SolidParts.mixed, Parts.WHITE
  return {
    plaster = { mixed(walls[1], WHITE, 0.6), walls[1], walls[2] },
    lines = { walls[3], walls[3], mixed(walls[2], walls[4], 0.5) },
    boards = { mixed(trim, WHITE, 0.3), trim, mixed(trim, INK, 0.4) },
    shade = { walls[4], mixed(walls[4], INK, 0.45) },
  }
end

-- A wall: { x, w, top, foot, side, rise, skirt }.  `side` how wide each side is
-- seen and `rise` how much higher its far end stands; `skirt` the height of the
-- boards at its foot; `shadow` how deep the roof's is.
-- `skins`: { plaster, rail, boards }, three tones each: left, front, right.
-- `lines`, one more tone for each face, are its seams, one every four lines.
local function wallTone(wall, skins, column, up, down)
  local face, away = faceOf(column, wall.w, wall.side)
  local at = FACES[face] + 2
  if up == 0 or column == 0 or column == wall.w - 1 then return INK end
  if up == wall.skirt then return INK end
  if skins.rail and up > wall.skirt and up <= wall.skirt + 2 then return skins.rail[at] end
  if up < wall.skirt then
    local board = skins.boards[4] and math.floor(column + away) % 4 == 0
    return board and skins.boards[4] or skins.boards[at]
  end
  if down < wall.shadow then return skins.shade[down < 2 and 2 or 1] end
  return (skins.lines and (up - wall.skirt) % 4 == 2 and skins.lines or skins.plaster)[at]
end

function SolidParts.wall(c, skins, wall)
  for column = 0, wall.w - 1 do
    local _, away = faceOf(column, wall.w, wall.side)
    local lift = round(away * wall.rise)
    local top = wall.top - lift
    for line = top, wall.foot - lift do
      c:dot(wallTone(wall, skins, column, wall.foot - lift - line, line - top), wall.x + column, line)
    end
    if column < wall.w - 2 then c:box(GRAY, wall.x + column + 2, wall.foot - lift + 1, 2, 1) end
  end
  c:box(GRAY, wall.x + wall.w, wall.top + 4, 2, wall.foot - wall.rise - wall.top - 2)
end

-- A post, round enough to have a lit side and a dark one.
function SolidParts.post(c, tones, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(tones[2], x + 1, y, w - 2, h - 1)
  c:box(tones[1], x + 1, y, 1, h - 1)
  c:box(tones[3], x + w - 2, y, 1, h - 1)
end

-- Straw: strokes along the slope.  `along` runs down it and `across` beside it.
function SolidParts.straw(tones, across, along, base)
  local strand = math.floor(across / 2)
  local start = math.floor(Pixels.chance(strand, 3, 7) * 9)
  local stroke = math.floor((along + start) / 9)
  local pick = Pixels.chance(strand, stroke, 11)
  local short = (along + start) % 9 < 6
  if pick > 0.74 and short then return toneAt(tones, base + 1) end
  if pick < 0.17 and short then return toneAt(tones, base - 1) end
  return toneAt(tones, base)
end

-- The cut edge of the thatch, `left` lines from its underside.
function SolidParts.cut(tones, column, left, thick, shade)
  if left == 0 then return INK end
  if left == thick then return toneAt(tones, 1 + shade) end
  if left <= 2 then return tones[#tones] end
  return toneAt(tones, (column % 3 == 0 and 5 or 4) + (shade > 1 and 1 or 0))
end

-- A thatched roof that falls to its four sides:
-- { x, w, ridge, eave, side, rise, top, thick, layers }.  Its ridge, at the line
-- `ridge`, starts `top` from its left; its front corners are `side` from it and
-- its back ones `rise` higher; the edge of the straw is `thick`; and it was
-- laid in `layers`, one over the edge of the other.  With a `skin` of
-- src/RoofSkins.lua it is no thatch, and its edge is a board; `bend`: how much
-- its sides curve, `base`: the tone of its front.
local function hipEdge(roof, line)
  local share = math.max(0, math.min(1, (line - roof.ridge) / (roof.eave - roof.rise - roof.ridge)))
  return round(roof.top * (1 - share) ^ (roof.bend or 1.8))
end

local function hipCorner(roof, line)
  local share = (line - roof.ridge) / (roof.eave - roof.ridge)
  return roof.top + (roof.side - roof.top) * share
end

local function hipFoot(roof, column)
  local edge = math.min(column, roof.w - 1 - column)
  return roof.eave - round(roof.rise * math.max(0, 1 - edge / roof.side) ^ 1.25)
end

local function hipFace(roof, column, line)
  local corner = hipCorner(roof, line)
  if column < corner then return "left", corner - column end
  if column > roof.w - 1 - corner then return "right", column - (roof.w - 1 - corner) end
  return "front", 0
end

-- The line where one layer of straw ends over the next.
local function layerTone(roof, down, base, column)
  local deep = math.floor((roof.eave - roof.ridge) / roof.layers)
  local at = down % deep
  if down < deep - 1 then return nil end
  if at == 0 then return base - 1 end
  if at == 1 or at == 2 and column % 5 < 3 then return base + 2 end
end

-- The board along the edge of a roof, `left` lines from its underside.
local function fascia(tones, left, thick, shade)
  if left == 0 then return INK end
  if left == thick then return toneAt(tones, 1 + shade) end
  return left == 1 and tones[#tones] or toneAt(tones, #tones - 1 + math.max(0, shade - 1))
end

local function skinTone(roof, tones, column, line, foot)
  local face, away = hipFace(roof, column, line)
  local down, shade = line - roof.ridge, FACES[face]
  if foot - line <= roof.thick then return fascia(tones, foot - line, roof.thick, shade + 1) end
  local corner = hipCorner(roof, line)
  if face == "front" and column - corner < 1 then return tones[1] end
  if face == "right" and away <= 1 then return toneAt(tones, roof.base) end
  local along = round(down + roof.rise * away / roof.side)
  local across = face == "front" and column - math.floor(roof.w / 2) or math.floor(away)
  return toneAt(tones, roof.base + shade + roof.skin(across, along))
end

local HIP_BASE = { left = 2, front = 3, right = 4 }

local function hipTone(roof, tones, column, line, foot)
  if roof.skin then return skinTone(roof, tones, column, line, foot) end
  local face, away = hipFace(roof, column, line)
  local base, down = HIP_BASE[face], line - roof.ridge
  if foot - line <= roof.thick then
    return SolidParts.cut(tones, column, foot - line, roof.thick, FACES[face] + 1)
  end
  if face == "front" and column - hipCorner(roof, line) < 1.5 and down % 7 ~= 3 then return tones[1] end
  local along = down + roof.rise * away / roof.side
  local layer = layerTone(roof, math.floor(along), base, column)
  if layer then return toneAt(tones, layer) end
  local across = face == "front" and column + (column - roof.w / 2) * (0.3 - 0.3 * down / 40) or line * 0.8 - away
  return SolidParts.straw(tones, across, face == "front" and down or away * 1.6, base)
end

function SolidParts.hipped(c, tones, roof)
  for column = 0, roof.w - 1 do
    local foot = hipFoot(roof, column)
    for line = roof.ridge, foot do
      local edge = hipEdge(roof, line)
      if column >= edge and column <= roof.w - 1 - edge then
        local rim = column == edge or column == roof.w - 1 - edge or line == roof.ridge
          or column < hipEdge(roof, line - 1) or column > roof.w - 1 - hipEdge(roof, line - 1)
        c:dot(rim and INK or hipTone(roof, tones, column, line, foot), roof.x + column, line)
      end
    end
  end
end

-- A thatched roof whose ridge comes towards us: { x, w, y, high, deep, thick,
-- back }.  `high` how much lower its eaves are than its ridge, `deep` how long
-- it is seen, `thick` the edge of its straw over the gable, `back` how much
-- narrower it is at its far end.
function SolidParts.gableFall(roof, column)
  local middle = (roof.w - 1) / 2
  return round(roof.high * math.abs(column - middle) / middle)
end

local COURSE = 13 -- between the ends of two layers of straw

local function gableTone(roof, tones, column, line)
  local left = column < roof.w / 2
  local away = math.floor(math.abs(column - (roof.w - 1) / 2))
  local base, up = left and 2 or 4, roof.deep - 1 - line
  if up <= roof.thick then return SolidParts.cut(tones, away + 1, up, roof.thick, left and 0 or 2) end
  if away % COURSE == COURSE - 1 then return toneAt(tones, base + (line % 7 < 5 and 2 or 1)) end
  if away % COURSE == 0 or away % COURSE == COURSE - 2 and line % 5 < 3 then
    return toneAt(tones, away % COURSE ~= 0 and base + 1 or line % 4 < 3 and base - 1 or base)
  end
  return SolidParts.straw(tones, line, away, base)
end

function SolidParts.gabled(c, tones, roof)
  for column = 0, roof.w - 1 do
    local edge = math.min(column, roof.w - 1 - column)
    local top = roof.y + SolidParts.gableFall(roof, column)
    local from = math.max(0, roof.back - edge) * 3
    for line = from, roof.deep - 1 do
      local rim = line == from or edge == 0 or edge < roof.back and line < from + 3
      c:dot(rim and INK or gableTone(roof, tones, column, line), roof.x + column, top + line)
    end
  end
end

-- A small roof over a door or a window, that stands out of the wall and darkens
-- it: { x, y, w, h }.
function SolidParts.hood(c, tones, hood, shade)
  local x, y, w, h = hood.x, hood.y, hood.w, hood.h
  c:box(shade, x + 2, y + h, w - 2, 2)
  for line = 0, h - 1 do
    local cut = math.max(0, 2 - line)
    c:box(INK, x + cut, y + line, w - cut * 2, 1)
    local tone = line < 2 and tones[1] or line < h - 2 and tones[2] or tones[4] or tones[3]
    if line > 0 and line < h - 1 then c:box(tone, x + cut + 1, y + line, w - cut * 2 - 2, 1) end
  end
end

-- A block with its top, its front and its right side in sight:
-- { x, y, w, h, top, side }.
function SolidParts.block(c, tones, block)
  local x, y, w, h, side = block.x, block.y, block.w, block.h, block.side
  c:box(INK, x, y, w + side, h + block.top)
  c:box(tones[1], x + 1, y + 1, w + side - 2, block.top - 1)
  c:box(tones[2], x + 1, y + block.top, w - 1, h - 1)
  c:box(tones[1], x + 1, y + block.top, 1, h - 1)
  c:box(tones[3], x + w, y + block.top, side - 1, h - 1)
end

return SolidParts
