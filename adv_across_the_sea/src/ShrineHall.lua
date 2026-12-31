-- The hall of the shrine in the DRAGON'S DEN: old boards, a wall of paper
-- between red beams under a great curtain, a mat for the MASTER, and a dragon
-- at each side (src/ShrineDragon.lua).  The statues and the lamps are those of
-- src/ShrineThings.lua, whose light is painted here, on the boards.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local Pixels = require(folder .. "Pixels")
local ShrineDragon = require(folder .. "ShrineDragon")
local Tones = require(folder .. "ShrineTones")

local ShrineHall = {}

local CELL, SIDE, WALL = 16, 32, 32 -- pixels: a dragon's width, and the height of the wall
local WIDE, HIGH = 11 * CELL, 11 * CELL
local MIDDLE = WIDE / 2
local INK, WOOD, LIT, RED, GOLD = Tones.INK, Tones.WOOD, Tones.LIT, Tones.RED, Tones.GOLD
local PAPER, CLOTH, STRAW, SEAT, PANEL = Tones.SILVER, Tones.CLOTH, Tones.STRAW, Tones.SEAT, Tones.PANEL
-- The boards in the shade, as they are, and by a lamp: light, wood, grain, seam.
local BOARDS = {
  shade = { WOOD[3], WOOD[3], WOOD[4], WOOD[5] },
  plain = { WOOD[1], WOOD[2], WOOD[3], WOOD[4] },
  lit = { LIT[1], LIT[2], LIT[3], WOOD[3] },
}

ShrineHall.LAMPS = { { 3, 7 }, { 7, 7 } } -- the cells they stand on

-- What throws its shadow on the boards: x, y, how wide and how high.
local SHADOWS = { { 32, 32, 112, 4 }, { 32, 36, 5, 140 }, { 49, 45, 17, 3 }, { 113, 45, 17, 3 }, { 66, 63, 48, 2 },
  { 112, 37, 2, 26 }, { 52, 124, 13, 3 }, { 116, 124, 13, 3 } }

local function isShaded(x, y)
  for _, box in ipairs(SHADOWS) do
    if x >= box[1] and y >= box[2] and x < box[1] + box[3] and y < box[2] + box[4] then return true end
  end
end

local function isLit(x, y)
  for _, lamp in ipairs(ShrineHall.LAMPS) do
    local dx, dy = (x + 0.5 - lamp[1] * CELL - 8) / 20, (y + 0.5 - lamp[2] * CELL - 7) / 14
    if dx * dx + dy * dy < 1 then return true end
  end
end

local function lightAt(x, y) return isShaded(x, y) and "shade" or isLit(x, y) and "lit" or "plain" end

local SEAMS = { 44, 108, 76, 20 }
-- The rings of the wood, where a board has them: from its left end.
local GRAIN = {
  "...............ggggggggg..............",
  ".........gggggg.........gggggg........",
  "......ggg.......ggggggg.......gggg....",
  "ggggggg.......gg.......gg.........gggg",
  ".............g...ggggg...g............",
  "ggggggg.......gg.......gg.........gggg",
  "......ggg.......ggggggg.......gggg....",
  ".........gggggg.........gggggg........",
}

-- Which of the four tones of a board a pixel has.
local function boardAt(x, y)
  local row, line = math.floor(y / CELL), y % CELL
  local along = (x + SEAMS[row % 4 + 1]) % 64
  local board = math.floor((x + SEAMS[row % 4 + 1]) / 64)
  if line == 15 or along == 0 then return 4 end
  if line == 0 or along == 1 then return 1 end
  if Pixels.chance(board, row, 4) > 0.45 then
    local rings = GRAIN[line - 3]
    return rings and rings:sub(along - 11, along - 11) == "g" and along > 11 and 3 or 2
  end
  local from = (row * 17 + board * 11) % 20
  if line == 5 and along > 8 + from and along < 36 + from then return 3 end
  return line == 10 and along > 20 + from % 9 and along < 50 and 3 or 2
end

local function floor(c)
  for y = WALL, HIGH - 1 do
    for x = SIDE, WIDE - SIDE - 1 do c:dot(BOARDS[lightAt(x, y)][boardAt(x, y)], x, y) end
  end
end

