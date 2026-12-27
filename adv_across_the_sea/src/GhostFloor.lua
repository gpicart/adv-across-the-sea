-- What we draw for Ecruteak's GYM at the level one walks: a shrine over an
-- abyss, and between its two floors a way that is not seen, but for a spark
-- here and there.  Who steps anywhere else falls.  src/GhostDeep.lua draws
-- the abyss.
--
--   I  a floor of the shrine      x  the same, with a rope   s  a stone in the air
--   p  the way, not seen          o  the abyss               W  a wall
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local GhostFloor = {}

local CELL = 16
GhostFloor.FLOOR = HoleFloor.new({
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
  "oooooooxxIIIIIIIIxxooooooo",
  "oooooooxxIIIIIIIIxxooooooo",
  "oooooooxxIIIIIIIIxxooooooo",
  "ooooooooooooopoooooooooooo",
  "ooooooooooppopssoooooooooo",
  "oooooooooooooopooooooooooo",
  "oooooooooosppppooooooooooo",
  "ooooooooooopoooooooooooooo",
  "oooooooooooppppsoooooooooo",
  "ooooooooooopoopooooooooooo",
  "oooooooooooppppooooooooooo",
  "oooooooooooooopooooooooooo",
  "oooooooooopspppooooooooooo",
  "oooooooxIIIIIIIIIIxooooooo",
  "oooooooxIIIIIIIIIIxooooooo",
  "oooooooxIIIIIIIIIIxooooooo",
  "oooooooxIIIIIIIIIIxooooooo",
  "WWWWWWWWWWWWWWWWWWWWWWWWWW",
}, "Ips")

local INK = { 24, 16, 41 }
local BOARD = { { 140, 115, 156 }, { 107, 82, 132 }, { 82, 57, 107 }, { 57, 41, 82 }, { 41, 24, 57 } }
local STONE = { { 181, 173, 206 }, { 132, 123, 165 }, { 99, 90, 132 }, { 66, 57, 99 }, { 41, 33, 66 } }
local LACQUER = { { 156, 82, 123 }, { 107, 49, 90 }, { 74, 33, 66 }, { 49, 24, 49 } }
local GOLD = { { 255, 231, 148 }, { 222, 165, 74 }, { 148, 90, 57 } }
local CLOTH = { { 181, 74, 123 }, { 148, 49, 99 }, { 107, 33, 82 }, { 74, 24, 66 } }
local PAPER = { { 189, 181, 231 }, { 148, 140, 206 }, { 107, 99, 173 }, { 82, 74, 140 } }
local MOON = { { 255, 247, 222 }, { 247, 222, 181 }, { 222, 181, 165 } }
local ROPE = { { 239, 222, 189 }, { 181, 148, 132 } }
local FLAME = { { 255, 255, 231 }, { 255, 222, 115 }, { 247, 148, 66 } }
local WAX = { { 255, 247, 222 }, { 206, 189, 189 } }
local THICK = 13 -- how many lines of the edge of a floor are seen

local function isBoards(x, y)
  local letter = GhostFloor.FLOOR:letter(x, y)
  return letter == "I" or letter == "x"
end

-- A cell of boards that go away from us.
local function boards(c, x, y)
  local left, top = x * CELL, y * CELL
  c:box(BOARD[3], left, top, CELL, CELL)
  for line = 0, 1 do
    local from = left + line * 8
    c:box(BOARD[2], from, top, 1, CELL)
    c:box(BOARD[4], from + 7, top, 1, CELL)
    for i = 0, 2 do
      local spot = math.floor(Pixels.chance(x * 2 + line, y * 3 + i, 9) * 11)
      c:box(i == 1 and BOARD[2] or BOARD[4], from + 2 + i * 2 - (i > 1 and 1 or 0), top + spot, 1, 4)
    end
    if (x * 2 + y * 3 + line) % 5 == 0 then
      c:box(BOARD[5], from + 1, top + 9, 6, 1)
      c:dot(INK, from + 3, top + 7)
      c:dot(INK, from + 3, top + 12)
    end
  end
end

