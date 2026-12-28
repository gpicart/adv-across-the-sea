-- What is drawn in and under the BURNED TOWER: wood that a fire went through,
-- its colours, and the beams, posts and tiles that came down.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local BurnedWood = {}

BurnedWood.INK = { 41, 24, 33 }
BurnedWood.DARK = { 24, 16, 24 }
-- From the light to the shade.
BurnedWood.OLD = { { 206, 156, 107 }, { 165, 115, 82 }, { 123, 82, 66 } }
BurnedWood.CHAR = { { 123, 99, 99 }, { 82, 66, 74 }, { 57, 41, 57 } }
BurnedWood.ASH = { { 189, 181, 181 }, { 148, 140, 148 }, { 107, 99, 115 } }
BurnedWood.TILE = { { 140, 148, 206 }, { 99, 99, 165 }, { 66, 66, 115 } } -- of the roof outside

local INK, OLD, CHAR, TILE = BurnedWood.INK, BurnedWood.OLD, BurnedWood.CHAR, BurnedWood.TILE

-- How a beam of `wide` pixels looks at a spot: `along` it, from 0 to 1 and in
-- pixels, and `across`, from its lit edge.
local function grain(share, along, across, wide, burnt)
  local tones = share + Pixels.chance(across, wide, 4) * 0.2 - 0.1 < burnt and CHAR or OLD
  local tone = across < 1 and 1 or across >= wide - 1 and 3 or 2
  if tones == CHAR and wide > 4 and (along + across % 3 * 2) % 7 == 0 then tone = 3 end
  return tones[tone]
end

-- A beam or a board from one spot to another, black up to the share `burnt` of
-- its length.  The light is on the upper side of it.
function BurnedWood.beam(c, x, y, toX, toY, wide, burnt)
  local dx, dy = toX - x, toY - y
  local long = math.sqrt(dx * dx + dy * dy)
  local ux, uy = dx / long, dy / long
  local side = (ux > 0 or ux == 0 and uy < 0) and 1 or -1
  local half, reach = wide / 2, wide + 2
  for row = math.floor(math.min(y, toY)) - reach, math.ceil(math.max(y, toY)) + reach do
    for column = math.floor(math.min(x, toX)) - reach, math.ceil(math.max(x, toX)) + reach do
      local px, py = column + 0.5 - x, row + 0.5 - y
      local along, across = px * ux + py * uy, (py * ux - px * uy) * side
      local ragged = Pixels.chance(math.floor(across / 2), long, 5) * 3
      local isIn = along >= ragged and along < long and math.abs(across) < half
      local isNear = along >= ragged - 1 and along < long + 1 and math.abs(across) < half + 1
      if isIn then
        c:dot(grain(along / long, math.floor(along), math.floor(across + half), wide, burnt), column, row)
      elseif isNear then
        c:dot(INK, column, row)
      end
    end
  end
end

-- What still stands of a post, `tall` from the line `foot` up: the fire ate it
-- from above, and it ends in points.
function BurnedWood.post(c, x, foot, wide, tall, seed)
  for column = 0, wide - 1 do
    local top = foot - tall + math.floor(Pixels.chance(math.floor(column / 2), seed, 8) * 5)
    local isEdge = column == 0 or column == wide - 1
    for y = top, foot do
      local tones = y < foot - tall * 0.45 + Pixels.chance(column, seed, 9) * 5 and CHAR or OLD
      local tone = tones[column < 3 and 1 or column < wide - 3 and 2 or 3]
      if tones == CHAR and (y + column % 3) % 6 == 0 then tone = CHAR[3] end
      c:dot((isEdge or y == top or y == foot) and INK or tone, x + column, y)
    end
  end
end

local ROUND = { ".kkkkk.", "kabbbck", "kabbbck", "kabbbck", "kkbbbkk", "..kkk.." }

-- Some tiles of the roof, one over the other.
function BurnedWood.tiles(c, list)
  for _, at in ipairs(list) do c:stamp(ROUND, { k = INK, a = TILE[1], b = TILE[2], c = TILE[3] }, at[1], at[2]) end
end

return BurnedWood
