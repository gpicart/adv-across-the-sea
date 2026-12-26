-- The rooms of Johto's LEAGUE, whole: walls, floor, what there is instead of
-- floor, and the doors that close them.  They follow Crystal's plans, each in
-- the colours of who waits there.  A room is written with letters:
--
--   .  floor   W  wall   F  the front of a step   s  its stairs
--   ~  a pit: water, lava or the dark   c  carpet   d  the floor of the dais
local folder = (...):gsub("[^.]+$", "")
local DragonFloor = require(folder .. "DragonFloor")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local LeagueRooms = {}

local CELL, WIDE, DOOR = 16, 160, 64 -- pixels; where a door begins
local GOLD = { { 255, 239, 156 }, { 239, 189, 74 }, { 181, 123, 49 }, { 115, 74, 41 } }
local STEEL = { { 239, 247, 255 }, { 198, 206, 222 }, { 148, 156, 181 }, { 99, 107, 140 } }
local RED = { { 247, 123, 107 }, { 214, 66, 66 }, { 165, 41, 57 }, { 115, 24, 49 } }

local FRONT = { "WWWWccWWWW", "WWWWccWWWW" }
local HEAD = { "WWWWWWWWWW", "WWWW..WWWW", "WWWW..WWWW", "..........", "FFFFssFFFF" }
local VESTIBULE = { "....cc....", "....cc...." }

