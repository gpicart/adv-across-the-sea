-- The walls and the floors of the RADIO TOWER, drawn after a plan
-- (src/PlanPicture.lua).  A room says `floor`, the finish of all of it, and
-- `zones`, { x, y, width, height, finish } in cells, for those that differ:
--
--   marble   the halls, with a rose at each corner of the slabs
--   carpet   the offices
--   studio   boards of maple, and walls that swallow the sound
--   parlor   the DIRECTOR's: a carpet the colour of wine and panels of walnut
local folder = (...):gsub("[^.]+$", "")
local PlanPicture = require(folder .. "PlanPicture")
local T = require(folder .. "StudioTones")

local StudioWalls = {}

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

-- A wall seen from above, from the dark to the room.
local RIM = { INK, CREAM[1], CREAM[1], CREAM[2], CREAM[3], INK }

-- A picture of the whole room.
function StudioWalls.draw(room)
  return PlanPicture.draw(room, { floors = FLOORS, walls = WALLS, top = top, rim = RIM })
end

return StudioWalls