-- The edge of a floor towards us.
local function edge(c, x, y, tones)
  local left, top = x * CELL, (y + 1) * CELL
  c:box(INK, left, top - 1, CELL, 1)
  c:box(tones[2], left, top, CELL, 1)
  c:box(tones[3], left, top + 1, CELL, 4)
  c:box(tones[4], left, top + 5, CELL, THICK - 6)
  c:box(tones[5], left, top + 7, CELL, 1)
  c:box(tones[5], left + 7 + x % 2 * 4, top + 1, 1, 6)
  c:box(INK, left, top + THICK - 1, CELL, 1)
end

local function rim(c, x, y)
  local left, top = x * CELL, y * CELL
  if not isBoards(x - 1, y) then c:box(INK, left, top, 1, CELL + THICK) end
  if not isBoards(x + 1, y) then c:box(INK, left + CELL - 1, top, 1, CELL + THICK) end
  if not isBoards(x, y - 1) and y > 3 then c:box(INK, left, top, CELL, 1) end
end

-- A slab of stone in the air, broken below.
local function slab(c, x, y)
  local left, top = x * CELL, y * CELL
  for line = 0, 27 do
    local broken = math.floor((line - 14) * 0.42 + Pixels.chance(x, line, 3) * 2)
    local cut = line < 2 and 2 - line or line > 14 and broken or 0
    local tone = line < 1 and INK or line < 14 and STONE[3] or line < 16 and STONE[2] or STONE[line < 21 and 4 or 5]
    c:box(INK, left + cut, top + line, CELL - cut * 2, 1)
    c:box(tone, left + cut + 1, top + line, CELL - cut * 2 - 2, 1)
  end
  c:box(STONE[2], left + 2, top + 1, 12, 1)
  c:box(STONE[2], left + 1, top + 2, 1, 11)
  c:box(STONE[4], left + 4, top + 4, 8, 8)
  c:box(STONE[3], left + 5, top + 5, 6, 6)
  c:box(PAPER[1], left + 7, top + 6, 2, 4)
  c:box(PAPER[1], left + 6, top + 7, 4, 2)
end

-- Posts at the side of a floor, and the rope from one to the next, with its
-- papers.
local function rope(c, x, y, isFirst)
  local at = x * CELL + 6
  if isFirst or y % 2 == 0 then
    c:box(INK, at - 1, y * CELL - 6, 6, 18)
    c:box(LACQUER[2], at, y * CELL - 5, 4, 16)
    c:box(LACQUER[1], at, y * CELL - 5, 1, 16)
    c:box(GOLD[2], at, y * CELL - 5, 4, 3)
    c:box(GOLD[1], at, y * CELL - 5, 2, 1)
  else
    c:box(ROPE[1], at + 1, y * CELL - 4, 1, 16)
    c:box(ROPE[2], at + 2, y * CELL - 4, 1, 16)
    for line = 0, 6 do c:box(PAPER[1], at + 3 + line % 4, y * CELL + line, 3, 1) end
  end
end

