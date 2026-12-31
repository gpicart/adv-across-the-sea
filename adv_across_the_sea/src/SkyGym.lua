-- What we draw for Violet City's GYM: a tower with nothing in its middle but
-- walks of wood, over beams that are far below.  Who steps off falls
-- (src/DeepFall.lua).
--
--   .  boards   o  nothing below   W  the tower
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HoleFloor = require(folder .. "HoleFloor")

local SkyGym = {}

local CELL = 16
local ROWS = {
  "WWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooooooo.ooooooooooW",
  "Woooooooooo.ooooooooooW",
  "Wooooooo.......oooooooW",
  "Wooooooo.oooooooooooooW",
  "Wooooooo.oooooooooooooW",
  "Wooooooo.......oooooooW",
  "Wooooooooooooo.oooooooW",
  "Wooooooooooooo.oooooooW",
  "Wooooooo.......oooooooW",
  "Woooooooooo.ooooooooooW",
  "Woooooooooo.ooooooooooW",
  "Woooooooo.....ooooooooW",
  "Woooooooo.....ooooooooW",
  "Woooooooo.....ooooooooW",
  "WoooooooooooooooooooooW",
  "WoooooooooooooooooooooW",
  "WoooooooooooooooooooooW",
  "WWWWWWWWWWWWWWWWWWWWWWW",
}

-- The cell past the door is the way out.
SkyGym.FLOOR = HoleFloor.new(ROWS, ".", { "11,22" })

local INK = { 82, 57, 57 }
local PIT = { { 49, 57, 99 }, { 41, 49, 82 }, { 33, 41, 66 } }
local BOARD = { { 239, 198, 132 }, { 222, 173, 107 }, { 198, 148, 90 }, { 148, 99, 66 } }
local FRONT = { { { 165, 115, 74 }, 0, 6 }, { { 132, 90, 66 }, 4, 2 }, { INK, 6, 1 }, { INK, 0, 1 },
  { { 107, 74, 57 }, 2, 2, 4, 1 }, { { 107, 74, 57 }, 2, 2, 11, 1 } }
local POST = { { 123, 90, 82 }, { 99, 74, 74 }, { 66, 49, 66 } }
local SIDE = { { 206, 165, 115 }, { 173, 132, 99 }, { 132, 90, 66 } }
local RED = { { 247, 140, 90 }, { 214, 90, 66 }, { 165, 57, 57 } }
local LIME = { { 239, 231, 206 }, { 198, 181, 165 } }
local IRON = { { 148, 140, 156 }, { 99, 90, 107 } }
local SKY = { { 165, 214, 247 }, { 123, 189, 239 } }
local WHITE, GOLD = { 255, 255, 255 }, GymRoom.GOLD
local MIDDLE = 184 -- of the room, in pixels

-- Beams far below, one tile of two cells.
local function beams(x, y)
  local column, line = x % 32, y % 32
  if column > 3 and line > 3 then return PIT[2] end
  return (column == 3 or line == 3) and PIT[3] or PIT[1]
end

local function boards(x, y)
  local line, row = y % 8, math.floor(y / 8)
  if line == 7 then return BOARD[3] end
  if line == 0 then return BOARD[1] end
  return (x + row % 2 * 16) % 32 == 0 and BOARD[3] or BOARD[2]
end

-- What holds the walks, from their front down.
local function posts(c)
  c:cells(".", function(x, y, left, top)
    if x % 5 ~= 3 or c:is(".", x, y + 1) or c:is(".", x, y + 2) then return end
    local from, long = top + 23, 0
    while long < 40 and from + long < c.height - CELL and c:is("o", x, math.floor((from + long) / CELL)) do
      long = long + 1
    end
    c:boxes({ { POST[2], 0, 0, 8, long }, { POST[1], 1, 0, 2, long }, { POST[3], 7, 0, 1, long },
      { POST[3], 0, 0, 1, long } }, left + 4, from)
  end)
end

