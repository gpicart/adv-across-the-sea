-- Azalea Town's GYM: planks and webs around the cut top of a giant tree, over
-- the round crowns of the forest.
--
--   .  planks   w  a web   s  the wood of the cut trunk   b  the planks by
--   which one comes in     o  the forest
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HoleFloor = require(folder .. "HoleFloor")
local TreeWebs = require(folder .. "TreeWebs")

local TreeFloor = {}

TreeFloor.FLOOR = HoleFloor.new({
  "oooooooooooooooooooooooooo",
  "oooooooooooooooooooooooooo",
  "oooooooooooooooooooooooooo",
  "oooooooooooooooooooooooooo",
  "oooooooo...wwww...oooooooo",
  "oooooooo...wwww...oooooooo",
  "oooooooo..oowwoo..oooooooo",
  "oooooooo..osssso..oooooooo",
  "oooooooowossssssowoooooooo",
  "oooooooowossssssowoooooooo",
  "oooooooo..osssso..oooooooo",
  "oooooooo..oowwoo..oooooooo",
  "oooooooo..........oooooooo",
  "oooooooo..........oooooooo",
  "oooooooooobbbbbboooooooooo",
  "oooooooooobbbbbboooooooooo",
  "ooooooooooobbbbooooooooooo",
  "ooooooooooobbbbooooooooooo",
  "oooooooooooooooooooooooooo",
}, ".wsb", "all")

local INK = { 90, 57, 49 }
local CROWN = { { 82, 173, 107 }, { 66, 148, 99 }, { 49, 123, 90 }, { 24, 82, 66 } }
local PLANK = { { 239, 198, 132 }, { 222, 173, 107 }, { 198, 148, 90 }, { 148, 99, 66 } }
local BARK = { { 148, 99, 74 }, { 115, 74, 57 }, { 99, 66, 57 } }
local WOOD = { { 255, 222, 156 }, { 247, 206, 140 }, { 222, 173, 107 }, { 198, 148, 90 }, { 173, 123, 82 } }
local LEAF = { { 148, 214, 90 }, { 107, 181, 74 }, { 74, 140, 66 }, { 33, 90, 57 } }
local WHITE = { 255, 255, 255 }
local FRONT = { { { 165, 115, 74 }, 0, 7 }, { { 132, 90, 66 }, 5, 2 }, { INK, 7, 1 }, { INK, 0, 1 },
  { BARK[2], 1, 6, 7, 1 }, { BARK[2], 1, 6, 15, 1 } }
local TRUNK = { x = 208, y = 144, w = 48, h = 38 } -- its middle, and half its width and height

-- The tone of a crown at a point from its middle: tufts of leaves in arcs,
-- each over the next, and the light from above.
local function crownTone(dx, dy, x, y)
  local far = math.sqrt(dx * dx + dy * dy)
  if far > 15.6 then return nil end
  if far > 14.4 then return 4 end
  local column, line = (x + math.floor(y / 5) % 2 * 4) % 8, y % 5
  local low = dx * 0.6 + dy * 0.8
  local tone = low < -5 and 1 or low < 5 and 2 or 3
  if line == 3 and (column % 4 == 1 or column % 4 == 2) or line == 4 and (column == 3 or column == 4) then
    return tone + 1
  end
  return line == 1 and (column == 3 or column == 4) and math.max(1, tone - 1) or tone
end

