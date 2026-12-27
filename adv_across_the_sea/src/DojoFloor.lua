-- The GYM of Cianwood City: a dojo of straw mats inside the rock, between two
-- streams, and before it a waterfall as wide as the room (src/FallDeep.lua).
--
--   .  mats   s  bare stone, wet from the waterfall   R  the rock of the cave
--   o  water, that is see-through here   F  the wall before us
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")
local Pixels = require(folder .. "Pixels")
local RockFace = require(folder .. "RockFace")

local DojoFloor = {}

local CELL = 16
DojoFloor.TOP = 9 -- the first row that is walked

local function rows()
  local out = {}
  for y = 0, 6 do out[y + 1] = "RRRRRooooooooooooooooRRRRR" end
  for y = 7, 8 do out[y + 1] = "RRooooooooooooooooooooooRR" end
  for y = DojoFloor.TOP, 25 do
    out[y + 1] = "RRoooooo" .. (y < DojoFloor.TOP + 4 and "s" or "."):rep(10) .. "ooooooRR"
  end
  out[27] = ("F"):rep(26)
  return out
end

DojoFloor.FLOOR = HoleFloor.new(rows(), ".s", "all")

-- The waterfall, in pixels, and the pool where it falls.
DojoFloor.FALL = { x = 80, y = 0, w = 256, h = 118 }
-- Stones in the water: their middle, and half their width.
DojoFloor.STONES = { { 68, 108, 17 }, { 350, 107, 18 }, { 102, 124, 12 }, { 316, 123, 12 }, { 46, 140, 9 },
  { 368, 146, 10 }, { 52, 206, 9 }, { 92, 262, 8 }, { 44, 330, 10 }, { 86, 384, 8 }, { 352, 214, 9 },
  { 322, 280, 8 }, { 366, 342, 10 }, { 326, 392, 9 } }
-- Those that part the waterfall as it comes down.
DojoFloor.LEDGES = { { 126, 72, 15 }, { 292, 80, 16 } }
-- The flames of the stone lamps.
DojoFloor.LAMPS = { { 120, 126 }, { 296, 126 } }

local INK = { 41, 33, 49 }
local MAT = { { 239, 222, 148 }, { 222, 198, 123 }, { 198, 173, 99 } }
local CLOTH = { { 123, 148, 90 }, { 90, 115, 74 } }
local STONE = { { 189, 189, 198 }, { 156, 156, 173 }, { 123, 123, 148 }, { 90, 90, 115 } }
local TIMBER = { { 206, 148, 99 }, { 165, 107, 74 }, { 115, 74, 57 } }
local ROPE = { { 255, 239, 189 }, { 231, 198, 132 }, { 181, 140, 90 } }
local PAPER = { { 255, 255, 255 }, { 214, 222, 239 } }

local function at(x, y) return DojoFloor.FLOOR:letter(x, y) end

-- Mats two cells long, two by two, that go one way and the other by turns.
local function mat(px, py)
  local x, y = px - 8 * CELL, py - (DojoFloor.TOP + 4) * CELL
  local isAcross = (math.floor(x / 32) + math.floor(y / 32)) % 2 == 0
  local along, across = isAcross and x or y, isAcross and y or x
  local a, b = along % 32, across % CELL
  if b == 0 or b == 15 then return CLOTH[b == 15 and 2 or 1] end
  if a == 0 or a == 31 then return MAT[3] end
  local straw = Pixels.chance(math.floor(along / 5), across, 71)
  return MAT[b == 14 and 3 or straw < 0.2 and 3 or across % 2 == 0 and 1 or 2]
end

