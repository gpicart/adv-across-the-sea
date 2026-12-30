-- The stairs from one floor to another in Johto's towers and big houses, seen
-- from their side as Kanto's: planks between two rails that go up to the next
-- floor, and the well in the floor where they come out.  These are SPROUT
-- TOWER's; src/SideStairs.lua has the same ones in the colours of the others.
--
-- All are entered from the cell of their door, the middle one of the column
-- before them (the first one, of a well), and stand in the next column: only
-- their posts reach the door's cell, past the feet of who is there.
-- They are drawn going to the right.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local TowerStairs = {}

local INK = Parts.INK
local SPROUT = {
  steps = { { 255, 239, 189 }, { 239, 206, 140 }, { 214, 173, 107 }, { 173, 123, 74 }, { 123, 82, 57 } },
  rail = { { 239, 140, 107 }, { 206, 90, 66 }, { 156, 57, 49 } },
  ball = { { 255, 239, 156 }, { 222, 173, 66 } },
  dark = { { 82, 57, 66 }, { 57, 41, 57 }, { 33, 24, 41 } },
  shadow = { 181, 173, 107 },
}

local CELL = 16
local FIRST, WIDE = CELL, 2 * CELL -- pixels: where the planks begin, and where they end
local STEP = 4 -- how wide each plank is
local BACK, FRONT, FOOT = 22, 37, 46 -- lines of the two rails where they begin, and of the floor
local WELL = { high = 32, rail = 18, beam = 27, steps = 4, wide = 3, fall = 4 }

-- A canvas that draws from right to left.
local function mirrored(c, width)
  local own = {}
  function own.box(_, rgb, x, y, w, h) c:box(rgb, width - x - w, y, w, h) end
  function own.dot(_, rgb, x, y) c:dot(rgb, width - 1 - x, y) end
  return own
end

-- How much higher the stairs are in a column.
local function rise(x) return math.floor(math.max(0, x - FIRST) * 3 / 4) end

-- A post with a ball on it, where a rail begins.
local function newel(c, dye, x, y, foot)
  c:box(INK, x, y + 3, 5, foot - y - 2)
  for i, tone in ipairs(dye.rail) do c:box(tone, x + i, y + 4, 1, foot - y - 4) end
  c:box(INK, x, y, 5, 4)
  c:box(dye.ball[2], x + 1, y, 3, 3)
  c:box(dye.ball[1], x + 1, y, 2, 1)
end

local function rail(c, dye, y)
  for x = FIRST, WIDE - 1 do
    local top = y - rise(x)
    c:box(INK, x, top - 1, 1, 5)
    for i, tone in ipairs(dye.rail) do c:box(tone, x, top + i - 1, 1, 1) end
  end
end

local function planks(c, dye)
  for x = FIRST, WIDE - 1 do
    local at = (x - FIRST) % STEP
    local isEdge, top = at == STEP - 1, BACK - rise(x - at) + 3
    c:box(dye.steps[at == 0 and 1 or isEdge and 5 or 2], x, top, 1, FRONT - BACK - 2)
    c:box(dye.steps[isEdge and 5 or 4], x, top, 1, 2)
  end
end

-- What is below the rail in front: short bars, the ends of the planks, and
-- the boards that close it down to the floor.
local function side(c, dye)
  for x = FIRST, WIDE - 1 do
    local at, top = (x - FIRST) % STEP, FRONT - rise(x) + 4
    local isEdge, ends = at == STEP - 1, FRONT - rise(x - at) + 8
    c:box(dye.steps[isEdge and 5 or 4], x, ends, 1, math.max(0, FOOT - ends))
    c:box(at < 2 and dye.steps[1] or INK, x, top, 1, math.max(0, math.min(ends, FOOT) - top))
    if ends < FOOT then c:box(isEdge and INK or dye.steps[5], x, ends, 1, 1) end
    c:box(INK, x, FOOT, 1, 1)
  end
end

-- Two logs that hold the end of the stairs, as those that divide the floors.
local function logs(c, dye, left)
  for x = left, left + CELL - 1, 8 do
    c:box(INK, x, 1, 8, FOOT)
    c:box(INK, x + 1, 0, 6, 1)
    c:box(dye.steps[1], x + 1, 1, 6, 5)
    c:box(dye.steps[3], x + 2, 2, 4, 3)
    c:box(dye.steps[1], x + 1, 7, 1, FOOT - 7)
    c:box(dye.steps[2], x + 2, 7, 2, FOOT - 7)
    c:box(dye.steps[3], x + 4, 7, 2, FOOT - 7)
    c:box(dye.steps[4], x + 6, 7, 1, FOOT - 7)
    c:box(dye.steps[5], x + 1, FOOT - 3, 6, 3)
  end
end