local function forest(c)
  c:box(CROWN[4], 0, 0, c.width, c.height)
  for row = -1, math.floor(#TreeFloor.FLOOR.rows / 2) + 5 do
    for column = -1, 14 do
      local left, top = column * 32 + row % 2 * 16, row * 24 - 6
      for y = 0, 31 do
        for x = 0, 31 do c:dot(CROWN[crownTone(x - 15.5, y - 15.5, x, y)], left + x, top + y) end
      end
    end
  end
end

local function planks(x, y)
  local column = x % 8
  if column == 7 then return PLANK[3] end
  if column == 0 then return PLANK[1] end
  return (y + math.floor(x / 8) % 2 * 16) % 32 == 0 and PLANK[3] or PLANK[2]
end

local function walks(c)
  c:tiles(".b", planks)
  c:rims(".bsw", INK, PLANK[1], c:front(FRONT, INK, 8, 6, { 0.72, 0.76, 0.78 }))
  c:cells(".b", function(x, y, left, top)
    for half = 0, 1 do
      if (x * 2 + half) % 3 == 0 then c:dot(PLANK[4], left + 3 + half * 8, top + (y % 2 == 1 and 3 or 12)) end
    end
  end)
end

local function trunkSide(c)
  local at = TRUNK
  c:oval(BARK[3], at.x, at.y + 9, at.w, at.h)
  c:oval(BARK[1], at.x - 1, at.y + 7, at.w - 2, at.h - 1)
  for x = -44, 44, 8 do
    c:box(BARK[2], at.x + x, at.y + math.floor(at.h * math.sqrt(1 - (x / at.w) ^ 2)), 1, 8)
  end
end

local SPROUT = { "aa.bb", "aaabb", ".ab..", "..c..", "..c.." }

-- Its rings and cracks, and the moss on its edge.
local function trunkTop(c)
  local at = TRUNK
  c:oval(INK, at.x, at.y, at.w, at.h)
  c:oval(WOOD[1], at.x, at.y, at.w - 1, at.h - 1)
  for i, wide in ipairs({ 44, 38, 32, 26, 20, 14, 8 }) do
    local high = wide * at.h / at.w
    c:oval(WOOD[3], at.x, at.y, wide, high)
    c:oval(WOOD[i % 2 == 0 and 1 or 2], at.x, at.y, wide - 1.4, high - 1.4)
  end
  c:oval(WOOD[4], at.x, at.y, 3, 2)
  for _, crack in ipairs({ { 22, 6, 40, 14 }, { -24, -8, -40, -15 }, { -10, 20, -16, 33 }, { 14, -18, 20, -31 } }) do
    c:line(WOOD[5], at.x + crack[1], at.y + crack[2], at.x + crack[3], at.y + crack[4])
  end
  for _, x in ipairs({ -46, -42, -37, 36, 41 }) do
    local y = at.y + math.floor(at.h * math.sqrt(1 - (x / at.w) ^ 2))
    c:oval(LEAF[3], at.x + x, y + 2, 4, 3)
    c:oval(LEAF[2], at.x + x, y + 1, 3, 2)
  end
  c:stamp(SPROUT, { a = LEAF[1], b = LEAF[2], c = LEAF[3] }, at.x + 30, at.y - 26)
end

local BUSH = { "....kkkkkk....", "..kkaaaaaakk..", ".kaaaaaabaabk.", "kaaabaaaaababk", "kaaaaabaababbk",
  "kabaaaaabbabck", "kbabaababbbcck", ".kbbabbbbcbck.", "..kkcbcbcckk..", "....kkkkkk...." }
local FLOWER = { ".ww.", "wyyw", "wyyw", ".ww." }
local TOADSTOOL = { ".krrk.", "krwrrk", "rrrwrr", ".kwwk.", "..ww.." }

-- { bush x, y, its flower's x, y }.
local BUSHES = { { 114, 56, 117, 58 }, { 114, 216, 122, 218 }, { 290, 56, 296, 59 }, { 290, 216, 293, 220 },
  { 148, 232, 152, 235 }, { 256, 232, 262, 233 } }

local function plants(c)
  for i, one in ipairs(BUSHES) do
    c:stamp(BUSH, { k = LEAF[4], a = LEAF[1], b = LEAF[2], c = LEAF[3] }, one[1], one[2])
    c:stamp(FLOWER, { w = i % 2 == 0 and WHITE or { 255, 165, 189 }, y = { 255, 222, 99 } }, one[3], one[4])
  end
  for _, one in ipairs({ { 132, 232 }, { 284, 234 }, { 108, 66 } }) do
    c:stamp(TOADSTOOL, { k = { 148, 49, 57 }, r = { 222, 74, 66 }, w = { 255, 247, 231 } }, one[1], one[2])
  end
  c:butterflies({ { 84, 120, { 255, 231, 115 }, { 239, 173, 66 } }, { 330, 140, { 173, 206, 255 }, { 107, 140, 222 } },
    { 300, 30, WHITE, { 206, 206, 231 } }, { 100, 256, { 255, 198, 214 }, { 231, 123, 165 } } }, { 49, 41, 57 })
end

local function draw(c)
  forest(c)
  walks(c)
  trunkSide(c)
  c:box(GymRoom.BLACK, 0, c.height - 8, c.width, 8)
  TreeWebs.walked(c)
  trunkTop(c)
  TreeWebs.hung(c)
  plants(c)
end

-- `pieces`: those of src/Furniture.lua.
function TreeFloor.add(pieces)
  pieces.treeTop = GymRoom.piece(TreeFloor.FLOOR, draw)
  return pieces
end

return TreeFloor
