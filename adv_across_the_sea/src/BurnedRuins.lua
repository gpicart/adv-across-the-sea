-- What the fire left on the floor of the BURNED TOWER (src/BurnedPlan.lua):
-- heaps of ash with beams, boards and tiles of the roof in them, the stumps of
-- its posts, and two lanterns of stone at the back.  It is one picture, from
-- the back to the front, so that a heap goes on into the next one.
local folder = (...):gsub("[^.]+$", "")
local BurnedPlan = require(folder .. "BurnedPlan")
local BurnedWood = require(folder .. "BurnedWood")
local GymRoom = require(folder .. "GymRoom")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local BurnedRuins = {}

local CELL = 16
local INK, CHAR, ASH = BurnedWood.INK, BurnedWood.CHAR, BurnedWood.ASH
local SOLID = "%=|L"
local SHADE = 4 -- lines of floor below them
local STONE = { { 198, 189, 189 }, { 156, 148, 156 }, { 107, 99, 115 } }

-- What is in a heap, in its cell: from (0, 0), the floor being line 15.
local FINDS = {
  function(c, x, y) BurnedWood.beam(c, x + 1, y + 11, x + 14, y - 1, 6, 0.65) end,
  function(c, x, y)
    BurnedWood.beam(c, x + 13, y + 11, x + 3, y - 3, 3, 0.4)
    BurnedWood.beam(c, x + 2, y + 9, x + 14, y + 2, 4, 0.5)
  end,
  function(c, x, y) BurnedWood.tiles(c, { { x + 2, y - 1 }, { x + 8, y }, { x + 5, y + 4 } }) end,
  function(c, x, y)
    BurnedWood.post(c, x + 4, y + 10, 8, 17, x + y)
    BurnedWood.beam(c, x + 1, y + 13, x + 14, y + 9, 3, 0.3)
  end,
  function(c, x, y)
    BurnedWood.beam(c, x + 1, y + 2, x + 14, y + 4, 4, 0.3)
    BurnedWood.beam(c, x + 15, y + 10, x + 2, y + 8, 4, 0.75)
  end,
}

local KINDS = #FINDS + 3 -- the others are only ash

-- The line where a heap ends above, at a pixel of the row of cells `y`.
local function crest(c, x, y)
  local cell, across = math.floor(x / CELL), x % CELL
  local fall = 0
  if not c:is("%", cell - 1, y) then fall = math.max(fall, 7 - across) end
  if not c:is("%", cell + 1, y) then fall = math.max(fall, across - 8) end
  local top = c:is("%", cell, y - 1) and 0 or 3
  return y * CELL + top + math.floor(fall * fall / 6)
    + math.floor(Pixels.rough(x, y, 7) * 3 + 0.5)
end

-- Ash above, and coal at its foot.
local function heap(c, y, x)
  local foot = (y + 1) * CELL - 1
  for column = x * CELL, x * CELL + CELL - 1 do
    local top = crest(c, column, y)
    for line = top, foot do
      local down = line - top + math.floor(Pixels.chance(math.floor(column / 3), math.floor(line / 2), 6) * 4)
      local tone = down < 3 and ASH[2] or down < 9 and ASH[3] or CHAR[2]
      local speck = Pixels.chance(math.floor(column / 2), line, 13)
      if down > 3 and speck > 0.9 then tone = ASH[2] elseif down < 9 and speck < 0.08 then tone = CHAR[2] end
      c:dot((line == top or line == foot) and INK or line == top + 1 and ASH[1] or tone, column, line)
    end
  end
  if not c:is("%", x - 1, y) then c:box(INK, x * CELL, foot - 4, 1, 4) end
  if not c:is("%", x + 1, y) then c:box(INK, x * CELL + CELL - 1, foot - 4, 1, 4) end
end

-- Some coal that rolled down it.
local function coal(c, left, top, seed)
  for i = 1, 3 do
    local x = left + 1 + math.floor(Pixels.chance(i, seed, 11) * 10)
    local y = top + 9 + math.floor(Pixels.chance(seed, i, 12) * 3)
    c:boxes({ { INK, 0, 0, 5, 4 }, { CHAR[2], 1, 1, 3, 2 }, { CHAR[1], 1, 1, 2, 1 } }, x, y)
  end