-- Great slabs, with water that stays on them.
local function slab(px, py)
  local row = math.floor((py - DojoFloor.TOP * CELL) / 21)
  local x, y = (px + row * 17) % 40, (py - DojoFloor.TOP * CELL) % 21
  if x == 39 or y == 20 then return STONE[4] end
  if x == 0 or y == 0 then return STONE[1] end
  local wet = Pixels.rough(px, 72, 30) + Pixels.rough(py + px * 0.2, 73, 14)
  if wet > 0.62 then return wet < 0.7 and { 214, 239, 255 } or { 115, 165, 206 } end
  return STONE[Pixels.chance(math.floor(px / 2), py, 74) < 0.15 and 3 or 2]
end

-- The side of what one walks on, where the water goes by.
local function kerb(c, x, y)
  local left, top = x * CELL, y * CELL
  for i = 0, CELL - 1 do
    local isJoint = (top + i) % 24 == 0
    if at(x + 1, y):find("[.s]") then
      c:box(isJoint and INK or STONE[2], left + 9, top + i, 6, 1)
      c:box(isJoint and INK or STONE[1], left + 9, top + i, 2, 1)
      c:dot(INK, left + 8, top + i)
      c:dot(TIMBER[3], left + 15, top + i)
    end
    if at(x - 1, y):find("[.s]") then
      c:box(isJoint and INK or STONE[3], left + 1, top + i, 6, 1)
      c:dot(INK, left + 7, top + i)
      c:dot(TIMBER[3], left, top + i)
    end
  end
end

-- The rock at both sides ends in the water without a straight line.
local function cliff(c)
  local floor = DojoFloor.FLOOR
  for y = 0, floor.high - CELL - 1 do
    local reach = y < 112 and 80 or 32
    local soft = y >= 100 and y < 112 and (112 - y) / 12 or 1
    if y < 112 then reach = 32 + 48 * soft end
    for side = 0, 1 do
      local rough = reach + Pixels.rough(y, 75 + side, 17) * 7
      for x = 0, math.floor(rough) do
        local px = side == 0 and x or floor.wide - 1 - x
        local dark = x > rough - 2 and 3 or y < 20 and 1 or 0
        c:dot(RockFace.color(px, y, 21, 15, dark), px, y)
      end
    end
  end
end

-- A thick rope before the waterfall, with strips of paper that hang from it.
local function rope(c)
  local fall = DojoFloor.FALL
  local function hang(x) return 60 + 13 * (1 - ((x - fall.w / 2) / (fall.w / 2)) ^ 2) end
  for x = -4, fall.w + 4 do
    local y = math.floor(hang(x))
    local half = 3 + math.floor(2.6 * (1 - math.abs(x - fall.w / 2) / (fall.w / 2)))
    for line = -half, half do
      local twist = (x + line * 2) % 9
      local tone = math.abs(line) == half and INK or twist < 2 and ROPE[3] or line < 0 and ROPE[1] or ROPE[2]
      c:dot(tone, fall.x + x, y + line)
    end
  end
  for i = 1, 5 do
    local x = math.floor(i / 6 * fall.w)
    local y = math.floor(hang(x)) + 5
    for part = 0, 3 do
      local left = fall.x + x - 4 + part % 2 * 4
      c:box(INK, left - 1, y + part * 6, 8, 7)
      c:box(PAPER[part % 2 + 1], left, y + part * 6, 6, 6)
    end
  end
end

local LAMP = {
  "......##......", ".....#aa#.....", "....#aabb#....", "..##aabbbb##..", ".#aaaabbbbcc#.", "#aaabbbbbbbccc#",
  ".############.", "...#a#yy#c#...", "...#a#YY#c#...", "...#a#yy#c#...", "..#aabbbbcc#..", "..##########..",
  "....#abbc#....", "....#abbc#....", "....#abbc#....", "...#aabbcc#...", "..#aabbbbcc#..", "..##########..",
}

local function lamps(c)
  for _, flame in ipairs(DojoFloor.LAMPS) do
    RockFace.boulder(c, flame[1], flame[2] + 15, 14)
    c:stamp(LAMP, { ["#"] = INK, a = STONE[1], b = STONE[2], c = STONE[3], y = { 255, 206, 90 },
      Y = { 255, 247, 181 } }, flame[1] - 7, flame[2] - 9)
  end