-- A post in the last column, up to the last plank, that holds it too.
local function post(c, dye)
  local left, top = WIDE - 5, BACK - rise(WIDE - 1) - 1
  c:box(INK, left, top, 5, FOOT - top + 1)
  for i, tone in ipairs({ 1, 2, 4 }) do c:box(dye.steps[tone], left + i, top + 1, 1, FOOT - top - 1) end
  c:box(dye.rail[2], left + 1, top + 1, 3, 3)
  c:box(dye.rail[1], left + 1, top + 1, 3, 1)
  c:box(dye.steps[5], left + 1, FOOT - 3, 3, 3)
end

-- `held`: what is seen to hold their end, "logs" a column further or a "post".
-- Without it they end at a wall or at the room's edge.
local function up(dye, toLeft, held)
  local wide = held == "logs" and WIDE + CELL or WIDE
  return function()
    return Picture.draw(wide, 3 * CELL, function(c)
      local on = toLeft and mirrored(c, wide) or c
      planks(on, dye)
      rail(on, dye, BACK)
      side(on, dye)
      rail(on, dye, FRONT)
      newel(on, dye, FIRST - 3, BACK - 7, BACK + 4)
      newel(on, dye, FIRST - 3, FRONT - 7, FOOT)
      if held == "logs" then logs(c, dye, toLeft and 0 or WIDE) end
      if held == "post" then post(on, dye) end
      on:box(dye.shadow, FIRST - 2, FOOT + 1, wide - FIRST + 2, 1)
    end)
  end
end

-- The dark, and the planks that go down into it, each one lower than the last.
local function pit(c, dye)
  local wide = WIDE - FIRST
  c:box(INK, FIRST, 0, wide, WELL.rail + 1)
  c:box(dye.dark[1], FIRST, 1, wide, 6)
  c:box(dye.dark[2], FIRST, 7, wide, 4)
  c:box(dye.dark[3], FIRST, 11, wide, WELL.rail - 10)
  for i = 0, WELL.steps - 1 do
    local x, top = FIRST + i * WELL.wide, 1 + i * WELL.fall
    c:box(dye.steps[i + 1], x, top, WELL.wide - 1, WELL.rail - top)
    c:box(dye.steps[math.max(1, i)], x, top, WELL.wide - 1, 2)
    c:box(INK, x + WELL.wide - 1, top, 1, WELL.rail - top)
  end
end

local function balustrade(c, dye)
  local left, wide = FIRST - 2, WIDE - FIRST + 1
  c:box(INK, left, WELL.rail - 1, wide + 1, WELL.high - WELL.rail)
  for i, tone in ipairs(dye.rail) do c:box(tone, left, WELL.rail + i - 1, wide, 1) end
  for x = FIRST + 3, WIDE - 3, STEP do c:box(dye.steps[1], x, WELL.rail + 4, 2, WELL.beam - WELL.rail - 5) end
  c:box(dye.steps[3], left, WELL.beam, wide, 2)
  c:box(dye.steps[1], left, WELL.beam, wide, 1)
end

local function down(dye, toLeft)
  return function()
    return Picture.draw(WIDE, WELL.high, function(c)
      local on = toLeft and mirrored(c, WIDE) or c
      pit(on, dye)
      -- The rail at its far end, which comes towards us.
      on:box(INK, WIDE - 5, 0, 5, WELL.rail)
      for i, tone in ipairs(dye.rail) do on:box(tone, WIDE - 5 + i, 0, 1, WELL.rail) end
      balustrade(on, dye)
      newel(on, dye, FIRST - 3, WELL.rail - 6, WELL.beam + 3)
    end)
  end
end

local RIGHT, LEFT = { ".#", ".#", ".#" }, { "#.", "#.", "#." }

local function flat(draw, solid) return { draw = draw, high = #solid, flat = true, solid = solid } end

-- Those of another house: `name` and "UpLeft", "UpLeftPost", "DownLeft", or
-- the same to the right.
function TowerStairs.dyed(pieces, name, dye)
  for way, solid in pairs({ Left = LEFT, Right = RIGHT }) do
    local toLeft = way == "Left"
    pieces[name .. "Up" .. way] = flat(up(dye, toLeft), solid)
    pieces[name .. "Up" .. way .. "Post"] = flat(up(dye, toLeft, "post"), solid)
    pieces[name .. "Down" .. way] = flat(down(dye, toLeft), { solid[1], solid[2] })
  end
end

-- `pieces`: those of src/Furniture.lua.
function TowerStairs.add(pieces)
  pieces.railsUpRight = flat(up(SPROUT, false), RIGHT)
  pieces.railsUpLeft = flat(up(SPROUT, true), LEFT)
  pieces.heldUpRight = flat(up(SPROUT, false, "logs"), { ".##", ".##", ".##" })
  pieces.heldUpLeft = flat(up(SPROUT, true, "logs"), { "##.", "##.", "##." })
  pieces.wellRight = flat(down(SPROUT, false), { ".#", ".#" })
  pieces.wellLeft = flat(down(SPROUT, true), { "#.", "#." })
  return pieces
end

return TowerStairs
