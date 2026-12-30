-- The plates of the RADIO TOWER: beside its stairs, the floor they go to.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local StudioPlates = {}

local GOLD, NIGHT = T.GOLD, T.NIGHT

-- The plate: a floor, and an arrow up or down; `x`, where it is in its cell.
local function plate(number, isUp, x)
  return Picture.draw(16, 32, function(c)
    c:box(T.BLUE[3], x + 1, 9, 11, 13)
    T.round(c, { T.BLUE[4], T.BLUE[5], NIGHT[1] }, x, 7, 11, 14)
    T.write(c, number .. "F", T.WHITE, x + 2, 9)
    for i = 0, 2 do c:box(GOLD[1], x + 5 - i, isUp and 15 + i or 18 - i, i * 2 + 1, 1) end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function StudioPlates.add(pieces)
  for number = 1, 5 do
    for side, x in pairs({ Left = 0, Right = 5 }) do
      pieces["up" .. number .. side] = { draw = function() return plate(number, true, x) end, high = 2, flat = true }
      pieces["down" .. number .. side] = { draw = function() return plate(number, false, x) end, high = 2,
        flat = true }
    end
  end
  return pieces
end

return StudioPlates
