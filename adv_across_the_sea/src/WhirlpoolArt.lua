-- The whirlpools of Johto's seas, drawn by a formula: three crests of foam
-- that fall in a spiral into a hole, over water darker the deeper it is.  It
-- is wider than its cell, and its rim ends in the colours of the sea.
local WhirlpoolArt = {}

local SIZE, TURNS = 32, 8 -- of a frame, and how many there are
local CRESTS, TWIST = 3, -1.7 -- the second, how much they wind on their way in
local SINK = 0.13 -- how much lower than the rim the hole is, of half its height
local RIM, HOLE = 0.9, 0.13 -- where the water begins and ends, from the centre
local WHITE, SPRAY = { 255, 255, 255 }, { 189, 230, 255 }
local WATER = { { 82, 156, 230 }, { 66, 132, 214 }, { 49, 107, 189 }, { 41, 82, 156 }, { 33, 57, 123 },
  { 24, 33, 82 } }
local ABYSS = { 16, 16, 49 }
-- A crest and the spray behind it, up to each distance from the centre.
local FOAM = { { 0.27, WATER[3], WATER[4] }, { 0.4, WATER[1], WATER[2] }, { 0.52, SPRAY, WATER[1] },
  { 1, WHITE, SPRAY } }
local CREST, BEHIND = 0.22, 0.47 -- how much of the way to the next one they take
local POINT = 0.3 -- how far from the rim a crest is whole

-- How far a pixel is from the centre of `shape`, 1 at the rim, and its angle.
local function polar(shape, x, y)
  local across, down = (x - shape.x) / shape.wide, (y - shape.y) / shape.tall
  down = down - SINK * math.max(0, 1 - math.sqrt(across ^ 2 + down ^ 2))
  return math.sqrt(across ^ 2 + down ^ 2), math.atan2(down, across)
end

-- The colour of the foam there, if there is any.
local function foam(far, angle, turn)
  local past = (CRESTS * angle / (2 * math.pi) + TWIST * math.log(far) - turn / TURNS) % 1
  local whole = math.min(1, (1 - far) / POINT)
  for _, row in ipairs(FOAM) do
    if far <= row[1] then return past < CREST * whole and row[2] or past < BEHIND * whole and row[3] or nil end
  end
end

-- And that of the water: the light falls on the wall across from it.
local function water(far, angle, x, y)
  local light = 0.045 * math.cos(angle) + 0.072 * math.sin(angle)
  local dots = far < 0.45 and 0 or (x + y) % 2 == 0 and 0.2 or -0.2
  local depth = math.floor((RIM - far - light) / (RIM - HOLE) * #WATER + dots) + 1
  return WATER[math.max(1, math.min(#WATER, depth))]
end

-- The colour of a pixel in a turn, or nil where the sea is seen.
local function colorAt(shape, x, y, turn)
  local far, angle = polar(shape, x, y)
  if far > 1 then return nil end
  if far < HOLE then return ABYSS end
  return foam(far, angle, turn) or far <= RIM and water(far, angle, x, y) or nil
end

-- As src/JohtoCast.lua has one: `draw` leaves all its turns, one under the
-- other.  `shape`: its centre, and half its width and its height.
local function look(shape)
  return { dull = true, wide = true, flat = true, turns = TURNS, draw = function(pixels)
    for at = 0, TURNS * SIZE * SIZE - 1 do
      local x, line = at % SIZE, math.floor(at / SIZE)
      pixels:dot(colorAt(shape, x, line % SIZE, math.floor(line / SIZE)), x, line)
    end
  end }
end

-- The one of the open sea, and a small one for a gap of a single cell.
WhirlpoolArt.whole = look({ x = 15.5, y = 15.5, wide = 15.6, tall = 12.2 })
WhirlpoolArt.small = look({ x = 20, y = 14.5, wide = 9.4, tall = 8.2 })

return WhirlpoolArt