local function walks(c)
  c:tiles("Wo.", beams)
  c:tiles(".", boards)
  c:rims(".", INK, BOARD[1], c:front(FRONT, INK, 7, 5, { 0.72, 0.72, 0.72 }))
  posts(c)
end

local CLOUD = { "...WWW......", ".WWWWWW.WW..", "WWWWWWWWWWW.", ".wwwwwwwwwww" }

-- Open to the sky, as high as the clouds.
local function window(c, x, cloudAt)
  c:boxes({ { SKY[2], x, 15, 38, 17 }, { SKY[1], x, 15, 38, 4 } })
  c:stamp(CLOUD, { W = WHITE, w = { 214, 231, 247 } }, x + cloudAt, 23)
  c:boxes({ { RED[3], 12, 15, 1, 17 }, { RED[3], 25, 15, 1, 17 }, { RED[3], 0, 20, 38, 1 } }, x)
  c:frame(RED[2], x - 1, 14, 40, 19)
  c:frame(INK, x - 2, 13, 42, 21)
end

local function pillar(c, x)
  c:boxes({ { INK, 0, 0, 11, 47 }, { RED[2], 1, 0, 9, 47 }, { RED[1], 2, 0, 3, 47 }, { RED[3], 8, 0, 2, 47 },
    { INK, -1, 33, 13, 15 }, { IRON[2], 0, 34, 11, 13 }, { IRON[1], 1, 34, 3, 13 }, { GOLD[2], 0, 34, 11, 1 },
    { GOLD[2], 0, 45, 11, 1 } }, x - 5)
end

local WINGS = { "ww.........ww", "wwww.....wwww", ".wwwww.wwwww.", ".wwwwwbwwwww.", "..wwwwbwwww..",
  "....wwbww....", ".....wbw.....", "......b......" }

local function wall(c)
  local wide = c.width
  c:boxes({ { INK, 0, 0, wide, 48 }, { LIME[1], 0, 8, wide, 30 }, { LIME[2], 0, 8, wide, 2 },
    { RED[2], 0, 39, wide, 8 }, { RED[1], 0, 39, wide, 2 }, { RED[3], 0, 44, wide, 3 },
    { RED[2], 0, 1, wide, 5 }, { RED[1], 0, 1, wide, 1 }, { RED[3], 0, 5, wide, 2 } })
  for i, x in ipairs({ 37, 99, 231, 293 }) do window(c, x, (i == 2 or i == 3) and 5 or 19) end
  for _, x in ipairs({ -160, -97, -33, 34, 98, 161 }) do pillar(c, MIDDLE + x) end
  c:rings(MIDDLE, 23, 16, 16, { { INK, 1 }, { { 132, 189, 206 }, 0.94 }, { { 74, 132, 165 }, 0.82 },
    { { 239, 247, 247 }, 0.75 } })
  c:stamp(WINGS, { w = { 74, 107, 173 }, b = { 41, 74, 132 } }, MIDDLE - 6, 19)
end

local LANTERN = { "..kkkk..", ".kGGGGk.", "kwwwyywk", "kwwyyywk", "kRRRRRRk", "kwwyyywk", "kwwwyywk", ".kGGGGk.",
  "..kkkk..", "...RR...", "...RR..." }

-- The tower at both sides, with paper lanterns, and the rail before us.
local function sides(c)
  local wide, high = c.width, c.height
  for _, side in ipairs({ { 0, 15, 17 }, { wide - CELL, 0, wide - 25 } }) do
    c:boxes({ { SIDE[2], 0, 48, CELL, high - 64 }, { SIDE[1], 2, 48, 3, high - 64 },
      { INK, side[2], 48, 1, high - 64 } }, side[1])
    for y = 92, high - 17 + 44, 48 do c:boxes({ { SIDE[3], 0, y, CELL, 3 }, { INK, 0, y + 3, CELL, 1 } }, side[1]) end
    for y = 84, high - 61, 64 do
      c:box(INK, side[3] + 3, y - 4, 2, 4)
      c:stamp(LANTERN, { k = INK, G = GOLD[2], w = { 255, 239, 206 }, y = { 255, 222, 140 }, R = RED[2] }, side[3], y)
    end
  end