local function plan(...)
  local out = {}
  for _, part in ipairs({ HEAD, { ... }, FRONT, VESTIBULE }) do
    for _, row in ipairs(part) do out[#out + 1] = row end
  end
  return out
end

-- `floor`, `wall` and `trim` from light to dark, `ink`, and `pit`: what is
-- below, with its own tones.
LeagueRooms.ROOMS = {
  will = {
    rows = plan("..........", "~~......~~", "~~......~~", "~~......~~", "~~......~~", "~~~~..~~~~", "~~~~..~~~~",
      "~~~~..~~~~", "~~~~..~~~~"),
    floor = { { 239, 231, 255 }, { 214, 198, 247 }, { 189, 165, 231 }, { 156, 132, 206 } },
    wall = { { 173, 148, 222 }, { 132, 107, 198 }, { 99, 74, 165 }, { 66, 49, 123 } },
    trim = { { 255, 198, 231 }, { 239, 140, 206 }, { 189, 90, 173 }, { 123, 58, 132 } }, ink = { 49, 33, 90 },
    pit = "water", tones = { { 57, 90, 189 }, { 74, 123, 214 }, { 99, 156, 239 }, { 156, 206, 255 } },
  },
  koga = {
    rows = plan("..........", "..........", "..........", "..........", "..........", "..........", "..........",
      "..........", ".........."),
    floor = { { 206, 231, 156 }, { 181, 214, 132 }, { 148, 189, 107 }, { 115, 156, 90 } },
    wall = { { 189, 140, 99 }, { 148, 99, 74 }, { 115, 74, 66 }, { 74, 49, 58 } },
    trim = { { 222, 173, 239 }, { 173, 115, 206 }, { 123, 74, 165 }, { 82, 49, 115 } }, ink = { 49, 33, 49 },
  },
  bruno = {
    rows = plan("..........", "~~......~~", "~~......~~", "~~......~~", "~~......~~", "~~~~..~~~~", "~~~~..~~~~",
      "~~~~..~~~~", "~~~~..~~~~"),
    floor = { { 247, 231, 189 }, { 231, 206, 156 }, { 206, 173, 123 }, { 165, 132, 99 } },
    wall = { { 206, 156, 123 }, { 173, 115, 90 }, { 132, 82, 74 }, { 90, 57, 58 } },
    trim = { { 255, 181, 107 }, { 231, 115, 66 }, { 181, 66, 49 }, { 115, 41, 41 } }, ink = { 57, 33, 41 },
    pit = "lava", tones = DragonFloor.LAVA,
  },
  karen = {
    rows = plan("..........", "..........", "~~......~~", "~~......~~", "~~......~~", "~~......~~", "~~~~..~~~~",
      "~~~~..~~~~", "~~~~..~~~~"),
    floor = { { 181, 173, 206 }, { 148, 140, 181 }, { 123, 115, 156 }, { 90, 82, 132 } },
    wall = { { 107, 99, 140 }, { 74, 66, 107 }, { 49, 45, 82 }, { 33, 28, 58 } },
    trim = { { 255, 206, 132 }, { 222, 123, 90 }, { 165, 57, 82 }, { 99, 33, 66 } }, ink = { 24, 20, 41 },
    pit = "dark", tones = { { 24, 20, 49 }, { 33, 28, 66 }, { 49, 41, 90 }, { 156, 148, 206 } },
  },
  lance = {
    rows = { "WWWW..WWWW", "WWWW..WWWW", "WddddddddW", "WddddddddW", "WddddddddW", "WFFFssFFFW",
      "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W",
      "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W", "W...cc...W",
      "W...cc...W", "W...cc...W", "WWWWccWWWW", "WWWWccWWWW" },
    floor = { { 222, 231, 239 }, { 189, 198, 222 }, { 156, 165, 198 }, { 115, 123, 165 } },
    wall = { { 123, 156, 222 }, { 82, 115, 189 }, { 57, 82, 156 }, { 41, 57, 115 } },
    trim = GOLD, ink = { 24, 33, 74 },
  },
}

-- A slab of floor, one of each two with a rhombus on it.
local function slab(c, room, x, y)
  local tones, left, top = room.floor, x * CELL, y * CELL
  c:box(tones[2], left, top, CELL, CELL)
  c:box(tones[1], left, top, CELL, 1)
  c:box(tones[1], left, top, 1, CELL)
  c:box(tones[3], left, top + 15, CELL, 1)
  c:box(tones[3], left + 15, top, 1, CELL)
  c:dot(tones[2], left, top + 15)
  c:dot(tones[2], left + 15, top)
  if (x + y) % 2 == 1 then return end
  for line = 0, 15 do
    for column = 0, 15 do
      local far = math.abs(column - 7.5) + math.abs(line - 7.5)
      if far == 5 then c:dot(line < 8 and tones[3] or tones[1], left + column, top + line) end
    end
  end
end

-- The dais of the CHAMPION is of polished stone.
local function polished(c, room, x, y)
  local left, top = x * CELL, y * CELL
  c:box(room.floor[1], left, top, CELL, CELL)
  c:box(STEEL[1], left, top, 8, 8)
  c:box(STEEL[1], left + 8, top + 8, 8, 8)
end

local function carpet(c, room, x, y, at)
  local left, top = x * CELL, y * CELL
  c:box(RED[2], left, top, CELL, CELL)
  for line = 1, 15, 4 do
    for column = 1 + line % 8 / 2, 15, 4 do c:dot(RED[3], left + column, top + line) end
  end
  for side, dx in pairs({ [0] = -1, [15] = 1 }) do
    if at(x + dx, y) ~= "c" then
      local inside = side == 0 and 1 or -1
      c:box(room.ink, left + side, top, 1, CELL)
      c:box(GOLD[2], left + side + inside, top, 1, CELL)
      c:box(GOLD[1], left + side + inside * 2, top, 1, CELL)
      c:box(RED[3], left + side + inside * 3, top, 1, CELL)
    end
  end
  if y == #room.rows - 1 then c:box(GOLD[2], left, top + 14, CELL, 1) end
end

local PITS = {}

-- Slow water with its light broken in short lines.
function PITS.water(c, tones, x, y)
  local wave = math.sin(x * 0.19 + math.sin(y * 0.31) * 1.7) + math.sin(y * 0.83 + math.sin(x * 0.13) * 2.2)
  c:dot(tones[wave > 1.62 and 4 or wave > 0.75 and 3 or wave > -0.7 and 2 or 1], x, y)
end

function PITS.lava(c, tones, x, y) c:dot(tones[DragonFloor.heat(x, y)], x, y) end

-- The night, deeper downwards, and a few stars.
function PITS.dark(c, tones, x, y)
  local mist = math.sin(x * 0.07 + math.sin(y * 0.05) * 2) + math.sin(y * 0.09 + x * 0.03)
  local star = Pixels.chance(x, y, 11) > 0.988
  c:dot(star and tones[4] or mist > 1.1 and tones[3] or mist > 0 and tones[2] or tones[1], x, y)
end

-- The side of the floor above a pit, and its shade on what is below.
local function shore(c, room, x, y, at)
  local left, top = x * CELL, y * CELL
  if at(x, y - 1) ~= "~" then
    c:box(room.floor[1], left, top, CELL, 1)
    c:box(room.floor[4], left, top + 1, CELL, 6)
    c:box(room.floor[3], left, top + 2, CELL, 2)
    for column = 3, 15, 8 do c:box(room.wall[4], left + column, top + 1, 1, 6) end
    c:box(room.ink, left, top + 7, CELL, 1)
    c:box(room.tones[1], left, top + 8, CELL, 2)
  end
  for side, dx in pairs({ [0] = -1, [15] = 1 }) do
    local beside = at(x + dx, y)
    if beside ~= "~" and beside ~= "" then
      local inside = side == 0 and 1 or -1
      c:box(room.ink, left + side, top, 1, CELL)
      c:box(room.floor[4], left + side + inside, top, 1, CELL)
      c:box(room.tones[1], left + side + inside * 2, top, 1, CELL)
    end
  end
end

local function pit(c, room, x, y, at)
  for line = y * CELL, y * CELL + 15 do
    for column = x * CELL, x * CELL + 15 do PITS[room.pit](c, room.tones, column, line) end
  end
  shore(c, room, x, y, at)
end

-- The front of a step: its lip, and a band of trim over the stone.
local function step(c, room, x, y)
  local left, top = x * CELL, y * CELL
  slab(c, room, x, y)
  c:box(room.floor[1], left, top, CELL, 2)
  c:box(room.ink, left, top + 2, CELL, 1)
  c:box(room.trim[2], left, top + 3, CELL, 2)
  c:box(room.trim[3], left, top + 5, CELL, 1)
  c:box(room.wall[3], left, top + 6, CELL, 6)
  c:box(room.wall[2], left, top + 6, CELL, 1)
  for column = 7, 15, 8 do c:box(room.wall[4], left + column, top + 6, 1, 6) end
  c:box(room.ink, left, top + 12, CELL, 1)
  c:box(room.floor[4], left, top + 13, CELL, 2)
end

local function stairs(c, room, x, y, at)
  local left, top = x * CELL, y * CELL
  for tread = 0, 3 do
    c:box(room.floor[1], left, top + tread * 4, CELL, 2)
    c:box(room.floor[3], left, top + tread * 4 + 2, CELL, 1)
    c:box(room.floor[4], left, top + tread * 4 + 3, CELL, 1)
  end
  for side, dx in pairs({ [0] = -1, [13] = 1 }) do
    if at(x + dx, y) ~= "s" then
      c:box(room.ink, left + side, top, 3, CELL)
      c:box(GOLD[2], left + side + 1, top, 1, CELL - 1)
      c:box(GOLD[1], left + side + 1, top, 1, 2)
    end
  end
end

-- What is on the walls of each.
local SIGNS = {
  will = {
    "......####......", "...###AAAA###...", "..#AAAAAAAAAA#..", ".#AAA######AAA#.", "#AAA#BBWWBB#AAA#",
    "#AA#BBWWBBBB#AA#", "#AA#BBWBCCBB#AA#", "#AA#BBBCCCCB#AA#", "#AAA#BBBCCB#AAA#", ".#AAA######AAA#.",
    "..#AAAAAAAAAA#..", "...###AAAA###...", "......####......",
  },
  koga = {
    ".......##.......", "......#W#.......", "......#WA#......", ".....#WAA#......", ".##..#WAAB#.##..",
    "#WAA##WAAB#AAB#.", ".#WAAAAAAAAAB#..", "..#BAA###AAB#...", "..#WAA#.#AAB#...", "..#AAA###AAAB#..",
    ".#WAAAAAAAAAAB#.", "#AAB##AAB##BBB#.", ".##..#AAB#..##..", "......#BB#......", "......#B#.......",
    ".......#........",
  },
  bruno = {
    "...####.####....", "..#AAA##AAA#....", ".#WAAB#WAAB###..", ".#WAAB#WAAB#AA#.", "#WAAAB#AAAB#WAB#",
    "#WAAAB#AAAB#WAB#", "#WAAAB#AAAB#AAB#", "#AAAAAAAAAAAAAB#", "#AAAAAAAAAAAAAB#", "#AABBBBBBAAAAAB#",
    ".#AAAAAABAAAAB#.", "..#AAAAAAAAAB#..", "...#BAAAAAAB#...", "...#CCCCCCCC#...", "...#CWCCCCWC#...",
    "...##########...",
  },
  karen = {
    ".....#####......", "...##AAAA#......", "..#WAAAB#.......", ".#WAAAB#....#...", ".#WAAB#....#W#..",
    "#WAAAB#...#WWW#.", "#WAAB#.....#W#..", "#WAAB#......#...", "#WAAAB#.........", ".#WAAB#......#..",
    ".#WAAAB##..##A#.", "..#WAAAAB##AA#..", "...##AAAAAAB#...", ".....#####B#....", "..........#.....",
  },
}

local function sign(c, name, room, x, y)
  local rows = SIGNS[name]
  if not rows then return end
  c:stamp(rows, { ["#"] = room.ink, A = room.trim[2], B = room.trim[3], C = room.trim[4], W = room.trim[1] }, x, y)
end

local BANNER = {
  "GGGGGGGGGGGGGG", "gRRRRRRRRRRRRg", ".RRRRRRYYYRRR.", ".RRRRYYYYYYRR.", ".RRYYYRYYRRRR.", ".RRRRRRYYYRRR.",
  ".RRYRRRRYYYRR.", ".RYYRRRRRYYRR.", ".RYYRRRRYYYRR.", ".RYYYYYYYYRRR.", ".RRYYYYYYRRRR.", ".RRRRRRRRRRRR.",
  ".RrrrrrrrrrrR.", ".rrrrrrrrrrrr.", ".rrrr.rr.rrrr.", "..rr......rr..",
}

-- A wall down to the line `foot`: a ledge above, stones with a pillar every
-- two cells, and a skirting.
local function wall(c, name, room, foot)
  c:box(room.wall[3], 0, 0, WIDE, foot)
  for y = 7, foot - 8 do
    for x = 0, WIDE - 1 do
      local row = math.floor((y - 7) / 6)
      local across, down = (x + row % 2 * 6) % 12, (y - 7) % 6
      if across == 11 or down == 5 then c:dot(room.wall[4], x, y) elseif down == 0 then c:dot(room.wall[2], x, y) end
    end
  end
  c:box(room.ink, 0, 0, WIDE, 1)
  c:box(room.wall[1], 0, 1, WIDE, 2)
  c:box(room.trim[2], 0, 3, WIDE, 2)
  c:box(room.trim[3], 0, 5, WIDE, 1)
  c:box(room.ink, 0, 6, WIDE, 1)
  c:box(room.trim[3], 0, foot - 7, WIDE, 1)
  c:box(room.wall[2], 0, foot - 6, WIDE, 1)
  c:box(room.wall[4], 0, foot - 5, WIDE, 4)
  c:box(room.ink, 0, foot - 1, WIDE, 1)
  local middle = math.floor((foot - 14) / 2) + 7 - 8
  for _, x in ipairs({ 8, 40, 104, 136 }) do sign(c, name, room, x, middle + 1) end
end

local function pillars(c, room, foot)
  for _, x in ipairs({ -4, 28, 124, 156 }) do
    c:box(room.ink, x, 5, 8, foot - 5)
    c:box(room.wall[1], x + 1, 5, 2, foot - 6)
    c:box(room.wall[2], x + 3, 5, 3, foot - 6)
    c:box(room.wall[3], x + 6, 5, 1, foot - 6)
    for _, y in ipairs({ 5, foot - 6 }) do
      c:box(room.trim[2], x + 1, y, 6, 3)
      c:box(room.trim[1], x + 1, y, 6, 1)
    end
  end
end

-- The frame of a door two cells wide down to `foot`, open: dark inside.
local function doorway(c, room, foot)
  local top = foot - 32
  c:box(room.ink, DOOR - 5, top, 42, 32)
  c:box(GOLD[2], DOOR - 4, top + 1, 40, 31)
  c:box(GOLD[1], DOOR - 4, top + 1, 40, 1)
  c:box(GOLD[1], DOOR - 4, top + 1, 1, 31)
  c:box(GOLD[3], DOOR + 35, top + 2, 1, 30)
  c:box(GOLD[3], DOOR - 1, top + 5, 34, 27)
  c:box(room.ink, DOOR, top + 6, 32, 26)
  c:box(room.wall[4], DOOR + 2, top + 24, 28, 8)
  c:box(room.floor[4], DOOR + 4, top + 28, 24, 4)
  c:box(RED[2], DOOR + 14, top + 2, 4, 2)
end

-- A wall seen from inside, in front of the room: its top, and its face.
local function front(c, room, x, y, at)
  local left, top = x * CELL, y * CELL
  local first = y % 2 == 0
  c:box(room.wall[2], left, top, CELL, CELL)
  if first then
    c:box(room.ink, left, top, CELL, 1)
    c:box(room.wall[1], left, top + 1, CELL, 8)
    c:box(room.trim[2], left, top + 9, CELL, 2)
    c:box(room.trim[3], left, top + 11, CELL, 1)
    c:box(room.ink, left, top + 12, CELL, 1)
    c:box(room.wall[3], left, top + 13, CELL, 3)
  else
    c:box(room.wall[3], left, top, CELL, 11)
    for line = 1, 7, 6 do c:box(room.wall[4], left, top + line, CELL, 1) end
    c:box(room.wall[4], left + 5, top + 2, 1, 5)
    c:box(room.wall[4], left + 13, top + 8, 1, 3)
    c:box(room.wall[4], left, top + 11, CELL, 4)
    c:box(room.ink, left, top + 15, CELL, 1)
  end
  for side, dx in pairs({ [0] = -1, [15] = 1 }) do
    if at(x + dx, y) == "c" then c:box(room.ink, left + side, top, 1, CELL) end
  end
end

-- The side walls of the long hall, seen from above.
local function side(c, room, x, y)
  local left, top, near = x * CELL, y * CELL, x == 0 and 12 or 3
  c:box(room.wall[4], left, top, CELL, CELL)
  c:box(room.wall[3], left + (x == 0 and 0 or 5), top, 11, CELL)
  c:box(room.trim[2], left + near - (x == 0 and 1 or 0), top, 2, CELL)
  c:box(room.ink, left + (x == 0 and 15 or 0), top, 1, CELL)
  if y % 4 == 3 then
    c:box(room.ink, left + (x == 0 and 2 or 7), top + 2, 7, 12)
    c:box(room.wall[1], left + (x == 0 and 3 or 8), top + 3, 5, 10)
    c:box(STEEL[1], left + (x == 0 and 4 or 9), top + 4, 2, 4)
  end
end

-- A POKé BALL on the dais of the CHAMPION.
local function ball(c, room, x, y, size)
  for line = -size, size do
    for column = -size, size do
      local far = math.sqrt(column * column + line * line)
      if far <= size + 0.4 then
        local edge = far > size - 1 or math.abs(line) < 1 and far > 5 or far > 4 and far <= 5.4
        local tone = edge and room.floor[4] or far <= 4 and STEEL[1] or line < 0 and RED[1] or STEEL[1]
        c:dot(tone, x + column, y + line)
      end
    end
  end
end

local function cell(c, room, letter, x, y, at, top)
  if letter == "~" then return pit(c, room, x, y, at) end
  if letter == "F" then return step(c, room, x, y) end
  if letter == "s" then return stairs(c, room, x, y, at) end
  if letter == "c" then return carpet(c, room, x, y, at) end
  if letter == "d" then return polished(c, room, x, y) end
  if letter == "." then return slab(c, room, x, y) end
  if y >= #room.rows - (room.long and 2 or 4) then return front(c, room, x, y, at) end
  if y >= top then return side(c, room, x, y) end
end

local function draw(name)
  local room = LeagueRooms.ROOMS[name]
  room.long = name == "lance"
  local top = room.long and 2 or 3
  local function at(x, y)
    local row = room.rows[y + 1]
    return row and x >= 0 and row:sub(x + 1, x + 1) or ""
  end
  return Picture.draw(WIDE, #room.rows * CELL, function(c)
    for y = top, #room.rows - 1 do
      for x = 0, WIDE / CELL - 1 do cell(c, room, at(x, y), x, y, at, top) end
    end
    wall(c, name, room, top * CELL)
    pillars(c, room, top * CELL)
    doorway(c, room, top * CELL)
    c:box(room.floor[4], 0, top * CELL, WIDE, 3)
    if not room.long then return end
    for _, x in ipairs({ 9, 41, 105, 137 }) do
      c:stamp(BANNER, { G = GOLD[1], g = GOLD[3], R = RED[2], r = RED[3], Y = GOLD[1] }, x, 8)
    end
    ball(c, room, 80, 57, 15)
  end)
end

-- The two leaves of a door, closed.
local LEAF = {
  "SssssssssssssssK", "SsttttttttttttsK", "SstSSSSSSSSSStsK", "SstSsssssssssKsK", "SstSsssssssssKsK",
  "SstSsssssssggGGG", "SstSssssssgGrrrr", "SstSsssssgGrrrrr", "SstSssssgGrrrrRR", "SstSssssgGrrrRRR",
  "SstSssssgGrrr###", "SstSssssgG###WWW", "SstSssssgG###WWW", "SstSssssgGWWW###", "SstSssssgGWWWWWW",
  "SstSsssssgGWWWWW", "SstSssssssgGWWWW", "SstSsssssssggGGG", "SstSsssssssssKsK", "SstSsssssssssKsK",
  "SstKKKKKKKKKKKsK", "SsssssssssssssssK", "SttttttttttttttK", "SssssssssssssssK", "KKKKKKKKKKKKKKKK",
  "KKKKKKKKKKKKKKKK",
}

local function door()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    local colors = { S = STEEL[1], s = STEEL[2], t = STEEL[3], K = STEEL[4], g = GOLD[3], G = GOLD[2], r = RED[2],
      R = RED[1], W = STEEL[1], ["#"] = { 49, 49, 74 } }
    for line, row in ipairs(LEAF) do
      local half = row:sub(1, CELL)
      c:stamp({ half, }, colors, 0, line + 5)
      c:stamp({ half:reverse() }, colors, CELL, line + 5)
    end
    c:box({ 49, 49, 74 }, 15, 6, 2, 5)
    c:box({ 49, 49, 74 }, 15, 24, 2, 8)
  end)
