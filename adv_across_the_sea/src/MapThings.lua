-- What stands on a map of ours, by name:
--
--   cells  { width, height } it takes on the ground
--   draw   gives its picture, which stands on the lowest row of those cells,
--          in the middle.  What is higher than them is drawn over whoever
--          walks behind
--   drop   how many pixels lower than that row it goes: its shadow
--   side   how many pixels of it are left of those cells, when it is not in the
--          middle of them
--   door   the cell of its door, counted from its left
local folder = (...):gsub("[^.]+$", "")
local JohtoHouses = require(folder .. "JohtoHouses")
local Picture = require(folder .. "Picture")
local TownThings = require(folder .. "TownThings")

local function small(draw, height, drop)
  return {
    cells = { 1, 1 }, drop = drop,
    draw = function() return Picture.draw(16, height or 16, draw) end,
  }
end

local ORANGE, YOLK = { 224, 136, 96 }, { 240, 192, 104 }
local WHITE, ROSE = { 216, 232, 208 }, { 240, 144, 112 }
local TREE = TownThings.TREE

return {
  tree = {
    cells = { 2, 2 }, drop = TREE.h - TREE.foot,
    draw = function() return Picture.draw(TREE.w, TREE.h, TownThings.tree) end,
  },
  orangeFlowers = small(TownThings.flowers(ORANGE, YOLK)),
  whiteFlowers = small(TownThings.flowers(WHITE, ROSE)),
  sign = small(TownThings.sign, 20, 4),
  mailbox = small(TownThings.mailbox, 27, 4),
  fence = small(TownThings.fence),
  sideFence = small(TownThings.sideFence),
  turbine = { cells = { 1, 1 }, drop = 14, draw = function() return Picture.draw(44, 96, TownThings.turbine) end,
    side = 7 },
  lab = { cells = { 7, 3 }, drop = 9, door = 1, draw = JohtoHouses.lab, side = 3 },
  playersHome = { cells = { 5, 3 }, drop = 10, door = 1, draw = JohtoHouses.playersHome, side = 6 },
  home = { cells = { 4, 2 }, drop = 10, door = 1, draw = JohtoHouses.cabin, side = 4 },
}