end

local function posts(c, left, top, x)
  for i = 0, 1 do
    local seed = x * 2 + i
    BurnedWood.post(c, left + i * 8, top + CELL - 1, 8, 17 + math.floor(Pixels.chance(seed, 2, 3) * 8), seed)
  end
end

-- A beam that goes away from us, burnt at some places.
local function lying(c, left, top, y)
  for line = 0, CELL - 1 do
    local isBurnt = Pixels.rough(top + line, 31, 26) > -0.2
    local tones = isBurnt and CHAR or BurnedWood.OLD
    c:boxes({ { INK, 3, line, 10, 1 }, { tones[2], 4, line, 8, 1 }, { tones[1], 4, line, 2, 1 },
      { tones[3], 10, line, 2, 1 } }, left, top)
    if isBurnt and (top + line) % 6 == 0 then c:box(CHAR[3], left + 6, top + line, 5, 1) end
  end
  if y % 3 == 0 then c:box(CHAR[1], left + 4, top + 4, 8, 2) end
end

local function lantern(c, left, top)
  c:boxes({ { INK, 2, 10, 12, 6 }, { STONE[2], 3, 11, 10, 4 }, { STONE[1], 3, 11, 10, 1 }, { INK, 4, 1, 8, 10 },
    { STONE[2], 5, 1, 6, 9 }, { STONE[1], 5, 1, 2, 9 }, { STONE[3], 9, 1, 2, 9 }, { INK, 1, -9, 14, 11 },
    { STONE[2], 2, -8, 12, 9 }, { STONE[1], 2, -8, 2, 9 }, { STONE[3], 12, -8, 2, 9 }, { INK, 5, -6, 6, 6 },
    { CHAR[2], 6, -5, 4, 4 }, { INK, 0, -12, 16, 4 }, { STONE[1], 1, -11, 14, 1 }, { STONE[2], 1, -10, 14, 1 },
    { INK, 3, -15, 10, 3 }, { STONE[1], 4, -14, 8, 2 }, { CHAR[1], 8, -14, 4, 2 }, { INK, 6, -18, 4, 3 },
    { STONE[2], 7, -17, 2, 2 } }, left, top)
end

local function shadows(c)
  c:cells(SOLID, function(x, y, left, top)
    if c:is(".", x, y + 1) then c:box(Picture.SHADOW, left, top + CELL, CELL, SHADE) end
  end)
end

-- Nothing is over the floor but what stands on the cell below it.
local function trim(c)
  for at in pairs(c.pixels) do
    local x, y = math.floor(at % c.width / CELL), math.floor(at / c.width / CELL)
    local isShade = c.pixels[at] == Picture.color(Picture.SHADOW)
    if not isShade and not c:is(SOLID, x, y) and not c:is(SOLID, x, y + 1) then c.pixels[at] = nil end
  end
end

local function find(c, x, y, left, top)
  coal(c, left, top, x * 7 + y)
  local isAlone = not c:is("%", x - 1, y) and not c:is("%", x + 1, y)
  local kind = FINDS[(x * 3 + y * 2) % (isAlone and #FINDS or KINDS) + 1]
  if kind then kind(c, left, top) end
end

function BurnedRuins.draw()
  local c = GymRoom.new(BurnedPlan)
  shadows(c)
  c:cells(SOLID, function(x, y, left, top)
    local letter = BurnedPlan:letter(x, y)
    if letter == "=" then
      posts(c, left, top, x)
    elseif letter == "|" then
      lying(c, left, top, y)
    elseif letter == "L" then
      lantern(c, left, top)
    else
      heap(c, y, x)
      find(c, x, y, left, top)
    end
  end)
  trim(c)
  return { width = c.width, height = c.height, pixels = c.pixels }
end

-- `pieces`: those of src/Furniture.lua.
function BurnedRuins.add(pieces)
  pieces.burnedRuins = { draw = BurnedRuins.draw, high = #BurnedPlan.rows, solid = BurnedPlan:solids() }
  return pieces
end

return BurnedRuins
