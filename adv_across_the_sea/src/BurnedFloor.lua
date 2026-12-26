-- What is left inside BURNED TOWER: the hole in its floor, beams that came
-- down, and heaps of what they brought with them.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local BurnedFloor = {}

local DARK = { { 16, 8, 24 }, { 33, 24, 41 }, { 49, 41, 57 } }
local WOOD = { { 189, 148, 115 }, { 140, 107, 90 }, { 90, 66, 66 } }

local function round(value) return math.floor(value + 0.5) end

-- A hole `wide` by `high` pixels, its edge full of broken boards.
local function hole(wide, high)
  return function(c)
    for y = 0, high - 1 do
      for x = 0, wide - 1 do
        local from = math.min(x, wide - 1 - x, y, high - 1 - y) - round(Pixels.rough(x + y, 3, 13) * 3)
        local tooth = (x * 3 + y * 5) % 11 < 4 and 2 or 0
        local tone = from >= 7 + tooth and DARK[1] or from >= 5 + tooth and DARK[2] or from >= 4 and WOOD[3]
          or from >= 3 and WOOD[1] or nil
        c:dot(tone, x, y)
      end
    end
  end
end

function BurnedFloor.smallPit() return Picture.draw(16, 16, hole(16, 16)) end

-- A cell, with a ladder that goes down in it.
function BurnedFloor.ladder()
  return Picture.draw(16, 16, function(c)
    c:box(DARK[3], 0, 0, 16, 16)
    c:box(DARK[1], 1, 1, 14, 14)
    for _, x in ipairs({ 4, 10 }) do c:box(WOOD[1], x, 0, 2, 13) end
    for y = 2, 11, 3 do c:box(WOOD[2], 6, y, 4, 1) end
  end)
end

return BurnedFloor
