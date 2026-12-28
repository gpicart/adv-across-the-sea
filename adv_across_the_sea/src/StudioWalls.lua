-- The walls and the floors of the RADIO TOWER, drawn after a plan
-- (src/PlanWalls.lua).  A room says `floor`, the finish of all of it, and
-- `zones`, { x, y, width, height, finish } in cells, for those that differ:
--
--   marble   the halls, with a rose at each corner of the slabs
--   carpet   the offices
--   studio   boards of maple, and walls that swallow the sound
--   parlor   the DIRECTOR's: a carpet the colour of wine and panels of walnut
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local PlanWalls = require(folder .. "PlanWalls")
local T = require(folder .. "StudioTones")

local StudioWalls = {}

local CELL = 16
local RIM = 6 -- how thick a wall is, seen from above
local INK, CREAM, BLUE, GOLD, MAPLE, WALNUT = T.INK, T.CREAM, T.BLUE, T.GOLD, T.MAPLE, T.WALNUT
local SLAB = { { 247, 241, 233 }, { 243, 234, 226 }, { 226, 214, 208 }, { 231, 180, 184 }, { 212, 146, 158 } }
local FELT = { { 178, 196, 214 }, { 169, 187, 207 }, { 156, 174, 197 } }
local FOAM = { { 142, 128, 168 }, { 119, 105, 148 }, { 95, 82, 124 }, { 74, 63, 102 } }

local FLOORS = {}

function FLOORS.marble(x, y)
  local dx, dy = math.min(x % 32, 32 - x % 32), math.min(y % 32, 32 - y % 32)
  if dx + dy <= 3 then return dx + dy == 3 and SLAB[5] or SLAB[4] end
  if x % 32 == 0 or y % 32 == 0 then return SLAB[3] end
  local isPale = (math.floor(x / 32) + math.floor(y / 32)) % 2 == 0
  if (x % 32 == 1 or y % 32 == 1) then return SLAB[1] end
  return isPale and SLAB[1] or SLAB[2]
end

function FLOORS.carpet(x, y)
  local isAcross = (math.floor(x / 16) + math.floor(y / 16)) % 2 == 0
  if x % 16 == 0 or y % 16 == 0 then return FELT[3] end
  local along, across = isAcross and x or y, isAcross and y or x
  return across % 4 == 2 and along % 6 < 3 and FELT[3] or isAcross and FELT[1] or FELT[2]
end

local SEAMS = { 23, 71, 5, 47 }
function FLOORS.studio(x, y)
  local row = math.floor(y / 8)
  local at = x + SEAMS[row % 4 + 1]
  if y % 8 == 7 or at % 64 == 0 then return MAPLE[3] end
  return (row + math.floor(at / 64)) % 3 == 0 and MAPLE[1] or MAPLE[2]
end

function FLOORS.parlor(x, y)
  local dx, dy = math.abs(x % 16 - 8), math.abs(y % 16 - 8)
  if dx + dy == 3 then return T.WINE[1] end
  if dx + dy == 0 then return GOLD[2] end
  return (dx + dy == 8 or dx + dy == 0) and T.WINE[3] or T.WINE[2]
end

local WALLS = {}

-- What all of them have: the top of the wall, and what it shades.
local function top(y)
  return ({ [0] = INK, CREAM[1], CREAM[1], CREAM[2], CREAM[3], INK })[y]
end

local function foot(y, tones)
  return ({ [22] = GOLD[1], [23] = GOLD[2], [24] = GOLD[3], [29] = tones[1], [30] = tones[2], [31] = INK })[y]
end

function WALLS.marble(x, y)
  local edge = foot(y, { CREAM[2], CREAM[4] })
  if edge then return edge end
  if y > 24 then return x % 16 == 0 and BLUE[5] or y == 25 and BLUE[5] or BLUE[4] end
  if y <= 7 then return BLUE[3] end
  return x % 32 == 0 and BLUE[3] or x % 32 == 1 and CREAM[1] or BLUE[1]
end

function WALLS.carpet(x, y)
  local edge = foot(y, { T.STEEL[2], T.STEEL[4] })
  if edge then return edge end
  if y > 24 then return x % 16 == 0 and BLUE[5] or y == 25 and BLUE[5] or BLUE[4] end
  if y <= 7 then return CREAM[3] end
  return x % 32 == 0 and CREAM[3] or x % 32 == 1 and CREAM[1] or CREAM[2]
end

