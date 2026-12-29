-- The ways from a floor of Olivine City's lighthouse to another: steps of
-- white stone between rails of brass, up to the light or down a well, and the
-- holes where the boards gave in.  Each stands on one cell, that of its door.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "LighthouseTones")

local LighthouseStairs = {}

local CELL = 16
local STEPS = { T.LIME[1], T.LIME[2], T.LIME[3], T.LIME[4], T.IRON[1], T.IRON[2] }

local function step(c, tone, x, y, w)
  c:box(STEPS[tone], x, y, w, 3)
  c:box(T.BLUE[tone < 4 and 3 or 4], x, y + 3, w, 1)
end

-- A post of brass with its ball, `high` lines.
local function post(c, x, y, high)
  c:box(T.INK, x, y + 1, 4, high - 1)
  c:box(T.INK, x + 1, y, 2, 1)
  c:box(T.GOLD[1], x + 1, y + 1, 1, high - 2)
  c:box(T.GOLD[3], x + 2, y + 1, 1, high - 2)
end

-- Up, higher than its cell, and flat as the way down: who stands on a stair
-- would lose the head behind its upper half.
local function up()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(T.INK, 1, 6, 14, 26)
    for i = 0, 5 do step(c, math.max(1, 5 - i), 3, 7 + i * 4, 10) end
    c:box(T.LIME[1], 2, 7, 1, 24)
    c:box(T.LIME[4], 13, 7, 1, 24)
    post(c, 0, 2, 30)
    post(c, 12, 2, 30)
    c:box(T.INK, 0, 30, CELL, 1)
  end)
end

-- Down: the well, the deeper the darker, with a rail behind it.
local function down()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(T.INK, 0, 14, CELL, 18)
    c:box(T.DARK[3], 1, 15, 14, 16)
    for i = 0, 3 do step(c, 1 + i, 2 + math.floor(i / 2), 27 - i * 4, 12 - math.floor(i / 2) * 2) end
    c:box(T.INK, 0, 8, CELL, 4)
    c:box(T.GOLD[1], 1, 9, 14, 1)
    c:box(T.GOLD[3], 1, 10, 14, 1)
    post(c, 0, 6, 12)
    post(c, 12, 6, 12)
  end)
end

-- Boards that broke, seen from above: `EDGE` says how far each one still
-- goes, from the upper side and from the lower one.
local EDGE = { { 3, 2 }, { 5, 3 }, { 2, 4 }, { 4, 2 }, { 3, 5 }, { 6, 3 }, { 3, 2 }, { 4, 4 } }
local FROM, TO = 3, 27 -- not up to the wall
local function hole()
  return Picture.draw(CELL * 2, CELL, function(c)
    for x = FROM, TO do
      local edge = EDGE[math.floor(x / 4) + 1]
      local first, last = edge[1] + x % 2, CELL - 1 - edge[2]
      local isEnd = x % 4 == 0 or x == FROM or x == TO
      c:box(T.WOOD[4], x, first - 2, 1, last - first + 4)
      c:box(T.WOOD[1], x, first - 2, 1, 1)
      c:box(isEnd and T.DARK[2] or T.DARK[3], x, first, 1, last - first + 1)
      c:box(T.DARK[2], x, last - 2, 1, 2)
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function LighthouseStairs.add(pieces)
  pieces.lighthouseUp = { draw = up, high = 2, flat = true }
  pieces.lighthouseDown = { draw = down, high = 2, flat = true }
  pieces.brokenBoards = { draw = hole, high = 1, flat = true }
  return pieces
end

return LighthouseStairs
