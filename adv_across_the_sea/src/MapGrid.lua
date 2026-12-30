-- A map written with letters, a cell each:
--
--   ,  grass            .  a path          ~  the sea, and % its currents,
--                                             which nobody swims against
--   x  :  w  the same, where nobody goes: what is seen past the edges
--   _  a city's paving  o  a pond          g  tall grass, with POKéMON
--   t  trees, four letters a tree          r  rocks in the sea, four a rock
--   v  a ledge to jump down from, and V one across a path
--   <  >  ledges to jump from to a side, and L J where they turn below
--   ^  a hill           =  a pier
--   c  a cave's floor   #  its walls       *  a boulder       O  its water
--   I  ice, where the player slides, and K a ledge in a cave to jump down from
--   W  a waterfall in a cave, with its water O above and below
--   {  }  those of a cave to jump from to a side
--   u  a high floor in a cave, U one on top of it, E the rock around both, and
--      n their stairs: that is the only way up.  At its upper side a high floor
--      ends without any rock
--   T  a wood's trees   d  its bare earth   m  its mushrooms
--   s  a big city's paving, S where it is darker, and h its blue railing
--   l  slabs of stone   H  a clipped hedge  a  A  trees in autumn, yellow and red
--   D  a forest's, darker
--   y  the sand of a beach, and j a sign on it
--   f  flowers          i  a sign          b  a bush          F  a fence
--   [  ]  a fence that goes down, on the left or on the right of its cell
--
-- Trees and rocks begin on even cells; src/WoodBlocks.lua says where a wood
-- does.
--
-- A place (src/Place*.lua) is { id, name, song, border, grid, things, doors,
-- connections }.  A connection is the map that goes on past an edge:
-- { map, dir, offset }, how many cells down or right its first one is.  One
-- with `cold = true` is a cave of ice (src/FrostBlocks.lua).
-- With `dark = true`, little is seen in it without FLASH.
-- One with a `painted` ground (src/PaintedGrid.lua) is seen as that says, and
-- not as its letters do; with `woods` (src/WoodsAround.lua) there are trees past
-- its edges.
-- `border` is the letter of what is seen past its edges, but where `past`
-- (src/MapEdges.lua) says another, and a thing is
-- { "<name in src/MapThings.lua>", x, y }: the cell its lower left corner
-- stands on, counted from 0.  src/Doorways.lua says what a door is,
-- src/OwnEvents.lua how its people and signs are written, and
-- src/RoomBlocks.lua how an inside is.
local folder = (...):gsub("[^.]+$", "")
local MapEdges = require(folder .. "MapEdges")
local PaintedGrid = require(folder .. "PaintedGrid")
local StandingThings = require(folder .. "StandingThings")

local MapGrid = {}
MapGrid.__index = MapGrid

-- The engine's own numbers for what a cell does (CollPermissions.lua) and for
-- what is walked on (pokeemerald/include/constants/metatile_behaviors.h).
local LAND, HIGH, TOP = 3, 4, 5 -- the heights people walk at
local WALK, SOLID, SURF, TALL = 0x00, 0x07, 0x29, 0x18
local JUMP, JUMP_LEFT, JUMP_RIGHT = 0xA3, 0xA1, 0xA0
local ICE, FALL = 0x23, 0x13
local PLAIN, GRASS, POND, SEA, JUMP_SOUTH, JUMP_WEST, JUMP_EAST = 0, 2, 16, 21, 0x3B, 0x39, 0x38