end

local function rail(c)
  local wide, high = c.width, c.height
  c:boxes({ { INK, 0, -24, wide, 1 }, { RED[1], 0, -23, wide, 2 }, { RED[2], 0, -21, wide, 4 },
    { RED[3], 0, -17, wide, 2 }, { INK, 0, -15, wide, 1 }, { GymRoom.BLACK, 0, -14, wide, 14 } }, 0, high)
  for x = 3, wide - 1, 32 do c:box(GOLD[2], x, high - 21, 4, 3) end
end

-- FALKNER's mats.
local function mats(c)
  local x, y, w, h = 128, 62, 112, 50
  c:boxes({ { INK, -1, -1, w + 2, h + 2 }, { { 82, 165, 189 }, 0, 0, w, h }, { { 115, 198, 214 }, 0, 0, w, 1 },
    { { 57, 123, 156 }, 0, h - 1, w, 1 }, { { 181, 222, 148 }, 6, 6, w - 12, h - 12 } }, x, y)
  for line = y + 7, y + h - 7, 3 do c:box({ 198, 239, 165 }, x + 6, line, w - 12, 1) end
  for column = x + 31, x + w - 11, 25 do c:box({ 140, 189, 123 }, column, y + 6, 1, h - 12) end
  for _, corner in ipairs({ { 2, 2 }, { w - 5, 2 }, { 2, h - 5 }, { w - 5, h - 5 } }) do
    c:box({ 156, 222, 231 }, x + corner[1], y + corner[2], 3, 3)
  end
  c:boxes({ { WHITE, 30, 25, 18, 1 }, { WHITE, w - 48, 25, 18, 1 }, { WHITE, w / 2 - 1, 24, 3, 3 } }, x, y)
end

-- The plate of the lift, where one comes in.
local function plate(c)
  local cream, red = { 255, 239, 206 }, { 222, 99, 74 }
  c:rings(MIDDLE, 328, 21, 14, { { BOARD[4], 1 }, { cream, 0.93 }, { red, 0.74 }, { cream, 0.5 }, { red, 0.28 } })
end

local FEATHER = { "....ww", "..wwb.", ".wwb..", "wwb...", "k....." }
local LAMPS = { { 34, 178 }, { 66, 306 }, { 290, 162 }, { 322, 274 }, { 98, 370 }, { 258, 354 }, { 34, 82 },
  { 322, 98 } } -- far below

local function details(c)
  c:cells(".", function(x, y, left, top)
    for half = 0, 1 do
      local line = half * 8 + 3
      if (x + y + line) % 2 == 1 then
        c:dot(BOARD[4], left + ((half + y) % 2 == 1 and 2 or 13), top + line)
      end
    end
  end)
  for _, lamp in ipairs(LAMPS) do
    c:box({ 132, 115, 99 }, lamp[1] - 1, lamp[2] - 1, 4, 4)
    c:box({ 222, 181, 107 }, lamp[1], lamp[2], 2, 2)
  end
  for i, spot in ipairs({ { 232, 116 }, { 134, 268 }, { 150, 306 } }) do
    c:placed(FEATHER, { w = WHITE, b = { 165, 206, 239 }, k = { 107, 140, 189 } }, spot[1], spot[2], i == 1)
  end
end

local function draw(c)
  walks(c)
  wall(c)
  c:shade(CELL, 48, c.width - 32, 6, { 0.7, 0.7, 0.7 })
  c:shade(CELL, 54, 12, c.height - 70, { 0.8, 0.8, 0.8 })
  details(c)
  mats(c)
  plate(c)
  sides(c)
  rail(c)
end

-- `pieces`: those of src/Furniture.lua.
function SkyGym.add(pieces)
  pieces.skyWalks = GymRoom.piece(SkyGym.FLOOR, draw)
  return pieces
end

return SkyGym
