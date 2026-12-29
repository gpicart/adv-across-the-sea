-- Olivine City's lighthouse, from outside: a white tower on a round of stone,
-- with two bands of the sea's blue, a gallery with a rail and, under a blue dome,
-- the lens of its lamp, which turns (src/RoundTower.lua).  Its door is on the fourth of its seven cells.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local RoundTower = require(folder .. "RoundTower")

local Lighthouse = { FRAMES = 8, CELLS = 7, HIGH = 16, TOP = 6 } -- `TOP`: the rows of cells of what moves

local CELL, WIDTH, POLE, TILT = 16, 112, 55.5, 0.17
local HEIGHT = Lighthouse.HIGH * CELL
local INK, WHITE = Parts.INK, Parts.WHITE
local LIME = { { 255, 255, 255 }, { 247, 247, 255 }, { 231, 231, 247 }, { 206, 214, 239 }, { 173, 181, 222 },
  { 140, 148, 198 }, { 115, 123, 173 } }
local BLUE = { { 165, 214, 255 }, { 115, 173, 247 }, { 82, 140, 222 }, { 57, 107, 189 }, { 49, 82, 156 }, { 41, 66,
  132 } }
local STONE = { { 239, 231, 214 }, { 222, 214, 198 }, { 198, 189, 181 }, { 165, 156, 165 }, { 132, 123, 148 },
  { 107, 99, 132 } }
local LAMP = { { 255, 255, 239 }, { 255, 247, 181 }, { 255, 222, 107 }, { 239, 173, 66 }, { 198, 123, 49 } }
local GLASS = { { 222, 247, 255 }, { 156, 214, 255 }, { 99, 173, 239 }, { 66, 123, 198 } }
local GOLD = { { 255, 239, 148 }, { 247, 206, 74 }, { 189, 132, 49 } }
local DOOR = { { 156, 206, 239 }, { 57, 107, 189 }, { 41, 66, 132 } }

local COURSE, BRICK = 9, 0.62 -- how high a course of stones is, and how long one, as an angle

-- The same tones, each a step darker: where two stones meet.
local function darker(tones, last)
  local dark = {}
  for i = 1, #tones do dark[i] = tones[i + 1] or last end
  return dark
end

local LIME_JOINT, STONE_JOINT = darker(LIME, { 99, 107, 156 }), darker(STONE, { 90, 82, 115 })
local BLUE_JOINT = darker(BLUE, { 33, 49, 107 })

-- Whether two stones meet there; `long` is the length of one.
local function isJoint(turn, line, long)
  if line % COURSE < 1 then return true end
  local row = math.floor(line / COURSE)
  return (turn / long + row % 2 * 0.5) % 1 < 0.05
end

local function between(from, to, share) return from + (to - from) * share end

-- The tower spreads a little towards its foot, which stands on the terrace.
local TOWER = { top = 84, foot = 218, edge = true }
function TOWER.radiusAt(line)
  local down = math.max(0, math.min(1, (line - TOWER.top) / (TOWER.foot - TOWER.top)))
  return between(22, 28, down) + 6 * down ^ 3
end

local BANDS = { { 118, 131 }, { 166, 179 } }

local function bandAt(line)
  for _, band in ipairs(BANDS) do
    if line >= band[1] and line < band[2] then return band end
  end
end

local function towerTone(turn, line, x, y)
  local light, isDark = RoundTower.light(turn), isJoint(turn, line, BRICK)
  if line < TOWER.top + 9 then light = light - 0.3 end -- under the gallery
  local band = bandAt(line)
  if not band then return RoundTower.tone(isDark and LIME_JOINT or LIME, light, x, y) end
  if line < band[1] + 1.2 or line >= band[2] - 1.2 then return RoundTower.tone(LIME, light + 0.2, x, y) end
  return RoundTower.tone(isDark and BLUE_JOINT or BLUE, light, x, y)
end

-- The terrace: its front is where the stairs end.
local BASE = { top = 223, foot = 238, edge = true, radiusAt = function() return 46 end }
local LEDGE = { top = 220, foot = 224, edge = true, radiusAt = function() return 48 end }

local function stoneTone(turn, line, x, y)
  return RoundTower.tone(isJoint(turn, line - BASE.top, 0.36) and STONE_JOINT or STONE, RoundTower.light(turn), x, y)
end

local function shadow(c)
  for y = 214, HEIGHT - 1 do
    for x = 56, WIDTH - 1 do
      local across, down = (x - POLE - 7) / 48, (y - 240) / 11
      if across * across + down * down < 1 then c:dot(Parts.GRAY, x, y) end
    end
  end
end

local function base(c, round)
  shadow(c)
  round:part(BASE, stoneTone)
  round:part(LEDGE, function(turn, _, x, y)
    return RoundTower.tone(STONE, RoundTower.light(turn) + 0.2, x, y)
  end)
  round:disc(LEDGE.top, LEDGE.radiusAt(), function(x, y)
    local across, down = (x - POLE - 22) / 34, (y - LEDGE.top - 4) / 13 -- the tower's shade
    return across * across + down * down < 1 and STONE[4] or STONE[2]
  end)