local KINDS = {
  [","] = { ground = "grass" },
  ["."] = { ground = "path" },
  ["~"] = { ground = "sea", behavior = SEA, coll = SURF, elev = 1 },
  x = { ground = "grass", coll = SOLID },
  [":"] = { ground = "path", coll = SOLID },
  w = { ground = "sea", behavior = SEA, coll = SOLID, elev = 1 },
  t = { ground = "trees", coll = SOLID },
  a = { ground = "trees", coll = SOLID }, A = { ground = "trees", coll = SOLID },
  D = { ground = "trees", coll = SOLID },
  ["%"] = { ground = "sea", behavior = SEA, coll = SOLID, elev = 1 },
  r = { ground = "sea", behavior = SEA, coll = SOLID, elev = 1 },
  f = { ground = "grass" }, i = { ground = "grass", coll = SOLID },
  b = { ground = "grass", coll = SOLID }, F = { ground = "grass", coll = SOLID },
  ["["] = { ground = "grass", coll = SOLID }, ["]"] = { ground = "grass", coll = SOLID },
  ["_"] = { ground = "paving" },
  g = { ground = "grass", behavior = GRASS, coll = TALL },
  o = { ground = "pond", behavior = POND, coll = SURF, elev = 1 },
  ["^"] = { ground = "hill", coll = SOLID },
  ["="] = { ground = "pier" },
  c = { ground = "cave" },
  ["#"] = { ground = "wall", coll = SOLID },
  ["*"] = { ground = "boulder", coll = SOLID },
  I = { ground = "ice", behavior = ICE }, K = { ground = "drop", behavior = JUMP_SOUTH, coll = JUMP, elev = 0 },
  ["{"] = { ground = "cave", behavior = JUMP_WEST, coll = JUMP_LEFT, elev = 0 },
  ["}"] = { ground = "cave", behavior = JUMP_EAST, coll = JUMP_RIGHT, elev = 0 },
  u = { ground = "upper", elev = HIGH }, U = { ground = "top", elev = TOP },
  E = { ground = "edge", coll = SOLID }, n = { ground = "stairs", elev = 0 },
  O = { ground = "pool", behavior = POND, coll = SURF, elev = 1 },
  W = { ground = "waterfall", behavior = FALL, coll = SURF, elev = 1 },
  T = { ground = "wood", coll = SOLID },
  d = { ground = "soil" }, m = { ground = "grass" },
  l = { ground = "slabs" }, H = { ground = "hedge", coll = SOLID },
  y = { ground = "sand" }, j = { ground = "sand", coll = SOLID },
  s = { ground = "plaza" }, S = { ground = "shade" }, h = { ground = "railing", coll = SOLID },
  v = { ground = "grass", behavior = JUMP_SOUTH, coll = JUMP, elev = 0 },
  ["<"] = { ground = "grass", behavior = JUMP_WEST, coll = JUMP_LEFT, elev = 0 },
  [">"] = { ground = "grass", behavior = JUMP_EAST, coll = JUMP_RIGHT, elev = 0 },
  L = { ground = "grass", coll = SOLID }, J = { ground = "grass", coll = SOLID },
  V = { ground = "path", behavior = JUMP_SOUTH, coll = JUMP, elev = 0 },
}

-- What lives in a cell, as the engine counts it: 1 on land, 2 in the water.
MapGrid.CAVE, MapGrid.ROOM = 0x08, 0x0B -- MB_CAVE and MB_INDOOR_ENCOUNTER
MapGrid.WILDS = { [GRASS] = 1, [POND] = 2, [SEA] = 2, [MapGrid.CAVE] = 1, [MapGrid.ROOM] = 1 }
MapGrid.SURF = SURF -- what only who swims stands on

local BIGGEST = 4000 -- blocks: the engine reads no more than 4096 of a map

-- The height of a floor, also with something on it.
local function floorOf(kind) return math.max(kind and kind.elev or LAND, LAND) end

