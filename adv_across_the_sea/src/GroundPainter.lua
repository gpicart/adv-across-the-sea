-- The ground of a map of ours, pixel by pixel: grass, paths, sand and the
-- sea, each with a soft edge over the one below it.
local GroundPainter = {}
GroundPainter.__index = GroundPainter

local CELL = 16
GroundPainter.FRAMES = 8 -- of the sea

local GRASS = { { 104, 208, 160 }, { 104, 200, 160 }, { 88, 176, 144 } }
local PATH = { { 224, 200, 136 }, { 216, 184, 136 }, { 216, 168, 136 }, { 192, 144, 104 } }
-- Where a path ends, from the path out to the grass.
local VERGE = { { 184, 168, 136 }, { 128, 136, 128 }, { 88, 176, 144 } }
local SAND = { { 247, 231, 181 }, { 231, 206, 148 }, { 255, 247, 214 } }
local SEA = { { 48, 128, 232 }, { 24, 96, 216 }, { 112, 184, 248 }, { 208, 240, 248 } }
local BANK = { { 208, 192, 160 }, { 120, 104, 96 } }
local PLANK = { { 206, 156, 107 }, { 189, 140, 90 }, { 123, 82, 57 }, { 82, 57, 49 }, { 58, 49, 66 } }

-- Which lies over which, and how many pixels it gives way at its edge.
local OVER = { grass = 1, path = 2, sand = 3, sea = 4, pier = 5 }
local EDGE = { grass = 0, path = 0, sand = 3, sea = 1, pier = 0 }

function GroundPainter.new(grid)
  return setmetatable({ grid = grid }, GroundPainter)
end

-- How far a pixel is from the neighbour cell on that side.
local function gap(side, at)
  if side == 0 then return 0 end
  return side < 0 and at + 1 or CELL - at
end