-- Of cloth, from the door on.
local function carpet(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(GOLD[2], x + 1, y, w - 2, h)
  c:box(CLOTH[2], x + 3, y, w - 6, h)
  c:box(CLOTH[1], x + 3, y, 1, h)
  c:box(CLOTH[3], x + w - 5, y, 2, h)
  for line = y + 5, y + h - 6, 12 do
    for i = 0, 3 do
      c:box(CLOTH[4], x + w / 2 - 1 - i, line + i, 2 + i * 2, 1)
      c:box(CLOTH[4], x + w / 2 - 1 - i, line + 7 - i, 2 + i * 2, 1)
    end
    c:box(GOLD[2], x + w / 2 - 1, line + 3, 2, 2)
  end
end

-- A sliding door of paper with the night behind it.
local function screen(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  for line = 1, h - 2 do
    for i = 1, w - 2 do c:dot(Pixels.tone(PAPER, line / h * 0.9 + 0.12, x + i, y + line, 0.7), x + i, y + line) end
  end
  for i = 8, w - 2, 8 do c:box(LACQUER[4], x + i, y + 1, 1, h - 2) end
  for line = 8, h - 2, 9 do c:box(LACQUER[4], x + 1, y + line, w - 2, 1) end
end

local SPIRIT = { ".......#......", "......##......", ".....###...#..", "....####..##..",
  "..#.#####.##..", ".##.########..", ".##########.#.", "####..#..####.", "###...#...###.", "####..#..####.",
  "#############.", ".###########..",
  "..#########...", "....#####....." }

-- The round window over MORTY, with the moon and a flame that looks back.
local function window(c, x, y)
  for line = -21, 21 do
    for i = -21, 21 do
      local far = math.sqrt(i * i + line * line)
      local tone = far <= 16 and Pixels.tone(MOON, far / 18, x + i, y + line, 0.6)
        or far <= 17 and INK or far <= 19.5 and (i + line < 0 and GOLD[1] or GOLD[2]) or INK
      if far <= 20.6 then c:dot(tone, x + i, y + line) end
    end
  end
  c:stamp(SPIRIT, { ["#"] = LACQUER[3] }, x - 6, y - 8)
end

-- A cloth that hangs from the beam, held at a side.
local function drape(c, x, y, side)
  for line = 0, 33 do
    local w = math.floor(26 - line * 0.55 + (line > 24 and (line - 24) * 0.9 or 0))
    for i = 0, w - 1 do
      local fold = (i + math.floor(line * 0.2)) % 7
      local tone = i == w - 1 and INK or i == w - 2 and GOLD[2] or CLOTH[fold < 2 and 1 or fold < 4 and 2 or 3]
      c:dot(tone, side > 0 and x + i or x - i, y + line)
    end
  end
  c:box(GOLD[1], side > 0 and x or x - 14, y + 23, 15, 2)
end

local function pillar(c, x)
  c:box(INK, x, 0, 14, 48)
  for i = 0, 11 do c:box(LACQUER[i < 2 and 2 or i < 4 and 1 or i < 8 and 2 or 3], x + 1 + i, 0, 1, 48) end
  for _, y in ipairs({ 8, 40 }) do
    c:box(INK, x - 1, y, 16, 7)
    c:box(GOLD[2], x, y + 1, 14, 5)
    c:box(GOLD[1], x + 1, y + 1, 5, 2)
    c:box(GOLD[3], x + 9, y + 1, 5, 5)
  end
end

local function wall(c, wide)
  c:box(LACQUER[4], 0, 0, wide, 48)
  for x = 10, wide - 50, 48 do screen(c, x, 11, 44, 29) end
  local middle = wide / 2
  c:box(LACQUER[4], middle - 46, 8, 92, 34)
  window(c, middle, 25)
  drape(c, middle - 47, 8, 1)
  drape(c, middle + 46, 8, -1)
  for _, beam in ipairs({ { 0, 9 }, { 40, 8 } }) do
    c:box(INK, 0, beam[1], wide, beam[2])
    c:box(LACQUER[2], 0, beam[1] + 1, wide, beam[2] - 3)
    c:box(LACQUER[1], 0, beam[1] + 1, wide, 1)
    c:box(LACQUER[3], 0, beam[1] + beam[2] - 3, wide, 2)
  end
  for _, x in ipairs({ 1, 97, 147, 255, 305, 401 }) do pillar(c, x) end
end

-- The wall before us, from above.
local function front(c, wide, high)
  c:box(INK, 0, high - CELL, wide, CELL)
  c:box(LACQUER[1], 0, high - CELL + 1, wide, 1)
  c:box(LACQUER[2], 0, high - CELL + 2, wide, 5)
  c:box(LACQUER[3], 0, high - CELL + 7, wide, 4)
end

-- Pillars that stand alone in the abyss with candles on them: the middle of
-- their tops, and half their width.
GhostFloor.PILLARS = { { 66, 122, 12 }, { 118, 184, 10 }, { 58, 246, 13 }, { 350, 122, 12 }, { 300, 176, 10 },
  { 358, 240, 13 } }

-- The tall ones on the two floors, by the cell of their flame.
GhostFloor.CANDLES = { { 8, 2 }, { 17, 2 }, { 8, 15 }, { 17, 15 } }

local STUBS = { { -6, 1, 5 }, { 1, -3, 9 }, { 6, 3, 4 } } -- candles: where, and how tall

local function stub(c, x, y, tall)
  c:box(INK, x - 3, y - tall - 1, 6, tall + 2)
  c:box(WAX[2], x - 2, y - tall, 4, tall)
  c:box(WAX[1], x - 2, y - tall, 2, tall)
  c:box(FLAME[3], x - 1, y - tall - 5, 2, 5)
  c:box(FLAME[2], x - 2, y - tall - 3, 4, 2)
  c:box(FLAME[1], x - 1, y - tall - 3, 2, 2)
end

local function pillarTop(c, x, y, half)
  for line = -half, half do
    for i = -half, half do
      local far = math.sqrt(i * i + line * line) / half
      local tone = far > 0.93 and INK or far > 0.78 and (i + line < 0 and STONE[1] or STONE[3])
        or far > 0.7 and STONE[4] or Pixels.chance(i, line, half) > 0.9 and STONE[4] or STONE[2]
      if far <= 1.03 then c:dot(tone, x + i, y + line) end
    end
  end
  for _, one in ipairs(STUBS) do stub(c, x + one[1], y + one[2], one[3]) end
end

local function draw(c)
  local floor = GhostFloor.FLOOR
  wall(c, floor.wide)
  front(c, floor.wide, floor.high)
  floor:cells(function(x, y, letter)
    if letter == "s" then return slab(c, x, y) end
    if not isBoards(x, y) then return end
    boards(c, x, y)
    if y < 19 and not isBoards(x, y + 1) then edge(c, x, y, BOARD) end
    rim(c, x, y)
  end)
  carpet(c, 192, 256, 32, 64)
  carpet(c, 192, 48, 32, 48)
  floor:cells(function(x, y, letter)
    if letter == "x" and (x == 7 or x == 18) then rope(c, x, y, y == 3 or y == 5) end
  end)
  for _, one in ipairs(GhostFloor.PILLARS) do pillarTop(c, one[1], one[2], one[3]) end
end

-- A tall candle on a foot of brass, a cell wide.
local function candle()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 2, 27, 12, 5)
    c:box(GOLD[3], 3, 28, 10, 3)
    c:box(GOLD[1], 4, 28, 6, 1)
    c:box(INK, 5, 21, 6, 7)
    c:box(GOLD[3], 6, 21, 4, 8)
    c:box(GOLD[1], 7, 21, 1, 7)
    c:box(INK, 2, 18, 12, 5)
    c:box(GOLD[3], 3, 19, 10, 3)
    c:box(GOLD[1], 4, 19, 6, 1)
    c:box(WAX[2], 5, 11, 6, 8)
    c:box(WAX[1], 5, 11, 4, 8)
    c:box(WAX[1], 4, 12, 1, 3)
    c:box(FLAME[3], 6, 3, 4, 7)
    c:box(FLAME[3], 7, 1, 2, 2)
    c:box(FLAME[2], 7, 4, 2, 6)
    c:box(FLAME[1], 7, 6, 2, 3)
  end)
