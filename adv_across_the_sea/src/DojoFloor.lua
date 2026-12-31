-- The GYM of Cianwood City: a dojo of straw mats between two streams inside
-- the rock, and before it a waterfall as wide as the room
-- (src/DojoFall.lua).
--
--   .  mats   s  bare stone, wet from the waterfall   R  the rock of the cave
--   o  water   F  the stones before us
local folder = (...):gsub("[^.]+$", "")
local DojoFall = require(folder .. "DojoFall")
local GymRoom = require(folder .. "GymRoom")
local HoleFloor = require(folder .. "HoleFloor")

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

local INK, BANK = { 82, 57, 66 }, { 49, 107, 181 }
local WATER = { { 123, 189, 247 }, { 90, 165, 231 } }
local FOAM = { { 214, 239, 255 }, { 165, 206, 239 }, { 206, 239, 255 } }
local STONE = { { 206, 206, 214 }, { 181, 181, 198 }, { 148, 148, 173 } }
local MAT = { { 239, 222, 148 }, { 222, 206, 132 }, { 198, 173, 99 }, { 107, 132, 82 } }
local TIMBER = { { 222, 181, 123 }, { 198, 148, 99 }, { 148, 99, 74 }, { 90, 66, 57 } }
local ROCK = { a = { 214, 181, 148 }, b = { 189, 148, 123 }, c = { 156, 115, 99 }, d = { 107, 74, 74 } }
local ROUGH = { "aaaaaaabbaaaaabc", "abaaabbbbaaabbbc", "bbbabbbccbabbbcc", "bbbbbbccdbbbbccd", "cbbbccddacbbccda",
  "dcccddaaaacccdaa", "addddaaabaadddab", "aaaaaabbbbaaaabb", "aaabbaaaaaaabaaa", "aabbbbaaabbabbba",
  "abbbbcbabbbbbbcb", "bbbbccdbbbbbbccd", "cbbccddacbbbccda", "dccddaaaadcccdaa", "addaaabaaaddaaba",
  "aaaaabbbaaaaabbb" }

local RIPPLES = { "................", "...##...........", ".##..##.........", "................", "..........##....",
  "........##..##..", "................", "................" }

local function water(x, y)
  local at = (x % CELL + math.floor(y % CELL / 8) * 5) % CELL + 1
  return WATER[RIPPLES[y % 8 + 1]:sub(at, at) == "#" and 1 or 2]
end

local function slabs(x, y)
  local column, line = (x + math.floor(y / CELL) % 2 * CELL) % 32, y % CELL
  if column == 31 or line == 15 then return STONE[3] end
  return (column == 0 or line == 0) and STONE[1] or STONE[2]
end

-- Mats two cells long, two by two, that go one way and the other by turns.
local function mats(px, py)
  local x, y = px - 8 * CELL, py - (DojoFloor.TOP + 4) * CELL
  local isTurned = (math.floor(x / 32) + math.floor(y / 32)) % 2 == 1
  local along, across = isTurned and y or x, isTurned and x or y
  along, across = along % 32, across % CELL
  if across == 0 or across == 15 then return MAT[4] end
  if along == 0 or along == 31 then return MAT[3] end
  return MAT[across % 2 == 1 and 2 or 1]
end

local function rock(c)
  c:cells("R", function(_, _, left, top) c:stamp(ROUGH, ROCK, left, top) end)
  c:cells("R", function(x, y, left, top)
    if c:is("o", x + 1, y) then c:boxes({ { INK, 15, 0, 1, CELL }, { BANK, 16, 0, 4, CELL } }, left, top) end
    if c:is("o", x - 1, y) then c:boxes({ { INK, 0, 0, 1, CELL }, { BANK, -4, 0, 4, CELL } }, left, top) end
    if c:is("o", x, y + 1) then
      c:boxes({ { ROCK.c, 0, 6, 16, 10 }, { ROCK.d, 0, 12, 16, 3 }, { INK, 0, 15, 16, 1 },
        { BANK, 0, 16, 16, 4 } }, left, top)
    end
    if GymRoom.pick(x, y, 6) == 0 then
      c:boxes({ { { 115, 165, 82 }, 3, 1, 7, 2 }, { { 82, 132, 74 }, 4, 3, 5, 1 } }, left, top)
    end
  end)
end

-- The beams beside the streams.
local function kerbs(c)
  local top, high = DojoFloor.TOP * CELL, 17 * CELL
  for _, left in ipairs({ 128, 280 }) do
    c:boxes({ { TIMBER[4], 0, 0, 8, high }, { TIMBER[2], 1, 0, 6, high }, { TIMBER[1], 1, 0, 2, high } }, left, top)
    for y = top + 15, top + high, CELL do c:box(TIMBER[3], left + 1, y, 6, 1) end
  end
  c:box(BANK, 18 * CELL, top, 4, high)
  c:shade(136, top, 5, high)
  c:boxes({ { STONE[3], 128, 144, 160, 2 }, { { 57, 57, 82 }, 128, 143, 160, 1 } })
end

local WHIRL = { x = 208, y = 303, half = 23 }

