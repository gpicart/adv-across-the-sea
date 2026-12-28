-- The stairs under Goldenrod City, all of them seen from below: those that go
-- up, into the wall or to the roof, and the wells that go down, with a rail
-- around them.  Of iron where nobody goes, and of stone in the way under the
-- street.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local UndergroundStairs = {}

local CELL = 16
local INK, STEEL, GOLD, NIGHT, TEAL, CREAM = T.INK, T.STEEL, T.GOLD, T.NIGHT, T.TEAL, T.CREAM
-- Of each: its steps from the light to the shade, what holds them up, and its
-- rails.
local STONE = { steps = { { 247, 243, 236 }, { 232, 226, 219 }, { 210, 204, 204 }, { 180, 175, 184 },
  { 143, 140, 158 }, { 107, 106, 132 }, { 77, 78, 107 } }, riser = STEEL[4], rail = TEAL }
local IRON = { steps = { STEEL[2], { 183, 190, 210 }, STEEL[3], { 134, 142, 170 }, STEEL[4], { 92, 98, 132 },
  STEEL[5] }, riser = NIGHT[1], rail = GOLD }

-- A step: the yellow edge one sees first, where one treads, and its riser.
local function step(c, kind, tone, x, y, w)
  c:box(kind.steps[tone], x, y, w, 3)
  c:box(tone < 5 and GOLD[2] or GOLD[3], x, y + 3, w, 1)
  c:box(kind.riser, x, y + 4, w, 1)
end

-- A rail downwards, two pixels and its outline.
local function rail(c, tones, x, y, h)
  c:box(INK, x - 1, y, 4, h)
  c:box(tones[1], x, y + 1, 1, h - 2)
  c:box(tones[3], x + 1, y + 1, 1, h - 2)
end

local function post(c, tones, x, y)
  T.round(c, tones, x, y, 5, 9)
end

