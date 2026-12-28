-- Ecruteak's GYM: a shrine over the dark, and between its two floors a way
-- that is not seen.  Who steps anywhere else falls (src/DeepFall.lua).
--
--   I  a floor of the shrine      x  the same, with a rope   s  a stone in the air
--   p  the way, not seen          o  the dark                W  a wall
local folder = (...):gsub("[^.]+$", "")
local GhostWall = require(folder .. "GhostWall")
local GymRoom = require(folder .. "GymRoom")
local HoleFloor = require(folder .. "HoleFloor")
local Picture = require(folder .. "Picture")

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

local INK, WHITE = { 41, 24, 57 }, { 255, 255, 255 }
local DEEP = { { 74, 57, 123 }, { 57, 41, 99 }, { 49, 33, 82 }, { 140, 115, 198 } }
local BOARD = { { 148, 123, 173 }, { 123, 99, 156 }, { 99, 74, 132 }, { 74, 49, 107 } }
local FRONT = { { { 99, 66, 107 }, 0, 7 }, { { 74, 49, 90 }, 4, 3 }, { INK, 7, 1 }, { INK, 0, 1 } }
local CLOTH = { { 189, 82, 115 }, { 165, 57, 99 }, { 198, 82, 107 }, { 90, 33, 74 } }
local BRASS, ROPE = { 231, 181, 82 }, { { 239, 132, 140 }, { 198, 82, 107 } }
local PAPER = { { 231, 222, 255 }, { 198, 189, 231 } }
local GOLD = GymRoom.GOLD

-- The dark, in slow waves with a mote here and there: one tile of two cells.
local function dark(x, y)
  local column, line = x % 32, y % 32
  if column == 7 and line == 9 or column == 23 and line == 22 then return DEEP[4] end
  if math.abs(column - 7) + math.abs(line - 9) == 1 then return DEEP[1] end
  local wave = 2.5 * math.sin(column / 32 * 6.283)
  wave = wave < 0 and math.ceil(wave) or math.floor(wave)
  return (line + wave) % 16 < 5 and DEEP[2] or DEEP[3]
end

local function boards(x, y)
  local line, row = y % 8, math.floor(y / 8)
  if line == 7 or (x + row % 2 * 16) % 32 == 0 then return BOARD[3] end
  return line == 0 and BOARD[1] or BOARD[2]
end

-- Knots, nails and scratches of old wood.
local function wear(c)
  c:cells("Ix", function(x, y, left, top)
    if x == 12 or x == 13 or x == 7 or x == 18 then return end
    local kind = GymRoom.pick(x, y, 7)
    if kind == 0 then
      c:box(BOARD[3], left + 4, top + 3, 4, 1)
      c:dot(BOARD[4], left + 5, top + 3)
    elseif kind == 1 or kind == 4 then
      c:dot(BOARD[4], left + 13, top + 11)
      c:dot(BOARD[4], left + 2, top + 4)
    elseif kind == 2 then
      c:line(BOARD[4], left + 3, top + 10, left + 9, top + 13)
    end
  end)
end

local DIAMOND = { "..g..", ".gog.", "go#og", ".gog.", "..g.." }

-- The carpet from the door to MORTY.
local function carpet(c)
  c:cells("I", function(x, _, left, top)
    if x ~= 12 and x ~= 13 then return end
    for line = 0, 15 do
      for column = 0, 15 do
        local isEdge = x == 12 and column < 2 or x == 13 and column > 13
        c:dot(isEdge and BRASS or CLOTH[(column + line) % 8 == 0 and 1 or 2], left + column, top + line)
      end
    end
    if x == 13 then c:stamp(DIAMOND, { g = BRASS, o = CLOTH[3], ["#"] = CLOTH[4] }, 206, top + 5) end
  end)
end

local function stones(c)
  c:cells("s", function(_, _, left, top)
    c:boxes({ { INK, 1, 2, 14, 13 }, { { 165, 156, 198 }, 2, 3, 12, 8 }, { { 198, 189, 222 }, 2, 3, 12, 1 },
      { { 115, 99, 148 }, 2, 11, 12, 3 } }, left, top)
  end)
end

local TORN = { "www", "ww.", ".ww", ".w." }

-- The ropes at both sides of a floor, with torn papers by the door.
local function ropes(c)
  c:cells("x", function(x, y, left, top)
    if x ~= 7 and x ~= 18 then return end
    local isLeft = x == 7
    c:boxes({ { INK, 0, 0, 5, 16 }, { ROPE[2], 1, 1, 3, 13 }, { ROPE[1], 1, 1, 1, 13 }, { BRASS, 0, 0, 5, 3 } },
      left + (isLeft and 2 or 9), top)
    if y > 15 and y % 2 == 0 then
      for i = 1, 2 do c:placed(TORN, { w = PAPER[i] }, left + (isLeft and 7 or 6), top + i * 4, not isLeft) end
    end
  end)
end

local WISP = { "......k...", ".....kak..", "....kaak..", "..k.kabk..", ".kakabbk..", ".kaabbbak.", "kaabbcbak.",
  "kabbcccbak", "kabccwcbak", "kabcwwcbak", "kaabcwcbak", ".kaabbbak.", "..kaaaak..", "...kkkk..." }