-- Paper behind its laths, and the posts that hold the roof.
local function wall(c)
  c:box(PAPER[2], 0, 0, WIDE, WALL)
  for x = 3, WIDE, 8 do c:box(PAPER[3], x, 0, 1, WALL) end
  c:boxes({ { INK, 0, 19, WIDE, 4 }, { RED[1], 0, 20, WIDE, 1 }, { RED[2], 0, 21, WIDE, 1 },
    { INK, 0, 27, WIDE, 5 }, { RED[1], 0, 28, WIDE, 1 }, { RED[2], 0, 29, WIDE, 2 } })
  for _, x in ipairs({ 34, 68, 102, 136 }) do
    c:boxes({ { INK, 0, 0, 6, WALL }, { RED[2], 1, 0, 4, WALL - 1 }, { RED[1], 1, 0, 1, WALL - 1 },
      { RED[3], 4, 0, 1, WALL - 1 } }, x)
  end
end

-- How far down the cloth comes: tied up in the middle, it hangs at both sides.
local function hangs(x)
  local far = math.abs(x + 0.5 - MIDDLE) / MIDDLE
  return math.floor(9 + 9 * math.sin(math.min(1, far * 1.7) * math.pi / 2) - 3 * math.max(0, far - 0.6) + 0.5)
end

local function curtain(c)
  for x = 0, WIDE - 1 do
    local low, far = hangs(x), math.abs(x + 0.5 - MIDDLE)
    for y = 0, low - 1 do
      -- Folds that go down from where it is tied.
      local fold = (y * 13 / (far * 0.16 + 9) + far * 0.05) % 5
      c:dot(CLOTH[fold < 1 and 1 or fold < 3 and 2 or 3], x, y)
    end
    c:dot(GOLD[2], x, low - 1)
    c:dot(INK, x, low)
  end
  c:boxes({ { INK, 0, 0, WIDE, 1 }, { RED[1], 0, 1, WIDE, 1 }, { RED[2], 0, 2, WIDE, 1 }, { INK, 0, 3, WIDE, 1 } })
end

local TASSEL = { "..####..", ".#aabb#.", "#aabbbc#", "#abbbbc#", ".#bbbc#.", "#aaaabc#", ".######.", ".#abbc#.",
  ".#abbc#.", ".#abbc#.", ".#abbc#.", "#aabbcc#", "#abbbcc#", "#ab#b#c#", ".##.#.#." }

-- The mat of the MASTER, with its hem of cloth.
local function mat(c, left, top, wide, high)
  c:box(INK, left, top, wide, high)
  c:box(CLOTH[3], left + 1, top + 1, wide - 2, high - 2)
  c:box(CLOTH[2], left + 1, top + 1, wide - 2, 1)
  for y = 3, high - 4 do
    for x = 3, wide - 4 do
      local isSeam = y == math.floor(high / 2)
      c:dot(STRAW[(isSeam or x % 4 == 0) and 2 or 1], left + x, top + y)
    end
  end
end

-- A round cushion, of which one sees the edge around who kneels on it.
local function cushion(c, x, y)
  c:rings(x, y, 9, 5.5, { { INK, 1 }, { SEAT[2], 0.9 } })
  c:oval(SEAT[1], x, y - 1, 7, 3.6)
end

-- The left side, seen again on the right.
local function mirrored(c)
  local other = setmetatable({}, { __index = c })
  other.dot = function(_, tone, x, y) c:dot(tone, WIDE - 1 - math.floor(x), y) end
  return other
end

local function side(c)
  for y = WALL, HIGH - 1 do
    for x = 0, SIDE - 5 do c:dot(PANEL[x % 9 == 8 and 2 or 1], x, y) end
  end
  c:boxes({ { INK, 0, 0, 5, HIGH - WALL }, { RED[2], 1, 0, 3, HIGH - WALL }, { RED[1], 1, 0, 1, HIGH - WALL } },
    SIDE - 5, WALL)
end

function ShrineHall.draw(c)
  wall(c)
  curtain(c)
  c:stamp(TASSEL, { ["#"] = INK, a = GOLD[1], b = GOLD[2], c = GOLD[3] }, MIDDLE - 4, 2)
  floor(c)
  mat(c, 64, 35, 48, 28)
  for _, x in ipairs({ 2, 8 }) do cushion(c, x * CELL + 8, 5 * CELL + 12) end
  for _, canvas in ipairs({ c, mirrored(c) }) do
    side(canvas)
    ShrineDragon.draw(canvas, HIGH)
  end
end

function ShrineHall.picture()
  local room = GymRoom.new({ wide = WIDE, high = HIGH })
  ShrineHall.draw(room)
  return { width = WIDE, height = HIGH, pixels = room.pixels }
end

ShrineHall.SOLID = { "###########", "###########" }
for y = 3, 11 do ShrineHall.SOLID[y] = "##.......##" end

return ShrineHall