-- The sign of the storm, woven in the mats: three arms that turn in a ring.
local function whirl(c)
  local half = WHIRL.half
  for dy = -half, half do
    for dx = -half, half do
      local far = math.sqrt((dx + 0.5) ^ 2 + (dy + 0.5) ^ 2)
      local turn = (math.atan2(dy + 0.5, dx + 0.5) / (2 * math.pi) * 3 + far / half * 1.05) % 1
      local isArm = turn < 0.42 and far > 4 and far <= half - 4
      local tone = far > half - 1.3 and { 57, 74, 123 } or isArm and { 255, 247, 231 } or { 74, 107, 173 }
      if far <= half then c:dot(tone, WHIRL.x + dx, WHIRL.y + dy) end
    end
  end
end

local BOULDER = { "......kkkk......", "....kkaaabkk....", "...kaaaaabbbk...", "..kaaaabbbbbck..", ".kaaabbabbbccck.",
  ".kaabbbbbbccbck.", "kaabbbabbbccccdk", "kabbbbbbcccbcddk", "kbbbabbccbcccddk", "kbbbbbccccccdddk",
  ".kbbccccccdddkk.", "..kkkddddddkkf..", "...ffkkkkkfff...", ".....fffff......" }
local KOI = { "..aa....a", ".aaawwaa.", "kaawwaaa.", ".aaaawaa.", "..aa....a" }
local BOULDERS = { { 52, 200 }, { 84, 280 }, { 48, 350 }, { 304, 216 }, { 336, 300 }, { 300, 372 } }
local SWIMMERS = { { 40, 240 }, { 100, 320, true }, { 60, 398 }, { 350, 250, true }, { 312, 340 }, { 344, 400, true } }
local GLINTS = { { 36, 268 }, { 110, 226 }, { 70, 372 }, { 330, 196 }, { 360, 330 }, { 310, 396 }, { 88, 180 },
  { 340, 180 } }

local function streams(c)
  for _, one in ipairs(BOULDERS) do
    c:stamp(BOULDER, { k = { 74, 57, 74 }, a = { 214, 214, 222 }, b = STONE[2], c = STONE[3], d = { 115, 107, 140 },
      f = { 222, 239, 255 } }, one[1], one[2])
  end
  for _, one in ipairs(SWIMMERS) do
    c:placed(KOI, { a = { 247, 132, 74 }, w = { 255, 247, 231 }, k = { 66, 49, 66 } }, one[1], one[2], one[3])
  end
  for _, one in ipairs(GLINTS) do
    c:box(FOAM[3], one[1], one[2], 8, 1)
    c:box(FOAM[3], one[1] + 3, one[2] + 2, 9, 1)
  end
end

local function puddles(c)
  for _, one in ipairs({ { 150, 158 }, { 226, 176 }, { 262, 150 } }) do
    c:boxes({ { FOAM[1], 0, 0, 9, 1 }, { FOAM[2], 1, 1, 7, 2 }, { FOAM[1], 3, 3, 4, 1 } }, one[1], one[2])
  end
end

-- The stones before us, at the foot of the room.
local function front(c)
  local top = c.height - CELL
  c:box({ 74, 57, 74 }, 0, top, c.width, CELL)
  for x = 0, c.width - 1, 24 do
    c:boxes({ { { 123, 107, 115 }, 1, 1, 22, 7 }, { { 156, 140, 140 }, 1, 1, 22, 1 },
      { { 123, 107, 115 }, -11, 9, 22, 6 },
      { { 156, 140, 140 }, -11, 9, 22, 1 } }, x, top)
  end
end

local function draw(c)
  c:tiles("o", water)
  DojoFall.water(c)
  rock(c)
  c:tiles("s", slabs)
  c:tiles(".", mats)
  kerbs(c)
  whirl(c)
  streams(c)
  puddles(c)
  DojoFall.things(c)
  front(c)
end

local hidden

-- What stands before the waterfall, the same in all its pictures.
local function before()
  if hidden then return hidden end
  local room = GymRoom.new(DojoFloor.FLOOR)
  rock(room)
  DojoFall.things(room)
  hidden = room.pixels
  return hidden
end

-- The streams under the waterfall, where its foam leaves them open.
local function foot(c)
  local top = DojoFall.BOTTOM
  for y = top, DojoFall.CELLS * CELL - 1 do
    for x = DojoFall.LEFT, DojoFall.LEFT + DojoFall.WIDE - 1 do c:dot(water(x, y), x, y) end
  end
end

-- The waterfall alone, in one of its pictures.
local function fall(frame)
  local room = GymRoom.new(DojoFloor.FLOOR)
  foot(room)
  DojoFall.water(room, frame)
  for at in pairs(before()) do room.pixels[at] = nil end
  return { width = DojoFloor.FLOOR.wide, height = DojoFall.CELLS * CELL, pixels = room.pixels }
end

-- `pieces`: those of src/Furniture.lua.
function DojoFloor.add(pieces)
  pieces.rockDojo = GymRoom.piece(DojoFloor.FLOOR, draw)
  pieces.dojoFall = { draw = fall, high = DojoFall.CELLS, flat = true, frames = DojoFall.FRAMES }
  return pieces
end

return DojoFloor