end

-- A window with a round top, turned as the wall is: x of its middle, y of its
-- top, and half its width.
local function window(c, x, y, half)
  for line = 0, 14 do
    local wide = line == 0 and half - 2 or line == 1 and half - 1 or half
    for column = -wide - 1, wide + 1 do
      local isFrame = math.abs(column) > wide - 1 or line < 1
      local tone = isFrame and (math.abs(column) > wide and LIME[column < 0 and 4 or 1] or INK)
        or GLASS[line < 5 and 4 or line < 9 and 3 or 2]
      if not isFrame and column + line == 6 then tone = GLASS[1] end
      c:dot(tone, x + column, y + line)
    end
  end
  c:box(INK, x - half + 1, y + 7, half * 2 - 1, 1)
  c:box(LIME[1], x - half - 1, y + 15, half * 2 + 3, 1)
  c:box(LIME[6], x - half - 1, y + 16, half * 2 + 3, 1)
  c:light("light", x - half + 1, y + 1, half * 2 - 1, 13)
end

-- Each one's { angle, line }.
local WINDOWS = { { -0.82, 185 }, { 0.82, 185 }, { -0.8, 146 }, { 0, 146 }, { 0.8, 146 }, { -0.45, 101 }, { 0.45,
  101 } }

local function windows(c, round)
  for _, at in ipairs(WINDOWS) do
    local x, y = round:spot(TOWER.radiusAt(at[2]), at[1], at[2] - 6)
    window(c, math.floor(x + 0.5), math.floor(y + 0.5), math.floor(4.4 * math.cos(at[1]) + 0.5))
  end
end

-- The stairs up to the door, between two low walls.
local function steps(c)
  for i = 0, 5 do
    local y, half = 226 + i * 5, 12 + math.floor(i / 2)
    c:box(INK, 56 - half - 1, y, half * 2 + 2, 6)
    c:box(STONE[1], 56 - half, y, half * 2, 2)
    c:box(STONE[3], 56 - half, y + 2, half * 2, 3)
  end
  for _, x in ipairs({ 35, 71 }) do
    c:box(INK, x, 218, 7, 37)
    c:box(STONE[x < 56 and 1 or 3], x + 1, 222, 5, 32)
    c:box(STONE[x < 56 and 3 or 4], x + 5, 222, 1, 32)
    c:box(STONE[1], x + 1, 219, 5, 3)
  end
end

-- The stones around the door, with a line around them that has no gaps.
local function arch(c)
  local above = -3
  for line = 0, 34 do
    local half = line < 10 and math.floor(math.sqrt(100 - (10 - line) ^ 2) + 0.5) or 10
    local stone = math.min(half + 1, above + 2)
    c:box(INK, 56 - half - 2, 192 + line, half * 2 + 4, 1)
    if stone > 0 then c:box(line < 3 and STONE[1] or STONE[2], 56 - stone, 192 + line, stone * 2, 1) end
    if line > 2 then c:box(INK, 56 - half + 2, 192 + line, half * 2 - 4, 1) end
    above = half
  end
end

local function doorway(c)
  arch(c)
  for line = 4, 11 do
    local half = math.floor(math.sqrt(math.max(0, 64 - (12 - line) ^ 2)))
    c:box(GLASS[line < 8 and 3 or 2], 56 - half + 1, 192 + line, half * 2 - 2, 1)
  end
  c:box(INK, 55, 195, 2, 9)
  c:light("light", 50, 196, 12, 8)
  Parts.door(c, DOOR, 48, 204, 23, true)
end

-- Two lanterns beside the door.
local function lanterns(c)
  for _, x in ipairs({ 37, 71 }) do
    c:box(INK, x, 205, 5, 8)
    c:box(LAMP[2], x + 1, 207, 3, 5)
    c:box(WHITE, x + 1, 207, 1, 2)
    c:box(INK, x + 1, 204, 3, 1)
    c:light("small", x + 1, 207, 3, 5)
  end
end

local function same(radius) return function() return radius end end

local DECK = { top = 74, foot = 80, edge = true, radiusAt = same(34) }
local CORBEL = { top = 80, foot = 90 }
function CORBEL.radiusAt(line) return between(31, 22, math.max(0, math.min(1, (line - 80) / 10))) end

local function deck(round)
  round:part(CORBEL, function(turn, line, x, y)
    local isArch = (turn * 4.4) % 1 < 0.45
    return RoundTower.tone(LIME, RoundTower.light(turn) - (isArch and 0.45 or 0.1) - (line - 80) * 0.01, x, y)
  end)
  round:part(DECK, function(turn, line, x, y)
    return RoundTower.tone(line < 76 and LIME or BLUE, RoundTower.light(turn) + (line < 76 and 0.15 or 0), x, y)
  end)
  round:disc(DECK.top, DECK.radiusAt(), function(x) return STONE[x > POLE + 12 and 4 or 2] end)
end

