-- The stairs of SPROUT TOWER, seen from their side as those of Kanto's big
-- houses: planks between two lacquered rails that go up to the next floor, and
-- the well in the floor where they come out.
--
-- All are entered from the cell of their door, the middle one of the column
-- where they begin (the first one, of a well), and take the next column.
-- They are drawn going to the right.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local TowerStairs = {}

local INK = Parts.INK
local WOOD = { { 255, 239, 189 }, { 239, 206, 140 }, { 214, 173, 107 }, { 173, 123, 74 }, { 123, 82, 57 } }
local LACQUER = { { 239, 140, 107 }, { 206, 90, 66 }, { 156, 57, 49 } }
local BRASS = { { 255, 239, 156 }, { 222, 173, 66 } }
local DARK = { { 82, 57, 66 }, { 57, 41, 57 }, { 33, 24, 41 } }

local SHADOW = { 181, 173, 107 }

local CELL = 16
local FIRST, STEP = 8, 4 -- pixels: where the planks begin, and how wide each is
local BACK, FRONT, FOOT = 22, 37, 46 -- lines of the two rails where they begin, and of the floor
local WELL = { high = 32, rail = 18, beam = 27 }

-- A canvas that draws from right to left.
local function mirrored(c, width)
  local own = {}
  function own.box(_, rgb, x, y, w, h) c:box(rgb, width - x - w, y, w, h) end
  function own.dot(_, rgb, x, y) c:dot(rgb, width - 1 - x, y) end
  return own
end

-- How much higher the stairs are in a column.
local function rise(x) return math.floor(math.max(0, x - FIRST) / 2) end

-- A post with a brass ball on it, where a rail begins.
local function newel(c, x, y, foot)
  c:box(INK, x, y + 3, 5, foot - y - 2)
  c:box(LACQUER[1], x + 1, y + 4, 1, foot - y - 4)
  c:box(LACQUER[2], x + 2, y + 4, 1, foot - y - 4)
  c:box(LACQUER[3], x + 3, y + 4, 1, foot - y - 4)
  c:box(INK, x, y, 5, 4)
  c:box(BRASS[2], x + 1, y, 3, 3)
  c:box(BRASS[1], x + 1, y, 2, 1)
end

local function rail(c, y, to)
  for x = FIRST, to - 1 do
    local top = y - rise(x)
    c:box(INK, x, top - 1, 1, 5)
    c:box(LACQUER[1], x, top, 1, 1)
    c:box(LACQUER[2], x, top + 1, 1, 1)
    c:box(LACQUER[3], x, top + 2, 1, 1)
  end
end

local function planks(c, to)
  for x = FIRST, to - 1 do
    local at = (x - FIRST) % STEP
    local tone = at == 0 and WOOD[1] or at == STEP - 1 and WOOD[5] or WOOD[2]
    local first = x - at
    c:box(tone, x, BACK - rise(first) + 3, 1, FRONT - BACK - 2)
    c:box(at == STEP - 1 and WOOD[5] or WOOD[4], x, BACK - rise(first) + 3, 1, 2)
  end
end

-- What is below the rail in front: short bars, the ends of the planks, and
-- the boards that close it down to the floor.
local function side(c, to)
  for x = FIRST, to - 1 do
    local at, top = (x - FIRST) % STEP, FRONT - rise(x) + 4
    local ends = FRONT - rise(x - at) + 8
    c:box(WOOD[4], x, ends, 1, math.max(0, FOOT - ends))
    if at == STEP - 1 then c:box(WOOD[5], x, ends, 1, math.max(0, FOOT - ends)) end
    c:box(at < 2 and WOOD[1] or INK, x, top, 1, math.max(0, math.min(ends, FOOT) - top))
    if ends < FOOT then c:box(at == STEP - 1 and INK or WOOD[5], x, ends, 1, 1) end
    c:box(INK, x, FOOT, 1, 1)
  end
end

-- Two logs that hold the end of the stairs, as those that divide the floors.
local function logs(c, left)
  for x = left, left + CELL - 1, 8 do
    c:box(INK, x, 1, 8, FOOT)
    c:box(INK, x + 1, 0, 6, 1)
    c:box(WOOD[1], x + 1, 1, 6, 5)
    c:box(WOOD[3], x + 2, 2, 4, 3)
    c:box(WOOD[1], x + 1, 7, 1, FOOT - 7)
    c:box(WOOD[2], x + 2, 7, 2, FOOT - 7)
    c:box(WOOD[3], x + 4, 7, 2, FOOT - 7)
    c:box(WOOD[4], x + 6, 7, 1, FOOT - 7)
    c:box(WOOD[5], x + 1, FOOT - 3, 6, 3)
  end
