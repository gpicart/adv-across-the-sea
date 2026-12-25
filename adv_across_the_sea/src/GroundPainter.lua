-- The ground of a map of ours, pixel by pixel: grass, paths, sand and the
-- sea, each with a soft edge over the one below it.
local GroundPainter = {}
GroundPainter.__index = GroundPainter

local CELL = 16
GroundPainter.FRAMES = 8 -- of the sea

local GRASS = { { 140, 206, 115 }, { 123, 189, 99 }, { 165, 222, 132 }, { 99, 165, 90 } }
local PATH = { { 239, 222, 173 }, { 222, 198, 148 }, { 247, 235, 198 }, { 198, 173, 123 } }
local SAND = { { 247, 231, 181 }, { 231, 206, 148 }, { 255, 247, 214 } }
local SEA = { { 99, 173, 231 }, { 74, 140, 214 }, { 148, 206, 247 }, { 222, 247, 255 } }
local BANK = { { 123, 99, 82 }, { 82, 66, 66 } }
local PLANK = { { 206, 156, 107 }, { 189, 140, 90 }, { 123, 82, 57 }, { 82, 57, 49 }, { 58, 49, 66 } }

-- Which lies over which, and how many pixels it gives way at its edge.
local OVER = { grass = 1, path = 2, sand = 3, sea = 4, pier = 5 }
local EDGE = { grass = 0, path = 3, sand = 3, sea = 1, pier = 0 }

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

-- The nearest of them to a pixel of the cell and how far it is; CELL when
-- there is none.
local function nearest(around, px, py)
  local best, found = CELL, nil
  for _, cell in ipairs(around) do
    local a, b = gap(cell[1], px), gap(cell[2], py)
    local far = math.sqrt(a * a + b * b)
    if far < best then best, found = far, cell[3] end
  end
  return best, found
end

-- A few pixels more or less along an edge.
local function uneven(x, y) return (math.floor(x / 3) + math.floor(y / 3)) % 2 end

local function speckle(x, y, by) return (x * 7 + y * 13 + (x * y) % 11) % by end

local PAINT = {}

function PAINT.grass(x, y)
  local at = speckle(x, y, 37)
  if at == 0 then return GRASS[2] elseif at == 5 then return GRASS[3] end
  -- A tuft here and there: two blades and the shade between them.
  local column, row = math.floor(x / 11), math.floor(y / 9)
  if (column * 5 + row * 3 + column * row) % 4 ~= 0 then return GRASS[1] end
  local tx, ty = x % 11 - 3 - row % 4, y % 9 - 2 - column % 5
  if ty == 0 and (tx == 0 or tx == 2) or ty == 1 and tx == 1 then return GRASS[4] end
  return GRASS[1]
end

function PAINT.path(x, y, far)
  if far < 4.6 then return (x + y) % 2 == 0 and PATH[2] or PATH[4] end
  local at = (x * 5 + y * 11 + (x * y) % 7) % 41
  return (at == 0 or at == 9) and PATH[2] or at == 4 and PATH[3] or PATH[1]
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
    if far <= EDGE[own] + uneven(x, y) then return PAINT[lower](x, y, CELL) end
    return paint(x, y, far, below)
  end
end

return GroundPainter