-- The rail of the gallery: `isFront`, the half of it that is before the lamp.
local function rail(c, round, isFront)
  local radius, way = 33, isFront and 1 or -1
  for column = -33, 33 do
    local drop = radius * TILT * math.sqrt(math.max(0, 1 - (column / 33.5) ^ 2)) * way
    local x, y = math.floor(round.pole + column + 0.5), math.floor(DECK.top - 11 + drop + 0.5)
    c:dot(INK, x, y)
    c:dot(isFront and WHITE or LIME[4], x, y + 1)
    c:dot(INK, x, y + 2)
  end
  for i = -7, 7 do
    local x, y = round:spot(radius, i * math.pi / 15, 0)
    local top = DECK.top - 9 + (isFront and y or -y)
    c:box(INK, math.floor(x + 0.5), math.floor(top + 0.5), 1, 9)
  end
end

local ROOM = { top = 62, foot = 74, radiusAt = same(19) }
local PANES = { top = 34, foot = 63, radiusAt = same(16.5) }

-- The lens is in rings, and two of its faces shine more as it turns.
local function lensTone(turn, line, frame, x, y)
  local face = math.cos((turn - frame / Lighthouse.FRAMES * math.pi) * 2)
  local ring = math.abs(line - 48)
  local shine = 0.62 + 0.42 * face - ring * 0.028 - (math.floor(ring) % 4 == 3 and 0.14 or 0)
  return RoundTower.tone(LAMP, shine, x, y)
end

local function paneTone(frame)
  return function(turn, line, x, y)
    local bar = (turn * 2.9 + 0.5) % 1
    if bar < 0.1 or line % 14 < 1 then return INK end
    local across = math.abs(x - POLE)
    if across < 11 and line > 37 and line < 61 then
      return lensTone(math.asin(math.min(1, across / 11)) * (x < POLE and -1 or 1), line, frame, x, y)
    end
    return RoundTower.tone(GLASS, RoundTower.light(turn) * 0.9, x, y)
  end
end

local DOME = { top = 13, foot = 34, edge = true, dome = true }
function DOME.radiusAt(line)
  local down = math.max(0.02, math.min(1, (line - 12) / 22))
  return 20.5 * math.sqrt(1 - (1 - down) ^ 2)
end
local EAVES = { top = 33, foot = 36, edge = true, radiusAt = same(21.5) }

-- The seams of its sheets, that meet at the top.
local function ribs(c, round)
  for i = -2, 2 do
    local angle = i * 0.62 + 0.1
    for line = DOME.top + 1, DOME.foot - 1, 0.5 do
      local x, y = round:spot(DOME.radiusAt(line), angle, line)
      c:dot(BLUE[i < -1 and 3 or i < 1 and 4 or 5], math.floor(x + 0.5), math.floor(y + 0.5))
    end
  end
end

local function dome(c, round)
  round:part(DOME, function(turn, line, x, y)
    local light = RoundTower.light(turn) * 0.85 + 0.16 - (line - DOME.top) * 0.008
    return RoundTower.tone(BLUE, light, x, y)
  end)
  ribs(c, round)
  round:part(EAVES, function(turn, _, x, y) return RoundTower.tone(LIME, RoundTower.light(turn), x, y) end)
end

-- A ball of gold and, over it, a fish that turns with the wind.
local VANE = { "..#######..#", ".#GGggGGG##g#", "#G#GGGGGGGGg#", ".#gGGGGGG##g#", "..#######..#" }
local function vane(c)
  c:box(INK, 55, 4, 2, 9)
  c:stamp(VANE, { ["#"] = INK, G = GOLD[2], g = GOLD[1] }, 49, 0)
  c:box(INK, 52, 9, 8, 6)
  c:box(INK, 53, 8, 6, 8)
  c:box(GOLD[2], 53, 10, 6, 4)
  c:box(GOLD[2], 54, 9, 4, 6)
  c:box(GOLD[1], 54, 10, 2, 2)
  c:box(GOLD[3], 57, 12, 2, 2)
end

local function head(c, round, frame)
  deck(round)
  rail(c, round, false)
  round:part(ROOM, function(turn, line, x, y)
    return RoundTower.tone(LIME, RoundTower.light(turn) - (line < 65 and -0.1 or 0), x, y)
  end)
  round:part(PANES, paneTone(frame))
  c:light("small", 41, 38, 30, 24)
  c:light("lamps", 47, 42, 18, 16)
  rail(c, round, true)
  dome(c, round)
  vane(c)
end

local function draw(frame)
  return Picture.draw(WIDTH, HEIGHT, function(c)
    local round = RoundTower.new(c, POLE, TILT, INK)
    base(c, round)
    round:part(TOWER, towerTone)
    windows(c, round)
    doorway(c)
    lanterns(c)
    steps(c)
    head(c, round, frame)
  end)
end

function Lighthouse.draw() return draw(0) end

-- Its upper rows alone, in one of the pictures of the lamp.
function Lighthouse.top(_, frame)
  return Picture.draw(WIDTH, Lighthouse.TOP * CELL, function(c)
    head(c, RoundTower.new(c, POLE, TILT, INK), frame or 0)
  end)
end

return Lighthouse
