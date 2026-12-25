-- What stands on a map of ours, by name: { cells = { width, height } it takes
-- on the ground, draw = function(cuttings) that gives its picture }.  The
-- picture stands on the lowest row of those cells, in the middle, and what is
-- higher than them is drawn over whoever walks behind.
--
-- The trees and the sign are the player's own Emerald's (HostCuttings.lua),
-- in our colours.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local HostCuttings = require(folder .. "HostCuttings")
local JohtoHouses = require(folder .. "JohtoHouses")
local Parts = require(folder .. "HouseParts")

local MapThings = {}

local OLDALE = { id = "EM_OLDALE_TOWN", pair = "general__petalburg" }
local PETALBURG = { id = "EM_PETALBURG_CITY", pair = "general__petalburg" }
local TREE, SIGN, GROUND = { 256, 282, 32, 36 }, { 176, 144, 16, 16 }, { 125, 335, 55, 27 }

-- From the shade to the light.
local LEAVES = { { 41, 90, 66 }, { 49, 115, 66 }, { 74, 148, 74 }, { 107, 181, 82 }, { 156, 214, 99 },
  { 206, 239, 140 } }
local BLOSSOM = { { 132, 66, 99 }, { 181, 90, 132 }, { 222, 123, 156 }, { 239, 165, 189 }, { 255, 206, 214 },
  { 255, 239, 239 } }
local UNDER = { 90, 156, 82 } -- the shade of a tree on our grass
local STALK, HEART = { 99, 165, 90 }, { 255, 231, 132 }

local function cutting(cuttings, map, area)
  return HostCuttings.cutOut(cuttings:piece(map, area), cuttings:piece(PETALBURG, GROUND))
end

-- The leaves are what is green in it; its shade is the only green with that
-- much blue.
local function leavesIn(tones)
  return function(r, g, b)
    if g <= r + 8 then return nil end
    if b > 90 and r < 60 then return UNDER end
    local light = (r * 3 + g * 6 + b) / 10
    return tones[math.max(1, math.min(6, math.floor((light - 40) / 190 * 6) + 1))]
  end
end

local function tree(tones)
  return {
    cells = { 2, 2 },
    draw = function(cuttings) return Picture.recolored(cutting(cuttings, OLDALE, TREE), leavesIn(tones)) end,
  }
end

local function bush(canvas)
  for y = 0, 15 do
    for x = 0, 15 do
      local far = ((x - 7.5) / 7.6) ^ 2 + ((y - 8) / 7.2) ^ 2
      if far <= 1 then
        local light = 6.8 - (x + y * 1.6) / 6.6 + (x * 3 + y * 5) % 4 * 0.45
        canvas:dot(LEAVES[far > 0.78 and 1 or math.max(2, math.min(6, math.floor(light)))], x, y)
      end
    end
  end
end

-- Four of them; `light` and `petal` are its colours.
local function flowers(light, petal)
  return function(canvas)
    for _, at in ipairs({ { 2, 3 }, { 9, 1 }, { 6, 8 }, { 12, 9 } }) do
      local x, y = at[1], at[2]
      canvas:box(STALK, x + 1, y + 4, 1, 3)
      canvas:dot(LEAVES[3], x + 2, y + 5)
      canvas:box(petal, x, y + 1, 3, 3)
      canvas:box(petal, x + 1, y, 1, 5)
      canvas:dot(HEART, x + 1, y + 2)
      canvas:dot(light, x, y + 1)
      canvas:dot(light, x + 1, y)
    end
  end
end

local function small(draw)
  return { cells = { 1, 1 }, draw = function() return Picture.draw(16, 16, draw) end }
end

MapThings.tree, MapThings.cherry = tree(LEAVES), tree(BLOSSOM)
MapThings.bush = small(bush)
MapThings.redFlowers = small(flowers({ 255, 181, 173 }, { 231, 82, 90 }))
MapThings.yellowFlowers = small(flowers({ 255, 255, 181 }, { 255, 214, 82 }))
MapThings.whiteFlowers = small(flowers({ 255, 255, 255 }, { 231, 239, 255 }))
MapThings.sign = { cells = { 1, 1 }, draw = function(cuttings) return cutting(cuttings, OLDALE, SIGN) end }

-- Homes of four cells; whoever plays lives in the one with a front.
local function home(cloth, deep, front)
  return { cells = { 4, deep }, draw = function() return JohtoHouses.home(4, 1, Parts.TEAL, cloth, front) end }
end
MapThings.playersHome, MapThings.home = home(Parts.CRIMSON, 3, true), home(Parts.INDIGO, 2)
MapThings.lab = { cells = { 7, 4 }, draw = JohtoHouses.lab }

local function pinwheel(tone)
  return { cells = { 1, 1 }, draw = function() return JohtoHouses.pinwheel({ tone, Parts.PLASTER[1] }) end }
end
MapThings.redPinwheel, MapThings.bluePinwheel, MapThings.goldPinwheel =
  pinwheel(Parts.LAMP[1]), pinwheel(Parts.TEAL[2]), pinwheel(Parts.GOLD[2])

return MapThings