end

-- What closes the way in: a piece of the front wall, with a grate in it.
local function gate(name)
  local room = LeagueRooms.ROOMS[name]
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    local function at(x, y) return y >= 0 and x >= 0 and x < 2 and "W" or "" end
    for x = 0, 1 do
      front(c, room, x, 0, at)
      front(c, room, x, 1, at)
    end
    c:box(room.ink, 2, 14, 28, 17)
    for x = 4, 27, 4 do
      c:box(STEEL[2], x, 15, 2, 15)
      c:box(STEEL[4], x + 1, 15, 1, 15)
    end
    c:box(GOLD[2], 2, 14, 28, 1)
    c:box(GOLD[3], 2, 22, 28, 2)
    c:box(GOLD[1], 2, 22, 28, 1)
  end)
end

local PINE = { { 189, 222, 107 }, { 132, 189, 82 }, { 82, 148, 74 }, { 49, 107, 74 }, { 33, 66, 66 } }
local TRUNK = { { 173, 123, 82 }, { 123, 82, 66 }, { 66, 41, 49 } }

-- A garden pine with its leaves in clouds.
local function tree()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    for x = 5, 26 do
      local tall = math.floor(math.sqrt(math.max(0, 1 - ((x - 15.5) / 11) ^ 2)) * 3)
      c:box({ 115, 156, 90 }, x, 28 - tall, 1, tall * 2 + 1)
    end
    c:box(TRUNK[3], 12, 18, 8, 12)
    c:box(TRUNK[2], 13, 18, 6, 11)
    c:box(TRUNK[1], 13, 18, 2, 10)
    c:box(TRUNK[3], 10, 28, 12, 1)
    local tones = { PINE[4], PINE[3], PINE[2], PINE[1] }
    c:balls(tones, { { 8, 16, 6 }, { 23, 16, 6 }, { 15.5, 17, 7 } }, { edge = PINE[5], leaves = 0.35, soft = 0.4 })
    c:balls(tones, { { 11, 8, 6 }, { 20, 8, 6 }, { 15.5, 6, 5.5 } }, { edge = PINE[5], leaves = 0.35, soft = 0.4 })
  end)
end

local function solids(rows)
  local out = {}
  for i, row in ipairs(rows) do out[i] = row:gsub("[W~F]", "#"):gsub("%w", ".") end
  return out
end

-- `pieces`: those of src/Furniture.lua.
function LeagueRooms.add(pieces)
  for name, room in pairs(LeagueRooms.ROOMS) do
    pieces[name .. "Room"] = { draw = function() return draw(name) end, high = #room.rows, flat = true,
      solid = solids(room.rows) }
    pieces[name .. "Gate"] = { draw = function() return gate(name) end, high = 2, flat = true, solid = { "##", "##" } }
  end
  pieces.leagueStatue = { pair = "building__pokemon_league", rows = { { 0x241 }, { 0x249 } }, bare = { 0x310, 0x311 },
    solid = { ".", "#" } }
  pieces.leagueDoor = { draw = door, high = 2, flat = true, solid = { "##", "##" } }
  pieces.ninjaTree = { draw = tree, high = 2, solid = { "..", "##" } }
  return pieces
end

return LeagueRooms
