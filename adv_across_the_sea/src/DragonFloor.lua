-- What we draw for those who use dragons: lava, and a dragon of stone.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local DragonFloor = {}

local CELL = 16
local INK = { 33, 41, 74 }
local SLAB = { { 231, 239, 247 }, { 198, 214, 231 }, { 173, 189, 214 }, { 132, 148, 189 } }
local BLOCK = { { 222, 222, 231 }, { 181, 181, 198 }, { 148, 148, 173 }, { 107, 107, 140 } }
local LAVA = { { 198, 57, 41 }, { 230, 90, 41 }, { 247, 132, 49 }, { 255, 189, 74 }, { 255, 239, 156 } }
DragonFloor.LAVA = LAVA
local GOLD = { { 255, 231, 132 }, { 230, 173, 57 }, { 156, 99, 49 } }

-- How bright the lava is at a pixel, from 1 to 5: slow waves, one over the
-- other, as wide as two pixels.
function DragonFloor.heat(x, y)
  x, y = math.floor(x / 2) * 2, math.floor(y / 2) * 2
  local wave = math.sin(x * 0.11 + math.sin(y * 0.13) * 2.1) + math.sin(y * 0.17 + math.sin(x * 0.07) * 2.6)
    + math.sin((x + y) * 0.23) * 0.5
  return wave > 1.75 and 5 or wave > 1.3 and 4 or wave > 0.1 and 3 or wave > -1.2 and 2 or 1
end

-- A dragon of stone with its wings open, on a pedestal.
local DRAGON = {
  ".......##.......", "......#Aa#......", ".##..#AAaa#..##.", ".#A#.#AAaa#.#a#.", ".#AA##GAaG##ab#.",
  "#AAA#AAAaab#aab#", "#AaA#aAAaab#aab#", "#AaaA#aAab#aabb#", "#AaaA##AA##aabb#", "#Aa#A#AAab#a#bb#",
  "#A#.#AAAaab#.#b#", "##..#AaAabb#..##", "#...#AAAaab#...#", "....#aAAabb#....", "...#A#aaab#b#...",
  "..#AA#####abb#..", ".#aaA#AAa#abbb#.", ".##############.", ".#PPPPPPPPPPPp#.", ".#PQQQQQQQQQQp#.",
  ".#PQqYYYYYYqQp#.", ".#PQqYqqqqYqQp#.", ".#PQqYqYYqYqQp#.", ".#PQqYYYYYYqQp#.", ".#PQQQQQQQQQQp#.",
  ".#pppppppppppp#.", "################",
}

local function statue()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:stamp(DRAGON, { ["#"] = INK, A = SLAB[1], a = SLAB[3], b = SLAB[4], G = { 230, 74, 58 }, P = BLOCK[1],
      p = BLOCK[4], Q = BLOCK[2], q = BLOCK[3], Y = GOLD[2] }, 0, 5)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function DragonFloor.add(pieces)
  pieces.dragonStatue = { draw = statue, high = 2, solid = { ".", "#" } }
  return pieces
end

return DragonFloor