end

-- The GYM's statue: a lantern of stone with a ghost's face in its light.
local function lantern()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 1, 25, 14, 7)
    c:box(STONE[3], 2, 26, 12, 5)
    c:box(STONE[2], 2, 26, 12, 1)
    c:box(GOLD[2], 5, 28, 6, 2)
    c:box(INK, 4, 18, 8, 8)
    c:box(STONE[3], 5, 18, 6, 8)
    c:box(STONE[2], 5, 18, 2, 8)
    c:box(INK, 1, 6, 14, 13)
    c:box(STONE[3], 2, 7, 12, 11)
    c:box(FLAME[2], 4, 8, 8, 8)
    c:box(FLAME[1], 5, 9, 6, 4)
    c:box(LACQUER[3], 5, 10, 2, 2)
    c:box(LACQUER[3], 9, 10, 2, 2)
    c:box(LACQUER[3], 6, 13, 4, 1)
    for line = 0, 6 do
      c:box(INK, 7 - line, line, 2 + line * 2, 1)
      c:box(STONE[line < 3 and 1 or 2], 8 - line, line, line * 2, 1)
    end
    c:box(STONE[4], 1, 6, 14, 1)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function GhostFloor.add(pieces)
  pieces.ghostFloor = GhostFloor.FLOOR:piece(draw)
  pieces.candle = { draw = candle, high = 2, solid = { ".", "#" } }
  pieces.ghostLantern = { draw = lantern, high = 2, solid = { ".", "#" } }
  return pieces
end

return GhostFloor