local function rowsOf(text)
  local rows = {}
  for row in text:gmatch("%S+") do rows[#rows + 1] = row end
  return rows
end

-- The rock around a high floor that has a wall on its other side is that wall:
-- there is no room between the two but for a thin strip of floor.
local function joinWalls(rows)
  local function kind(x, y) return KINDS[(rows[y] or ""):sub(x, x)] or {} end
  local function isHigh(x, y) return floorOf(kind(x, y)) > LAND end
  local function isWall(x, y) return kind(x, y).ground == "wall" end
  local function meets(x, y, dx)
    return isWall(x - dx, y) and (isHigh(x + dx, y) or not isHigh(x, y - 1) and isHigh(x + dx, y - 1))
  end
  local out = {}
  for y, row in ipairs(rows) do
    out[y] = row:gsub("()E", function(x) return (meets(x, y, 1) or meets(x, y, -1)) and "#" or "E" end)
  end
  return out
end

local function check(place, rows)
  local width = #rows[1]
  assert(width * #rows <= BIGGEST, place.id .. " is too big")
  for y, row in ipairs(rows) do
    assert(#row == width, ("%s: row %d is %d letters long, not %d"):format(place.id, y - 1, #row, width))
    local odd = row:gsub(".", function(letter) return KINDS[letter] and "" or letter end)
    assert(odd == "", ("%s: row %d has '%s', which means nothing"):format(place.id, y - 1, odd))
  end
  return width
end

-- The rock that the ways into another part of a cave are in: that beside them.
local function mouthsOf(place, rows, width)
  local out = {}
  for _, row in ipairs(place.things or {}) do
    local x, y = row[2], row[3]
    if row[1] == "caveWay" then out[y * width + x] = KINDS[rows[y + 1]:sub(x, x)].ground end
  end
  return out
end

-- A painted place; what its `past` says is seen around it is in letters.
local function painted(place, places)
  local grid = PaintedGrid.new(place)
  if place.past then
    grid.around = MapGrid.new(setmetatable({ painted = false }, { __index = place }), places)
  end
  return grid
end

-- `places`, by id, are those that may be seen past its edges.
function MapGrid.new(place, places)
  if place.painted then return painted(place, places) end
  local rows = rowsOf(place.grid)
  local width = check(place, rows)
  if not place.cold then rows = joinWalls(rows) end
  return setmetatable({ place = place, rows = rows, width = width, height = #rows,
    mouths = mouthsOf(place, rows, width),
    edges = places and MapEdges.new(place, width, #rows, places) }, MapGrid)
end

-- The letter of a cell; past the edges what is seen there or, if it is not
-- known, that of the nearest one.
function MapGrid:letter(x, y)
  local isPast = x < 0 or y < 0 or x >= self.width or y >= self.height
  if isPast and self.edges then return self.edges:letter(x, y) end
  x = math.max(0, math.min(self.width - 1, x))
  y = math.max(0, math.min(self.height - 1, y))
  return self.rows[y + 1]:sub(x + 1, x + 1)
end

-- The height of who or what stands on a cell of a place.
function MapGrid.heightAt(place, x, y)
  if place.room or place.painted or not place.grid then return LAND end
  local row = rowsOf(place.grid)[y + 1] or ""
  local kind = KINDS[row:sub(x + 1, x + 1)]
  return floorOf(kind)
end

-- The ways into another part of a cave are seen in its rock, which goes on
-- around them, though their letter is that of the floor one walks in from.
function MapGrid:ground(x, y)
  if x < 0 or x >= self.width then return KINDS[self:letter(x, y)].ground end
  return self.mouths[y * self.width + x] or KINDS[self:letter(x, y)].ground
end

-- Whether the ground of a cell is walked.
function MapGrid:isOpen(x, y)
  local coll = KINDS[self:letter(x, y)].coll or WALK
  return coll == WALK or coll == TALL
end

-- The cells a thing stands on.  `things` is src/MapThings.lua.
function MapGrid:solids(things) return StandingThings.solids(self.place, self.width, things) end

-- Nobody goes on a POKéMON's back from a high floor: there would be no way up.
function MapGrid:isUnderHigh(x, y)
  for _, way in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
    if floorOf(KINDS[self:letter(x + way[1], y + way[2])]) > LAND then return true end
  end
  return false
end

-- What a cell does: { coll, elev, behavior }.
function MapGrid:cell(x, y, solids)
  local kind, taken = KINDS[self:letter(x, y)], solids[y * self.width + x]
  if taken then
    local free = taken ~= true
    return { coll = free and WALK or SOLID, elev = floorOf(kind), behavior = free and taken or PLAIN }
  end
  local coll = kind.coll or WALK
  if kind.ground == "pool" and self:isUnderHigh(x, y) then coll = SOLID end
  return { coll = coll, elev = kind.elev or LAND, behavior = kind.behavior or PLAIN }
end

return MapGrid