end

local LINES = { "..k..", "kkkkk", "..k..", ".k.k.", "k...k", ".....", ".kkk.", "...k.", "kkkkk", "..k..", ".kk.." }

-- What CHUCK thinks, written on a scroll that hangs from a stand.
local function scroll(c, x)
  local top = 113
  c:box(INK, x + 1, top, 14, 4)
  c:box(TIMBER[1], x + 2, top + 1, 12, 1)
  c:box(TIMBER[2], x + 2, top + 2, 12, 1)
  c:box(INK, x + 1, top + 4, 3, 26)
  c:box(INK, x + 12, top + 4, 3, 26)
  c:box(TIMBER[2], x + 2, top + 4, 1, 25)
  c:box(TIMBER[2], x + 13, top + 4, 1, 25)
  c:box({ 173, 66, 66 }, x + 4, top + 4, 8, 21)
  c:box(PAPER[1], x + 5, top + 6, 6, 17)
  c:stamp(LINES, { k = INK }, x + 5, top + 8)
  c:box(INK, x + 3, top + 25, 10, 2)
end

local CREST = { x = 208, y = 310, half = 25 }

-- The sign of the storm, woven in the mats: three arms that turn in a ring.
local function crest(c)
  local half = CREST.half
  for dy = -half, half do
    for dx = -half, half do
      local far = math.sqrt(dx * dx + dy * dy) / half
      local turn = (math.atan2(dy, dx) / (2 * math.pi) * 3 + far * 1.1) % 1
      local isArm = far > 0.12 and far < 0.8 and turn < 0.62 - far * 0.35
      local tone = far <= 1 and (far > 0.95 and INK or far > 0.86 and { 239, 231, 214 } or isArm
        and { 239, 231, 214 } or { 57, 90, 148 })
      if tone then c:dot(tone, CREST.x + dx, CREST.y + dy) end
    end
  end
end

local function front(c)
  local floor = DojoFloor.FLOOR
  local top = floor.high - CELL
  for x = 0, floor.wide - 1 do
    for y = 0, CELL - 1 do
      c:dot(y == 0 and INK or RockFace.color(x, top + y, 19, 10, y > 9 and 2 or 0), x, top + y)
    end
  end
end

local function draw(c)
  local floor = DojoFloor.FLOOR
  cliff(c)
  floor:cells(function(x, y, letter)
    if letter == "o" then kerb(c, x, y) end
    if not letter:find("[.s]") then return end
    for py = y * CELL, y * CELL + CELL - 1 do
      for px = x * CELL, x * CELL + CELL - 1 do c:dot(letter == "s" and slab(px, py) or mat(px, py), px, py) end
    end
  end)
  c:box(TIMBER[3], 8 * CELL, (DojoFloor.TOP + 4) * CELL - 2, 10 * CELL, 2)
  crest(c)
  -- The stone goes on a little into the pool, broken by the water.
  for px = 8 * CELL - 7, 18 * CELL + 6 do
    local reach = 5 + math.floor(Pixels.rough(px, 77, 12) * 3)
    for line = 1, reach do
      c:dot(line == reach and INK or line > reach - 3 and STONE[1] or STONE[2], px, DojoFloor.TOP * CELL - line)
    end
  end
  for _, one in ipairs(DojoFloor.LEDGES) do RockFace.boulder(c, unpack(one)) end
  for _, one in ipairs(DojoFloor.STONES) do RockFace.boulder(c, unpack(one)) end
  rope(c)
  lamps(c)
  scroll(c, 9 * CELL)
  scroll(c, 16 * CELL)
  front(c)
end

-- `pieces`: those of src/Furniture.lua.
function DojoFloor.add(pieces)
  pieces.rockDojo = DojoFloor.FLOOR:piece(draw)
  return pieces
end

return DojoFloor