-- Up: `wide` cells, `high` lines from its top to its foot.  The higher, the
-- darker.
local function rising(c, kind, wide, y, high)
  local w = wide * CELL
  c:box(INK, 0, y, w, high)
  local count = math.floor((high - 1) / 5)
  for i = 0, count - 1 do
    local tone = math.min(#kind.steps, 1 + math.floor((count - 1 - i) * 6 / math.max(count - 1, 1)))
    step(c, kind, tone, 3, y + high - (count - i) * 5, w - 6)
  end
  rail(c, kind.rail, 1, y + 2, high - 6)
  rail(c, kind.rail, w - 3, y + 2, high - 6)
  post(c, kind.rail, 0, y + high - 10)
  post(c, kind.rail, w - 5, y + high - 10)
end

local ARROW = { "...w...", "..www..", ".wwwww.", "...w...", "...w..." }

-- A plate over the stairs, with an arrow and, if there is room, a word.
local function plate(c, x, y, w, word, isUp)
  T.round(c, { TEAL[1], TEAL[2], TEAL[3] }, x, y, w, 10)
  local arrow = {}
  for i = 1, #ARROW do arrow[i] = ARROW[isUp and i or #ARROW + 1 - i] end
  if not word then return T.stamp(c, arrow, { w = T.WHITE }, x + math.floor((w - 7) / 2), y + 2) end
  T.stamp(c, arrow, { w = T.WHITE }, x + 1, y + 2)
  T.write(c, word, T.WHITE, x + 9, y + 2)
end

-- Up through an opening in the wall, four cells high from its top.
local function upInWall(kind, wide, word)
  return Picture.draw(wide * CELL, CELL * 4, function(c)
    c:box(INK, 0, 3, wide * CELL, 10)
    rising(c, kind, wide, 12, 52)
    if wide > 1 then plate(c, 1, 3, wide * CELL - 2, word, true) else plate(c, 2, 3, 12, nil, true) end
  end)
end

-- Up to the roof, in the middle of a floor.
local function upInFloor(kind, wide, word)
  return Picture.draw(wide * CELL, CELL * 2, function(c)
    rising(c, kind, wide, 6, 26)
    plate(c, 0, 0, wide * CELL, word, true)
  end)
end

-- Down: the well, the further the darker, and the rail on its three sides.
local function falling(c, kind, x, y, w, high)
  c:box(INK, x, y, w, high)
  c:box(NIGHT[3], x + 2, y + 2, w - 4, high - 2)
  local count = math.floor((high - 4) / 5)
  for i = 0, count - 1 do
    local inset = 2 + math.floor(i / 2)
    step(c, kind, math.min(#kind.steps, 1 + math.floor(i * 6 / math.max(count - 1, 1))), x + inset,
      y + high - 5 - i * 5, w - inset * 2)
  end
end

local function down(kind, wide)
  local w = wide * CELL
  return Picture.draw(w, CELL * 2, function(c)
    falling(c, kind, 1, 3, w - 2, 29)
    c:box(INK, 0, 0, w, 6)
    c:box(kind.rail[2], 1, 1, w - 2, 3)
    c:box(kind.rail[1], 1, 1, w - 2, 1)
    c:box(kind.rail[3], 1, 4, w - 2, 1)
    rail(c, kind.rail, 1, 4, 26)
    rail(c, kind.rail, w - 3, 4, 26)
    post(c, kind.rail, 0, 23)
    post(c, kind.rail, w - 5, 23)
  end)
end

local LEAF = { o = { 49, 90, 78 }, L = { 186, 230, 138 }, m = { 122, 196, 98 }, d = { 74, 152, 86 },
  p = { 238, 118, 146 }, P = { 255, 206, 216 }, y = { 246, 196, 74 }, Y = { 255, 240, 160 } }
-- Small bushes, one over another, and one in two with flowers.
local BUSHES = {
  "oooLLmoooooLLmoo", "ooLLmmdoooLPPmdo", "oLLmmmddoLPppmdd", "oLmmLmddoLmpmLdd", "ommmmmddommmmPPd",
  "odmmdmddodmdmppd", "ooddddooooddddoo", "LmooooLLLmooooLL", "mmdooLLYYmdooLLm", "mmddoLYyymddoLmm",
  "Lmddommmymddommm", "mmddodmYYmddodmm", "mdddooyymdddoodm", "ddooooodddoooood",
}

-- Low walls of stone filled with flowers.
local function bed(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(CREAM[1], x + 1, y + 1, w - 2, h - 2)
  c:box(CREAM[3], x + 1, y + h - 7, w - 2, 6)
  c:box(CREAM[2], x + 2, y + h - 6, w - 4, 4)
  c:box(INK, x + 3, y + 3, w - 6, h - 12)
  for line = 0, h - 15 do
    for column = 0, w - 9 do
      local row, at = BUSHES[(y + line) % #BUSHES + 1], (x + column) % 16 + 1
      c:dot(LEAF[row:sub(at, at)], x + 4 + column, y + 4 + line)
    end
  end
end

-- The way down from a hall by the street: a well two cells wide between
-- flowers, `wide` by `high` cells.
local function grandDown(wide, high)
  local w, h = wide * CELL, high * CELL
  local side = (w - CELL * 2) / 2
  return Picture.draw(w, h, function(c)
    bed(c, 0, 0, w, 20)
    bed(c, 0, 12, side, h - 12)
    bed(c, w - side, 12, side, h - 12)
    for _, x in ipairs({ 1, w - side + 1 }) do c:box(CREAM[1], x, 12, side - 2, 3) end
    falling(c, STONE, side - 1, 17, CELL * 2 + 2, h - 17)
    rail(c, STONE.rail, side + 1, 20, h - 26)
    rail(c, STONE.rail, w - side - 3, 20, h - 26)
    post(c, STONE.rail, side - 1, h - 11)
    post(c, STONE.rail, w - side - 4, h - 11)
    plate(c, side - 2, 10, CELL * 2 + 4, "SHOPS", false)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function UndergroundStairs.add(pieces)
  pieces.streetUp = { draw = function() return upInWall(STONE, 2, "EXIT") end, high = 4, flat = true,
    solid = { "..", "..", "##" } }
  pieces.streetUpFloor = { draw = function() return upInFloor(STONE, 2, "EXIT") end, high = 2, flat = true,
    solid = { "##" } }
  pieces.ironUp = { draw = function() return upInWall(IRON, 1) end, high = 4, flat = true, solid = { ".", ".", "#" } }
  pieces.ironDown = { draw = function() return down(IRON, 1) end, high = 2, flat = true, solid = { "#" } }
  pieces.shopsDown = { draw = function() return grandDown(4, 4) end, high = 4, flat = true,
    solid = { "####", "####", "#..#", "#..#" } }
  pieces.shopsDownWide = { draw = function() return grandDown(6, 4) end, high = 4, flat = true,
    solid = { "######", "######", "##..##", "##..##" } }
  return pieces
end

return UndergroundStairs
