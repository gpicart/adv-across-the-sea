-- The porch of the hall of the sages in Ecruteak City: a gable of tiles with
-- gold at its point, on a beam and two red posts, and behind them a door of
-- two leaves between screens of paper, up a step of stone.  It is the same on
-- both sides of its middle.
local folder = (...):gsub("[^.]+$", "")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")

local SagesPorch = {}

local INK, WHITE = Parts.INK, Parts.WHITE
local GOLD, RED, STONE, TIMBER = OldParts.GOLD, OldParts.RED, OldParts.STONE, OldParts.TIMBER
local PLASTER, SHADED, DIM = { 214, 231, 198 }, { 181, 206, 173 }, { 140, 165, 156 }
local PAPER = { { 255, 247, 222 }, { 239, 222, 181 } }

local GABLE = { half = 31, h = 28 }
local POSTS, POST = { -22, 16 }, 6 -- columns from the middle, and how wide one is
local DOOR = { w = 22, h = 22 }

-- How far a pixel of the gable is from its outer edge, which bends outwards
-- at its foot; less than 0 outside.
local function depth(away, line)
  local down = line / (GABLE.h - 1)
  return (0.8 * down + 0.2 * down ^ 4) * (GABLE.half - 2) + 2 - away
end

local function gableTone(tones, away, line)
  local inside = depth(away, line)
  if inside < 0 then return nil end
  if inside < 1 then return INK elseif inside < 2 then return tones[1] end
  if inside < 6 then return tones[line % 4 == 3 and 4 or 2] end
  if inside < 7 then return tones[4] elseif inside < 8 then return INK end
  return inside < 10 and DIM or inside < 12 and SHADED or PLASTER
end

local function gable(c, tones, middle, y)
  for line = 0, GABLE.h - 1 do
    for column = -GABLE.half, GABLE.half - 1 do
      c:dot(gableTone(tones, math.abs(column + 0.5), line), middle + column, y + line)
    end
  end
  for side = -1, 1, 2 do -- the round tile each slope ends in
    local x = side < 0 and middle - GABLE.half or middle + GABLE.half - 5
    c:box(INK, x, y + GABLE.h - 3, 5, 5)
    c:box(tones[1], x + 1, y + GABLE.h - 2, 3, 3)
    c:box(tones[3], x + 2, y + GABLE.h - 1, 2, 2)
  end
end

local POINT = { "...####...", "..#GGg#...", ".#GGggg#..", "#GGgddgg#.", "#Gg#..#gd#", ".##....##." }
-- The gold at its point, and the flower under it.
local function crest(c, middle, y)
  c:stamp(POINT, { ["#"] = INK, G = GOLD[1], g = GOLD[2], d = OldParts.OAK[3] }, middle - 5, y - 5)
  c:box(TIMBER[2], middle - 1, y + 21, 2, 6)
  c:box(INK, middle - 3, y + 14, 6, 8)
  c:box(INK, middle - 4, y + 15, 8, 6)
  c:box(GOLD[2], middle - 3, y + 15, 6, 6)
  c:box(GOLD[1], middle - 2, y + 15, 3, 3)
  c:box(RED[3], middle - 1, y + 17, 2, 2)
end

local function post(c, x, y, foot)
  c:box(INK, x, y, POST, foot - y)
  c:box(RED[2], x + 1, y, POST - 2, foot - y)
  c:box(RED[1], x + 1, y, 1, foot - y)
  c:box(RED[3], x + POST - 2, y, 1, foot - y)
  c:box(INK, x - 1, foot - 4, POST + 2, 5)
  c:box(STONE[1], x, foot - 3, POST, 3)
  c:box(STONE[2], x + POST - 2, foot - 3, 2, 3)
end

local function beam(c, middle, y)
  local half = -POSTS[1] + 3
  c:box(INK, middle - half, y, half * 2, 6)
  c:box(RED[1], middle - half + 1, y + 1, half * 2 - 2, 1)
  c:box(RED[2], middle - half + 1, y + 2, half * 2 - 2, 2)
  c:box(RED[3], middle - half + 1, y + 4, half * 2 - 2, 1)
  for _, x in ipairs({ -half, half - 3 }) do c:box(GOLD[2], middle + x + (x < 0 and 1 or 0), y + 1, 2, 4) end
end

-- Paper on a frame of wood, lit from inside at night.
local function screen(c, x, y, h)
  c:box(TIMBER[3], x, y, 5, h)
  c:box(PAPER[1], x + 1, y + 1, 3, h - 7)
  c:box(PAPER[2], x + 1, y + 1, 3, 2)
  for line = y + 5, y + h - 8, 5 do c:box(TIMBER[2], x + 1, line, 3, 1) end
  c:box(TIMBER[2], x + 1, y + h - 5, 3, 4)
  c:light("small", x + 1, y + 1, 3, h - 7)
end

local function way(c, middle, y, foot)
  local left, right = middle + POSTS[1] + POST, middle + POSTS[2]
  c:box(INK, left, y, right - left, foot - y)
  c:box(TIMBER[2], left, y + 3, right - left, 2)
  c:box(TIMBER[1], left, y + 3, right - left, 1)
  screen(c, left, foot - DOOR.h - 1, DOOR.h)
  screen(c, right - 5, foot - DOOR.h - 1, DOOR.h)
  OldParts.doubleDoor(c, OldParts.OAK, middle - DOOR.w / 2, foot - DOOR.h - 1, DOOR.h, DOOR.w)
  c:box(INK, left, foot - 1, right - left, 3)
  c:box(WHITE, left + 1, foot, right - left - 2, 1)
  c:box(STONE[2], left + 1, foot + 1, right - left - 2, 1)
end

-- `tones`: of its tiles; `y` is the point of the gable and `foot` the ground.
function SagesPorch.draw(c, tones, middle, y, foot)
  local under = y + GABLE.h
  way(c, middle, under + 6, foot)
  for _, x in ipairs(POSTS) do post(c, middle + x, under + 6, foot) end
  gable(c, tones, middle, y)
  beam(c, middle, under)
  crest(c, middle, y)
end

return SagesPorch
