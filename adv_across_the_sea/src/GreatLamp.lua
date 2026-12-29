-- The lamp at the top of Olivine City's lighthouse: rings of glass around
-- the light of AMPHY, with four round lenses that turn between posts of brass,
-- on a round foot.  Its edges are plain and its tones flat, as Emerald's.
-- Until AMPHY is well it is dark, and so is the floor around it (`gates` in
-- src/PlaceLighthouse.lua).
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local LighthouseWalls = require(folder .. "LighthouseWalls")
local T = require(folder .. "LighthouseTones")
local TowerFloor = require(folder .. "TowerFloor")

local GreatLamp = { FRAMES = 8, HIGH = 4 }

local WIDTH, HEIGHT, POLE, TILT = 48, 64, 23.5, 0.3
local SHADE = { y = 6, wide = 10, high = 9 } -- the cells of the floor that it lights
local INK = T.INK
local BRASS = { T.GOLD[1], T.GOLD[2], T.GOLD[3], { 132, 92, 66 } }
local STONE, PAINT = T.LIME, T.BLUE

-- The glass: where a ring of it catches the light, its body from the front to
-- the sides, and the line between two rings.
local LIT = { shine = { 255, 255, 247 }, body = { { 255, 247, 189 }, { 255, 231, 123 }, { 247, 198, 82 } },
  seam = { 239, 173, 66 }, eye = { 255, 255, 255 }, rim = { 222, 140, 49 } }
local OUT = { shine = { 239, 247, 255 }, body = { { 198, 218, 239 }, { 170, 194, 226 }, { 140, 165, 206 } },
  seam = { 115, 140, 186 }, eye = { 222, 236, 250 }, rim = { 82, 99, 148 } }

local LENS = { top = 15, foot = 43, half = 13.5 }
local EYE = { line = 29, half = 6 }
local QUARTER = math.pi / 2

-- How many lines lower the front of a ring is than its sides, in a column.
local function drop(half, x)
  local side = (x - POLE) / half
  return math.floor(half * TILT * math.sqrt(math.max(0, 1 - side * side)) + 0.5)
end

-- One of four tones, or three, by how far to the right: the light comes from the left.
local function toneOf(tones, half, x)
  local side = (x - POLE) / half
  if side < -0.75 then return tones[2] elseif side < -0.3 then return tones[1] end
  if side < 0.35 then return tones[2] end
  return side < 0.75 and tones[3] or tones[4] or tones[3]
end

-- A drum: `paint(x, down)` for each pixel of its wall, `down` lines under its rim.
local function drum(c, part, paint)
  local first, last = POLE - part.half + 0.5, POLE + part.half - 0.5
  for x = first, last do
    local low, outer = drop(part.half, x), drop(part.half, x < POLE and x - 1 or x + 1)
    local high, isSide = part.foot - part.top, x == first or x == last
    for down = 0, high do
      local isEdge = isSide or down == high or down > high - (low - outer)
      c:dot(isEdge and INK or paint(x, down), x, part.top + low + down)
    end
  end
end

-- What is seen of the top of a drum.
local function lid(c, part, tone)
  for x = POLE - part.half + 0.5, POLE + part.half - 0.5 do
    local low, outer = drop(part.half, x), drop(part.half, x < POLE and x - 1 or x + 1)
    for y = part.top - low, part.top + low do
      c:dot(y <= part.top - math.min(low, outer + 1) and INK or tone, x, y)
    end
  end
end

local function shadow(c)
  for y = 48, HEIGHT - 1 do
    for x = 4, WIDTH - 1 do
      local across, down = (x - POLE - 3) / 22, (y - 56) / 7
      if across * across + down * down < 1 then c:dot(Picture.SHADOW, x, y) end
    end
  end
end

-- Rings of glass, one over the other, seen as straight lines.
local function rings(glass)
  return function(x, down)
    local line = (down + drop(LENS.half, x)) % 4
    if line == 3 then return glass.seam end
    if line == 0 then return glass.shine end
    local side = math.abs(x - POLE) / LENS.half
    return glass.body[side < 0.45 and 1 or side < 0.8 and 2 or 3]
  end
end