function WALLS.studio(x, y)
  if y >= 29 then return y == 31 and INK or MAPLE[y == 29 and 1 or 3] end
  if y <= 7 then return FOAM[4] end
  local dx, dy = (x + math.floor((y - 5) / 8) * 4) % 8, (y - 5) % 8
  if dx == 7 or dy == 7 then return FOAM[4] end
  return (dx == 0 or dy == 0) and FOAM[1] or (dx > 4 or dy > 4) and FOAM[3] or FOAM[2]
end

function WALLS.parlor(x, y)
  if y >= 29 then return y == 31 and INK or WALNUT[y == 29 and 2 or 4] end
  if y <= 7 then return WALNUT[4] end
  if y == 22 or y == 23 then return y == 22 and WALNUT[1] or WALNUT[4] end
  local at = x % 16
  if at == 0 then return WALNUT[4] elseif at == 1 then return WALNUT[1] end
  local isInset = at >= 4 and at <= 12 and (y >= 10 and y <= 19 or y >= 25 and y <= 27)
  if not isInset then return WALNUT[2] end
  return (at == 4 or y == 10 or y == 25) and WALNUT[4] or WALNUT[3]
end

local function finishAt(room, x, y)
  for _, zone in ipairs(room.zones or {}) do
    if x >= zone[1] and y >= zone[2] and x < zone[1] + zone[3] and y < zone[2] + zone[4] then return zone[5] end
  end
  return room.floor
end

-- A wall seen from above goes round each room: its light side, from the dark.
local function rimTone(depth)
  return depth == 0 and INK or depth <= 2 and CREAM[1] or depth == 3 and CREAM[2] or depth == 4 and CREAM[3] or INK
end

local function rims(c, walls, x, y)
  local left, top_ = x * CELL, y * CELL
  local function isRoom(dx, dy) return walls:kind(x + dx, y + dy) ~= nil end
  for line = 0, CELL - 1 do
    for i = 0, RIM - 1 do
      if isRoom(1, 0) then c:dot(rimTone(RIM - 1 - i), left + CELL - RIM + i, top_ + line) end
      if isRoom(-1, 0) then c:dot(rimTone(i), left + i, top_ + line) end
    end
  end
end

-- Below the last row of a floor: the edge it ends in.
local function sill(c, walls, x, row)
  local tones = { [0] = INK, CREAM[1], CREAM[2], CREAM[3], INK }
  local left = walls:kind(x - 1, row) and 0 or RIM
  local wide = CELL + left + (walls:kind(x + 1, row) and 0 or RIM)
  local y = (row + 1) * CELL
  x = x * CELL - left
  for line = 0, 4 do c:box(tones[line], x, y + line, wide, 1) end
end

local function floorCell(c, room, x, y)
  local left, top_ = x * CELL, y * CELL
  local function isWall(dx, dy)
    local letter = (room.plan[y + dy + 1] or ""):sub(x + dx + 1, x + dx + 1)
    return letter ~= "#" and not PlanWalls.isInside(room.plan, x + dx, y + dy)
  end
  local isUnder, isBeside = isWall(0, -1), isWall(-1, 0)
  for line = 0, CELL - 1 do
    for column = 0, CELL - 1 do
      local tone = FLOORS[finishAt(room, x + column / CELL, y)](left + column, top_ + line)
      local isDark = isUnder and line < 5 or isBeside and column < 4
      c:dot(isDark and T.shade(tone, 0.82) or tone, left + column, top_ + line)
    end
  end
end

local function wallCell(c, room, x, y, isHigh)
  local paint = WALLS[finishAt(room, x, y + (isHigh and 2 or 1))]
  for line = 0, CELL - 1 do
    local at = line + (isHigh and 0 or CELL)
    for column = 0, CELL - 1 do
      c:dot(isHigh and top(at) or paint(x * CELL + column, at), x * CELL + column, y * CELL + line)
    end
  end
end

-- A picture of the whole room.
function StudioWalls.draw(room)
  local plan = room.plan
  local walls = PlanWalls.new(plan, {})
  return Picture.draw(#plan[1] * CELL, (#plan + 1) * CELL, function(c)
    for y = 0, #plan - 1 do
      for x = 0, #plan[1] - 1 do
        local kind = walls:kind(x, y)
        if kind == "floor" or kind == "last" then floorCell(c, room, x, y)
        elseif kind then wallCell(c, room, x, y, kind == "high")
        else rims(c, walls, x, y) end
      end
    end
    for x = 0, #plan[1] - 1 do
      for y = 0, #plan - 2 do
        if walls:kind(x, y) == "last" then sill(c, walls, x, y) end
      end
    end
  end)
end

return StudioWalls
