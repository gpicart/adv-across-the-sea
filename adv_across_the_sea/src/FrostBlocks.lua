-- The caves of ice: a place with `cold = true` is drawn with the tiles of
-- Kanto's Seafoam Islands.  Its walls are rock under snow, and between two
-- ways there is only snow, with a second rim and some lumps on it.
local folder = (...):gsub("[^.]+$", "")
local HostTiles = require(folder .. "HostTiles")
local Pixels = require(folder .. "Pixels")

local FrostBlocks = {}

local FROST, ACROSS = HostTiles.FROST, 8
local FLOOR, ICE, SNOW, LUMP = FROST + 0x281, FROST + 0x34B, FROST + 0x291, FROST + 0x2CF

-- The nine blocks of a rock, from its upper left corner, and those with some
-- floor in one of their own corners.
local FIRST = FROST + 0x288
local CORNERS = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
local BITES = { FROST + 0x356, FROST + 0x355, FROST + 0x29C, FROST + 0x29B }

-- The second rim, by the sides where the first one is: those of `BITES` go on
-- being its corners.
local RIM = { n = 0x289, s = 0x299, e = 0x2C7, w = 0x2C6, nw = 0x2A0, ne = 0x2A2, sw = 0x2C3, se = 0x2C4 }

-- What a cell of the floor, a stone or the wall has beside it when there is
-- ice there: east, west, south and north, and then in a corner.
local FLOORS = { e = 0x34A, w = 0x34C, s = 0x343, n = 0x353 }
local FLOOR_CORNERS = { 0x369, 0x368, 0x361, 0x360 }
local STONES = { e = 0x35E, w = 0x35F, s = 0x342, n = 0x352 }
local ALONE = { 0x282, 0x283 }
local TALL, TALL_FOOT = 0x29F, 0x2A7 -- one that takes two cells, one above the other
local IN_ICE = { 0x33F, 0x347, 0x34F }

local LEDGE = { 0x2BC, 0x2C1, 0x2BD }

local function side(before, after) return not before and 0 or not after and 2 or 1 end

local function isWall(grid, x, y) return grid:ground(x, y) == "wall" end
local function isIce(grid, x, y) return grid:ground(x, y) == "ice" end

-- Whether there is nothing but wall around.
local function isInner(grid, x, y)
  for dy = -1, 1 do
    for dx = -1, 1 do
      if not isWall(grid, x + dx, y + dy) then return false end
    end
  end
  return true
end

-- The sides of a cell where `is` says yes: "", "n", "s", "e", "w" or two of
-- them, and "ns" or "ew" where they are opposite.
local function sidesOf(grid, x, y, is)
  return (is(grid, x, y - 1) and "n" or "") .. (is(grid, x, y + 1) and "s" or "")
    .. (is(grid, x + 1, y) and "e" or "") .. (is(grid, x - 1, y) and "w" or "")
end

local function cornerOf(grid, x, y, is)
  for i, corner in ipairs(CORNERS) do
    if is(grid, x + corner[1], y + corner[2]) then return i end
  end
end

local function pick(list, x, y) return list[1 + math.floor(Pixels.chance(x, y, 11) * #list)] end

-- Snow with the wall's edge on two opposite sides has no room for a rim.
local function isEdge(grid, x, y) return not isInner(grid, x, y) end
local function isRim(grid, x, y)
  return isEdge(grid, x, y) or isEdge(grid, x - 1, y) and isEdge(grid, x + 1, y)
    or isEdge(grid, x, y - 1) and isEdge(grid, x, y + 1)
end

local function snow(grid, x, y)
  local sides = sidesOf(grid, x, y, isRim)
  if RIM[sides] then return FROST + RIM[sides] end
  local corner = sides == "" and cornerOf(grid, x, y, isRim)
  if corner then return BITES[corner] end
  return sides == "" and Pixels.chance(x, y, 3) < 0.09 and LUMP or SNOW
end

-- Rock whose foot is on the ice only has ice there, and no floor.
local function onIce(grid, x, y)
  local ice = false
  for dy = -1, 1 do
    for dx = -1, 1 do
      local ground = grid:ground(x + dx, y + dy)
      if ground == "ice" then ice = true elseif ground ~= "wall" and ground ~= "boulder" then return 0 end
    end
  end
  return ice and HostTiles.ICY - FROST or 0
end

local function wall(grid, x, y)
  if isInner(grid, x, y) then return snow(grid, x, y) end
  local column = side(isWall(grid, x - 1, y), isWall(grid, x + 1, y))
  local row = side(isWall(grid, x, y - 1), isWall(grid, x, y + 1))
  if column == 1 and row == 1 then
    return onIce(grid, x, y) + BITES[cornerOf(grid, x, y, function(...) return not isWall(...) end)]
  end
  return onIce(grid, x, y) + FIRST + row * ACROSS + column
end

local function floor(grid, x, y)
  local sides = sidesOf(grid, x, y, isIce)
  if sides ~= "" then return FROST + (FLOORS[sides] or FLOORS[sides:sub(-1)]) end
  local corner = cornerOf(grid, x, y, isIce)
  return corner and FROST + FLOOR_CORNERS[corner] or FLOOR
end

-- Two stones one above the other, and nothing around, are a tall one.
local function pillar(grid, x, y)
  local function on(dy) return grid:ground(x, y + dy) == "boulder" and sidesOf(grid, x, y + dy, isIce) == "" end
  if on(1) and not on(-1) and not on(2) then return TALL end
  if on(-1) and not on(-2) and not on(1) then return TALL_FOOT end
end

local function stone(grid, x, y)
  local sides = sidesOf(grid, x, y, isIce)
  if sides == "" then return FROST + (pillar(grid, x, y) or pick(ALONE, x, y)) end
  return FROST + (#sides > 1 and pick(IN_ICE, x, y) or STONES[sides])
end

local function ledge(grid, x, y)
  local function on(dx) return grid:ground(x + dx, y) == "drop" end
  return FROST + LEDGE[side(on(-1), on(1)) + 1]
end

local DRAWN = { wall = wall, cave = floor, boulder = stone, drop = ledge, ice = function() return ICE end }

-- The block of a cell; nil when a cave of ice has nothing like it.
function FrostBlocks.at(grid, x, y)
  local draw = grid.place.cold and DRAWN[grid:ground(x, y)]
  return draw and draw(grid, x, y)
end

return FrostBlocks
