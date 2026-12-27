-- What stands in the lake before SPROUT TOWER, as src/MapThings.lua has it,
-- in the colours of the towns (src/HouseParts.lua): a bridge of dark planks,
-- the stone it rests on halfway, an islet with a pine, and lanterns of stone.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local PineIsle = require(folder .. "PineIsle")
local Pixels = require(folder .. "Pixels")

local LakeThings = {}

local INK, GRAY = Parts.INK, Parts.GRAY
local PLANK = { { 173, 173, 214 }, { 148, 148, 189 }, { 123, 123, 165 }, { 99, 99, 140 } }
local STONE = { { 214, 214, 222 }, { 189, 189, 206 }, { 156, 156, 181 }, { 123, 123, 156 } }

local CELL = 16
local BRIDGE = { left = 13, w = 38, board = 6, lift = 6 }

local function rail(c, x, h)
  c:box(INK, x, 0, 6, h)
  c:box(PLANK[2], x + 1, 1, 4, h - 2)
  c:box(PLANK[1], x + 1, 1, 1, h - 2)
  c:box(PLANK[4], x + 4, 1, 1, h - 2)
  for _, y in ipairs({ 0, h - 13 }) do
    c:box(INK, x - 1, y, 8, 13)
    c:box(STONE[2], x, y + 1, 6, 4)
    c:box(STONE[1], x, y + 1, 6, 1)
    c:box(STONE[4], x, y + 5, 6, 7)
    c:box(STONE[3], x, y + 5, 3, 7)
  end
end

-- It is lighter in the middle, where it rises.
local function boards(c, h)
  for line = 0, h - 1 do
    local middle = 1 - math.abs(line - h / 2) / (h / 2)
    local seam = line % BRIDGE.board
    for column = 0, BRIDGE.w - 1 do
      local grain = Pixels.chance(math.floor(column / 7), line, 3)
      local tone = math.min(3, 3 - math.floor(middle * 1.6) + (grain > 0.82 and -1 or 0))
      c:dot(seam == 0 and PLANK[4] or PLANK[math.max(1, tone)], BRIDGE.left + column, line)
    end
  end
end

-- `rows` cells long and four wide: the two of the middle are walked.
local function bridge(rows)
  local h = rows * CELL + BRIDGE.lift
  return function()
    return Picture.draw(4 * CELL, h, function(c)
      boards(c, h)
      rail(c, 8, h)
      rail(c, 50, h)
    end)
  end
end

local function brick(column, line, seed)
  local row = math.floor(line / 4)
  if line % 4 == 3 or (column + row % 2 * 4) % 8 == 7 then return STONE[4] end
  return Pixels.chance(math.floor((column + row % 2 * 4) / 8), row, seed) > 0.6 and STONE[2] or STONE[3]
end

local EDGE, FACE = 6, 10 -- how wide its rim is seen, and the one towards us

local function isleTone(column, line, w, h)
  if column == 0 or line == 0 or column == w - 1 or line == h - 1 then return INK end
  if line >= h - FACE then return line == h - FACE and STONE[1] or brick(column, line, 1) end
  if column < EDGE or column >= w - EDGE then return brick(line, column < EDGE and column or w - 1 - column, 2) end
  if line < 4 then return line == 3 and STONE[4] or STONE[2] end
  return Pixels.chance(column, line, 4) > 0.985 and STONE[3] or STONE[2]
end

local function stoneIsle(columns, rows)
  local w, h = columns * CELL, rows * CELL
  return function()
    return Picture.draw(w, h, function(c)
      for line = 0, h - 1 do
        for column = 0, w - 1 do c:dot(isleTone(column, line, w, h), column, line) end
      end
    end)
  end
end

local function lamp()
  return Picture.draw(CELL, 26, function(c)
    c:box(GRAY, 5, 23, 10, 2)
    c:box(INK, 6, 0, 4, 4)
    c:box(STONE[1], 7, 1, 2, 3)
    c:box(INK, 1, 3, 14, 7)
    c:box(STONE[1], 2, 4, 12, 2)
    c:box(STONE[3], 2, 6, 12, 3)
    c:box(INK, 3, 10, 10, 7)
    c:box(STONE[2], 4, 10, 8, 6)
    c:box(INK, 5, 11, 6, 4)
    c:light("smallDark", 5, 11, 6, 4)
    c:box(INK, 5, 17, 6, 7)
    c:box(STONE[3], 6, 17, 4, 5)
    c:box(STONE[1], 6, 17, 1, 5)
    c:box(INK, 3, 21, 10, 4)
    c:box(STONE[2], 4, 22, 8, 2)
  end)
end

-- The cells from one column to another that are walked, on every row.
local function walked(from, to, rows)
  local out = {}
  for row = 0, rows - 1 do
    for column = from, to do out[#out + 1] = { column, row, 0 } end
  end
  return out
end

local THINGS = {
  bridge = { cells = { 4, 4 }, high = 5, draw = bridge(4), steps = walked(1, 2, 4) },
  stoneIsle = { cells = { 12, 4 }, high = 4, draw = stoneIsle(12, 4), steps = walked(0, 11, 4) },
  pineIsle = { cells = { 3, 3 }, high = 4, draw = PineIsle.draw },
  stoneLamp = { cells = { 1, 1 }, high = 2, draw = lamp },
}

-- `all`: the things of the towns.
function LakeThings.add(all)
  for name, thing in pairs(THINGS) do all[name] = thing end
  return all
end

return LakeThings