local BLUE = { k = { 49, 49, 115 }, a = { 74, 99, 198 }, b = { 99, 156, 239 }, c = { 165, 222, 255 }, w = WHITE }
local PINK = { k = { 74, 33, 99 }, a = { 140, 66, 181 }, b = { 206, 107, 222 }, c = { 247, 181, 247 }, w = WHITE }
local WISPS = { { 130, 110, BLUE }, { 268, 196, PINK, true }, { 24, 150, PINK }, { 384, 140, BLUE, true },
  { 96, 214, BLUE, true }, { 288, 104, PINK }, { 120, 168, PINK, true }, { 382, 282, PINK }, { 14, 286, BLUE },
  { 270, 236, BLUE } }
local SPARKS = { { 160, 136 }, { 250, 150 }, { 186, 212 }, { 100, 140 }, { 310, 150 }, { 64, 66 }, { 350, 72 },
  { 210, 170 } }

local function spirits(c)
  for _, one in ipairs(WISPS) do c:placed(WISP, one[3], one[1], one[2], one[4]) end
  for _, one in ipairs(SPARKS) do
    c:box({ 189, 165, 239 }, one[1] - 2, one[2], 5, 1)
    c:box({ 189, 165, 239 }, one[1], one[2] - 2, 1, 5)
    c:dot(WHITE, one[1], one[2])
  end
end

local WAX, FLAME = { 255, 247, 222 }, { { 255, 239, 148 }, { 247, 148, 66 } }
local PILLARS = { { 56, 96 }, { 328, 96 }, { 72, 200 }, { 312, 200 }, { 40, 250 }, { 344, 250 } }

-- A pillar that stands alone in the dark, with three candles on it.
local function pillar(c, x, y)
  c:oval(INK, x, y + 10, 13, 8)
  c:box(INK, x - 13, y + 10, 26, 12)
  c:oval(INK, x, y + 22, 13, 8)
  c:box(BOARD[3], x - 12, y + 10, 24, 12)
  c:oval(BOARD[3], x, y + 21, 12, 7)
  c:oval(BOARD[1], x, y + 9, 12, 7)
  c:box(BOARD[4], x + 5, y + 14, 6, 10)
  for _, one in ipairs({ { -6, 8 }, { 0, 13 }, { 6, 6 } }) do
    local left, tall = x + one[1], one[2]
    c:boxes({ { INK, -2, 7 - tall, 5, tall + 3 }, { WAX, -1, 8 - tall, 3, tall }, { FLAME[2], -1, 3 - tall, 3, 4 },
      { FLAME[1], 0, 5 - tall, 1, 1 }, { FLAME[2], 0, 2 - tall, 1, 1 } }, left, y)
  end
  for column = -12, 12 do
    local low = math.floor(7 * math.sqrt(1 - (column / 13) ^ 2))
    c:dot(GOLD[2], x + column, y + 11 + low)
    c:dot(GOLD[3], x + column, y + 12 + low)
  end
  c:box(WAX, x + 2, y + 14, 2, 5)
  c:box(WAX, x - 7, y + 12, 1, 4)
end

local function draw(c)
  c:tiles("opsWIx", dark)
  c:tiles("Ix", boards)
  c:rims("Ix", INK, BOARD[1], c:front(FRONT, INK, 8, 5, { 0.7, 0.7, 0.7 }))
  wear(c)
  carpet(c)
  stones(c)
  ropes(c)
  GhostWall.draw(c)
  spirits(c)
  for _, one in ipairs(PILLARS) do pillar(c, one[1], one[2]) end
end

local DARK = { 24, 16, 41 }
local STONE = { { 181, 173, 206 }, { 132, 123, 165 }, { 99, 90, 132 }, { 66, 57, 99 } }
local LIGHT = { { 255, 255, 231 }, { 255, 222, 115 } }

-- The GYM's statue: a lantern of stone with a ghost's face in its light.
local function lantern()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(DARK, 1, 25, 14, 7)
    c:box(STONE[3], 2, 26, 12, 5)
    c:box(STONE[2], 2, 26, 12, 1)
    c:box({ 222, 165, 74 }, 5, 28, 6, 2)
    c:box(DARK, 4, 18, 8, 8)
    c:box(STONE[3], 5, 18, 6, 8)
    c:box(STONE[2], 5, 18, 2, 8)
    c:box(DARK, 1, 6, 14, 13)
    c:box(STONE[3], 2, 7, 12, 11)
    c:box(LIGHT[2], 4, 8, 8, 8)
    c:box(LIGHT[1], 5, 9, 6, 4)
    c:box({ 74, 33, 66 }, 5, 10, 2, 2)
    c:box({ 74, 33, 66 }, 9, 10, 2, 2)
    c:box({ 74, 33, 66 }, 6, 13, 4, 1)
    for line = 0, 6 do
      c:box(DARK, 7 - line, line, 2 + line * 2, 1)
      c:box(STONE[line < 3 and 1 or 2], 8 - line, line, line * 2, 1)
    end
    c:box(STONE[4], 1, 6, 14, 1)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function GhostFloor.add(pieces)
  pieces.ghostFloor = GymRoom.piece(GhostFloor.FLOOR, draw)
  pieces.ghostLantern = { draw = lantern, high = 2, solid = { ".", "#" } }
  return pieces
end

return GhostFloor