-- The cells around one whose ground is lower than its own: { dx, dy, ground }.
function GroundPainter:lowerAround(cx, cy, own)
  local out = {}
  for dy = -1, 1 do
    for dx = -1, 1 do
      local ground = self.grid:ground(cx + dx, cy + dy)
      if OVER[ground] < OVER[own] then out[#out + 1] = { dx, dy, ground } end
    end
  end
  return out
end

local BEND = 14 -- how round a corner is

-- The nearest of them to a pixel of the cell and how far it is; CELL when
-- there is none.  Where two sides meet the corner is cut round.
local function nearest(around, px, py)
  local best, found, across, down = CELL, nil, CELL, CELL
  for _, cell in ipairs(around) do
    local a, b = gap(cell[1], px), gap(cell[2], py)
    local far = math.sqrt(a * a + b * b)
    if far < best then best, found = far, cell[3] end
    if cell[2] == 0 then across = math.min(across, a) elseif cell[1] == 0 then down = math.min(down, b) end
  end
  if across < BEND and down < BEND then
    best = math.min(best, BEND - math.sqrt((BEND - across) ^ 2 + (BEND - down) ^ 2))
  end
  return best, found
end

-- A few pixels more or less along an edge.
local function uneven(x, y) return (math.floor(x / 3) + math.floor(y / 3)) % 2 end

local function speckle(x, y, by) return (x * 7 + y * 13 + (x * y) % 11) % by end

local PAINT = {}

-- Tufts, two by two, over a field with hardly any marks.
local TUFT = { "....a..", ".a.aa..", "a.a..a.", "a......" }
local TUFT_ACROSS, TUFT_DOWN = 53, 41

function PAINT.grass(x, y)
  local row = math.floor(y / TUFT_DOWN)
  local tx, ty = (x + row * 23) % TUFT_ACROSS, y % TUFT_DOWN
  if tx >= 7 and tx < 14 and ty >= 5 then tx, ty = tx - 7, ty - 5 end
  if ty < #TUFT and TUFT[ty + 1]:sub(tx + 1, tx + 1) == "a" then return GRASS[3] end
  return (x + y * 9) % 23 < 3 and y % 3 == 0 and GRASS[2] or GRASS[1]
end

-- The mark of a shoe in the sand of a path, here and there.
local function shoe(x, y)
  local tx, ty = (x + math.floor(y / 67) * 41) % 89, y % 67
  local near = (tx - 5) ^ 2 / 16 + (ty - 4) ^ 2 / 5
  local other = (tx - 11) ^ 2 / 12 + (ty - 8) ^ 2 / 5
  return near > 0.45 and near <= 1 or other > 0.45 and other <= 1
end

function PAINT.path(x, y, far)
  -- The verge hangs over in small waves.
  far = far + 0.9 * math.sin(x * 0.9 + y * 0.35) + 0.7 * math.sin(y * 0.8 - x * 0.3)
  if far < 3 then return VERGE[3] elseif far < 5 then return VERGE[2] elseif far < 7 then return VERGE[1] end
  if shoe(x, y) then return PATH[4] end
  local at = speckle(math.floor(x / 2), math.floor(y / 2), 61)
  return at == 0 and PATH[3] or (at == 9 or at == 23) and PATH[2] or PATH[1]
end

function PAINT.sand(x, y, far)
  if far < 4.6 then return SAND[3] end
  local at = (x * 5 + y * 11 + (x * y) % 7) % 31
  return (at == 0 or at == 8) and SAND[2] or at == 4 and SAND[3] or SAND[1]
end

function PAINT.pier(x, y, _, below)
  local line = y % CELL
  if below and line >= 13 then return line == 13 and PLANK[4] or x % 12 < 3 and PLANK[5] or PLANK[3] end
  local column = x % 6
  return column == 0 and PLANK[1] or column == 5 and PLANK[3] or PLANK[2]
end

local TURN = 2 * math.pi

-- The waves repeat every 64 pixels and every FRAMES frames.
local function wave(x, y, frame)
  local turn = frame / GroundPainter.FRAMES * TURN
  local u, v = x / 64 * TURN, y / 64 * TURN
  return math.sin(2 * u - v + 1.2 * math.sin(2 * v) + turn) + math.sin(4 * v + u + 1.3 * math.sin(u) - turn)
end

-- How far a beach goes into the cells of the sea, from 2 to 8 pixels.
local function beach(x, y) return 5 + 1.6 * math.sin(x / 11 + 1) + 1.4 * math.sin(y / 13) end

-- Where the sea ends: what is there `far` pixels from the shore of `lower`
-- ground, and how far into the water it is; the first is nil in the water.
local function shoreAt(x, y, far, lower)
  if lower ~= "sand" then
    return far < 4 and BANK[1] or far < 5 and BANK[2] or nil, far - 5
  end
  local water = far - beach(x, y)
  return water < -3 and PAINT.sand(x, y, CELL) or water < 0 and SAND[2] or nil, water
end

-- A pixel of the sea; `lower` is the ground of the shore, if there is one.
function GroundPainter.sea(x, y, frame, far, lower)
  if lower then
    local shore, water = shoreAt(x, y, far, lower)
    if shore then return shore end
    water = water + 0.8 * math.sin((frame / GroundPainter.FRAMES + (x + y) / 64) * TURN)
    if water < 2 then return SEA[4] elseif water < 4.5 then return SEA[3] end
    if water >= 7 and water < 8 and far < CELL then return SEA[3] end
  end
  local height = wave(x, y, frame)
  return height > 1.7 and SEA[3] or height < -1.7 and SEA[2] or SEA[1]
end

-- What paints a cell: a function of a pixel of the map and the sea's frame.
function GroundPainter:cell(cx, cy)
  local own = self.grid:ground(cx, cy)
  local paint, around = PAINT[own], self:lowerAround(cx, cy, own)
  local left, top = cx * CELL, cy * CELL
  if own == "sea" then
    return function(x, y, frame)
      return GroundPainter.sea(x, y, frame, nearest(around, x - left, y - top))
    end
  end
  local below = self.grid:ground(cx, cy + 1) ~= "pier"
  if #around == 0 or own == "pier" then return function(x, y) return paint(x, y, CELL, below) end end
  return function(x, y)
    local far, lower = nearest(around, x - left, y - top)
    if far <= EDGE[own] + (EDGE[own] > 0 and uneven(x, y) or 0) then return PAINT[lower](x, y, CELL) end
    return paint(x, y, far, below)
  end
end

return GroundPainter