-- One of the four round lenses that go around, seen from `turn`.
local function eye(c, glass, turn)
  local wide, middle = EYE.half * math.cos(turn), POLE + (LENS.half - 1) * math.sin(turn)
  if wide < 1.5 then return end
  local low = drop(LENS.half, middle)
  for y = -EYE.half, EYE.half do
    for x = math.ceil(middle - wide), math.floor(middle + wide) do
      local across, down = (x - middle) / (wide + 0.3), y / (EYE.half + 0.3)
      local far, lit = across * across + down * down, (across + 0.3) ^ 2 + (down + 0.3) ^ 2
      local tone = far > 0.62 and glass.rim or lit > 0.62 and glass.body[2] or glass.eye
      if far <= 1 and math.abs(x - POLE) < LENS.half - 1 then c:dot(tone, x, EYE.line + low + y) end
    end
  end
end

-- A post of brass between two of them.
local function bar(c, turn)
  local x = math.floor(POLE + (LENS.half - 1) * math.sin(turn))
  if math.cos(turn) < 0.2 then return end
  local top = LENS.top + drop(LENS.half, x)
  c:box(BRASS[1], x, top, 1, LENS.foot - LENS.top)
  c:box(BRASS[3], x + 1, top, 1, LENS.foot - LENS.top)
end

local function lens(c, frame, glass)
  drum(c, LENS, rings(glass))
  for i = -2, 2 do
    local turn = (i + frame / GreatLamp.FRAMES) * QUARTER
    if math.cos(turn) > 0.2 then eye(c, glass, turn) end
    bar(c, turn + QUARTER / 2)
  end
end

local FOOT = { top = 50, foot = 56, half = 21.5 }
local BASE = { top = 42, foot = 50, half = 17.5 }
local CROWN = { top = 11, foot = 15, half = 16.5 }
local DOME = { line = 11, high = 7, half = 14.5 }

local function foot(c)
  drum(c, FOOT, function(x, down) return down == 0 and STONE[1] or toneOf(STONE, FOOT.half, x) end)
  lid(c, FOOT, STONE[2])
  drum(c, BASE, function(x, down)
    local isRim = down < 2 or down > 5
    return toneOf(isRim and BRASS or PAINT, BASE.half, x)
  end)
  lid(c, BASE, BRASS[3])
end

-- The roof, with a ball of brass on it.
local function roof(c)
  drum(c, CROWN, function(x) return toneOf(BRASS, CROWN.half, x) end)
  lid(c, CROWN, BRASS[3])
  for x = POLE - DOME.half + 0.5, POLE + DOME.half - 0.5 do
    local function topAt(column)
      local side = (column - POLE) / DOME.half
      return DOME.line - math.floor(DOME.high * math.sqrt(math.max(0, 1 - side * side)) + 0.5)
    end
    local top, outer, low = topAt(x), topAt(x < POLE and x - 1 or x + 1), DOME.line + drop(DOME.half, x)
    for y = top, low do
      local isEdge = y == low or y < outer or y == top
      c:dot(isEdge and INK or toneOf(PAINT, DOME.half, x + (y - DOME.line) * 0.5), x, y)
    end
  end
  c:box(INK, 21, 1, 6, 3)
  c:box(INK, 22, 0, 4, 5)
  c:box(BRASS[2], 22, 1, 4, 3)
  c:box(BRASS[1], 22, 1, 2, 1)
end

local function draw(frame, glass)
  return Picture.draw(WIDTH, HEIGHT, function(c)
    if glass == OUT then shadow(c) end -- what moves has none (src/RoomPainter.lua)
    foot(c)
    lens(c, frame, glass)
    roof(c)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function GreatLamp.add(pieces)
  local solid = { "...", "...", "###", "###" }
  pieces.greatLamp = { draw = function(frame) return draw(frame or 0, LIT) end, high = GreatLamp.HIGH, solid = solid,
    frames = GreatLamp.FRAMES }
  local shade = {}
  for i = 1, SHADE.high do shade[i] = ("."):rep(SHADE.wide) end
  pieces.lampsShade = { draw = function()
    return LighthouseWalls.unlit(TowerFloor.plan("lighthouse6"), SHADE.y, SHADE.wide, SHADE.high)
  end, high = SHADE.high, flat = true, solid = shade }
  pieces.darkLamp = { draw = function() return draw(0, OUT) end, high = GreatLamp.HIGH, solid = solid }
  return pieces
end

return GreatLamp
