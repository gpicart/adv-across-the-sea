-- The low walls of the GYMs of Blackthorn and Goldenrod stay in their own
-- cells: drawn over the one behind, who stands there seemed to float on them.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Picture = Kit.module("Picture")
local Crater, Greenhouse = Kit.module("CraterFloor"), Kit.module("GreenhouseFloor")
local CELL = 16

-- Whether the lower half of a cell has a line in `ink`, its sides left out.
local function hasLine(room, x, y, ink)
  for line = CELL / 2, CELL - 1 do
    for column = 3, CELL - 3 do
      if room.pixels[(y * CELL + line) * room.width + x * CELL + column] == ink then return true end
    end
  end
  return false
end

local function check(name, floor, room, wall, ink)
  local seen = 0
  floor:cells(function(x, y, letter)
    if letter ~= "." or floor:letter(x, y + 1) ~= wall then return end
    seen = seen + 1
    t.check(not hasLine(room, x, y, Picture.color(ink)), name .. ": the floor at " .. x .. "," .. y .. " is whole")
  end)
  t.check(seen > 10, name .. " has walls with floor behind")
end

check("Blackthorn", Crater.ABOVE, Crater.add({}).craterAbove.draw(), "B", { 49, 41, 66 })
check("Goldenrod", Greenhouse.FLOOR, Greenhouse.add({}).greenhouse.draw(), "F", { 57, 82, 74 })
t.finish()
