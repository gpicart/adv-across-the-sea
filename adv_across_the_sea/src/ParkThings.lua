-- What stands in a park, on its slabs, as src/MapThings.lua has it: the
-- fountain and the benches are drawn here, in the colours of the towns
-- (src/HouseParts.lua).
local folder = (...):gsub("[^.]+$", "")
local HostTiles = require(folder .. "HostTiles")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local ParkThings = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local STONE = { { 231, 239, 247 }, { 189, 198, 214 }, { 148, 156, 181 } }
local WATER = { { 198, 231, 255 }, { 132, 189, 247 }, { 90, 156, 231 } }
local WOOD = { { 231, 181, 115 }, { 198, 140, 82 }, { 148, 99, 66 } }

local function round(value) return math.floor(value + 0.5) end

-- A disc seen from above and in front: `tone(depth, dx, dy)` by how far from
-- its middle, 0 to 1.
local function disc(c, x, y, wide, high, tone)
  for line = -high, high do
    for column = -wide, wide do
      local depth = math.sqrt((column / wide) ^ 2 + (line / high) ^ 2)
      if depth <= 1 then c:dot(tone(depth, column, line), x + column, y + line) end
    end
  end
end

-- A bowl of stone with water in it, on a foot `deep` pixels high.
local function bowl(c, x, y, wide, high, deep)
  disc(c, x, y + deep, wide, high, function(depth, column)
    return depth > 0.94 and INK or column < -wide * 0.3 and STONE[1] or column < wide * 0.4 and STONE[2] or STONE[3]
  end)
  c:box(INK, x - wide, y, 1, deep)
  c:box(INK, x + wide, y, 1, deep)
  for column = -wide + 1, wide - 1 do
    local tone = column < -wide * 0.3 and STONE[1] or column < wide * 0.4 and STONE[2] or STONE[3]
    c:box(tone, x + column, y, 1, deep)
  end
  disc(c, x, y, wide, high, function(depth, column, line)
    if depth > 0.95 then return INK elseif depth > 0.8 then return STONE[1] elseif depth > 0.72 then return GRAY end
    return (column + line * 3) % 11 < 2 and WATER[1] or line < -high * 0.2 and WATER[3] or WATER[2]
  end)
end

-- What falls from a bowl to the next one, on both sides.
local function fall(c, x, y, reach, drop)
  for step = 0, drop do
    local out = round(reach * math.sqrt(step / drop))
    for _, side in ipairs({ -1, 1 }) do
      c:box(WATER[1], x + side * out, y + step, 2, 2)
      if step % 3 == 0 then c:dot(WHITE, x + side * out, y + step) end
    end
  end
end

-- Two bowls and a jet, three cells wide.
local function fountain()
  return Picture.draw(48, 60, function(c)
    bowl(c, 23, 42, 22, 10, 6)
    c:box(INK, 19, 26, 10, 14)
    c:box(STONE[1], 20, 26, 3, 14)
    c:box(STONE[2], 23, 26, 5, 14)
    bowl(c, 23, 24, 12, 5, 3)
    fall(c, 23, 26, 14, 14)
    fall(c, 23, 6, 7, 17)
    c:box(WATER[2], 22, 6, 3, 18)
    c:box(WATER[1], 23, 3, 1, 21)
    c:box(WHITE, 22, 3, 2, 3)
  end)
end

-- A bench of planks, two cells wide.
local function bench()
  return Picture.draw(32, 20, function(c)
    for _, x in ipairs({ 3, 26 }) do
      c:box(INK, x, 5, 3, 14)
      c:box(GRAY, x + 1, 5, 1, 13)
    end
    for i, y in ipairs({ 0, 5 }) do
      c:box(INK, 1, y, 30, 5)
      c:box(WOOD[1], 2, y + 1, 28, 1)
      c:box(WOOD[i == 1 and 2 or 3], 2, y + 2, 28, 2)
    end
    c:box(INK, 0, 10, 32, 6)
    c:box(WOOD[1], 1, 11, 30, 2)
    c:box(WOOD[2], 1, 13, 30, 2)
  end)
end

local THINGS = {
  fountain = { cells = { 3, 2 }, high = 4, draw = fountain },
  bench = { cells = { 2, 1 }, high = 2, draw = bench },
}

-- The blocks of a thing, on slabs where they had grass or a path.
local function onSlabs(thing)
  local rows = {}
  for y, row in ipairs(thing.blocks) do
    rows[y] = {}
    for x, block in ipairs(row) do rows[y][x] = block and HostTiles.SLABS + block end
  end
  return { cells = thing.cells, blocks = rows, steps = thing.steps }
end

-- `all`: the things of the towns, some of which stand here too.
function ParkThings.add(all)
  for name, thing in pairs(THINGS) do all[name] = thing end
  all.parkSign = onSlabs({ cells = { 1, 1 }, blocks = { { 0x003 } } })
  all.parkGate, all.parkGateLight = onSlabs(all.sideGate), onSlabs(all.gateLightBehind)
  return all
end

return ParkThings