end

-- `held`: its end is seen, a column further, and not past the room's edge.
local function up(toLeft, held)
  local wide = held and 3 * CELL or 2 * CELL
  return function()
    return Picture.draw(wide, 3 * CELL, function(c)
      local on = toLeft and mirrored(c, wide) or c
      planks(on, 2 * CELL)
      rail(on, BACK, 2 * CELL)
      side(on, 2 * CELL)
      rail(on, FRONT, 2 * CELL)
      newel(on, FIRST - 3, BACK - 7, BACK + 4)
      newel(on, FIRST - 3, FRONT - 7, FOOT)
      if held then logs(c, toLeft and 0 or 2 * CELL) end
      on:box(SHADOW, FIRST - 2, FOOT + 1, wide - FIRST + 2, 1)
    end)
  end
end

-- The planks that go down into the dark, each one lower than the last.
local DOWN = { WOOD[1], WOOD[2], WOOD[3], WOOD[4], WOOD[5] }

local function pit(c, right)
  c:box(INK, FIRST, 0, right - FIRST, WELL.rail + 1)
  c:box(DARK[1], FIRST, 1, right - FIRST, 6)
  c:box(DARK[2], FIRST, 7, right - FIRST, 4)
  c:box(DARK[3], FIRST, 11, right - FIRST, WELL.rail - 10)
  for i, tone in ipairs(DOWN) do
    local x, top = FIRST + (i - 1) * STEP, 1 + (i - 1) * 3
    c:box(tone, x, top, STEP - 1, WELL.rail - top)
    c:box(DOWN[math.max(1, i - 1)], x, top, STEP - 1, 2)
    c:box(INK, x + STEP - 1, top, 1, WELL.rail - top)
  end
end

local function balustrade(c, right)
  c:box(INK, FIRST - 2, WELL.rail - 1, right - FIRST + 2, WELL.high - WELL.rail)
  c:box(LACQUER[1], FIRST - 2, WELL.rail, right - FIRST + 1, 1)
  c:box(LACQUER[2], FIRST - 2, WELL.rail + 1, right - FIRST + 1, 1)
  c:box(LACQUER[3], FIRST - 2, WELL.rail + 2, right - FIRST + 1, 1)
  for x = FIRST + 3, right - 3, STEP do c:box(WOOD[1], x, WELL.rail + 4, 2, WELL.beam - WELL.rail - 5) end
  c:box(WOOD[3], FIRST - 2, WELL.beam, right - FIRST + 1, 2)
  c:box(WOOD[1], FIRST - 2, WELL.beam, right - FIRST + 1, 1)
end

local function down(toLeft)
  local wide = 2 * CELL
  return function()
    return Picture.draw(wide, WELL.high, function(c)
      local on = toLeft and mirrored(c, wide) or c
      pit(on, wide)
      -- The rail at its far end, which comes towards us.
      on:box(INK, wide - 5, 0, 5, WELL.rail)
      on:box(LACQUER[1], wide - 4, 0, 1, WELL.rail)
      on:box(LACQUER[2], wide - 3, 0, 1, WELL.rail)
      on:box(LACQUER[3], wide - 2, 0, 1, WELL.rail)
      balustrade(on, wide)
      newel(on, FIRST - 4, WELL.rail - 6, WELL.beam + 3)
    end)
  end
end

local RIGHT, LEFT = { ".#", ".#", ".#" }, { "#.", "#.", "#." }

-- `pieces`: those of src/Furniture.lua.
function TowerStairs.add(pieces)
  pieces.railsUpRight = { draw = up(false, false), high = 3, flat = true, solid = RIGHT }
  pieces.railsUpLeft = { draw = up(true, false), high = 3, flat = true, solid = LEFT }
  pieces.heldUpRight = { draw = up(false, true), high = 3, flat = true, solid = { ".##", ".##", ".##" } }
  pieces.heldUpLeft = { draw = up(true, true), high = 3, flat = true, solid = { "##.", "##.", "##." } }
  pieces.wellRight = { draw = down(false), high = 2, flat = true, solid = { ".#", ".#" } }
  pieces.wellLeft = { draw = down(true), high = 2, flat = true, solid = { "#.", "#." } }
  return pieces
end

return TowerStairs
