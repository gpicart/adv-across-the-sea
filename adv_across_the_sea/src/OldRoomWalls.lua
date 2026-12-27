-- The walls and the floor of Johto's old houses: plaster between posts of dark
-- wood under a beam, boards that end in a step, and straw mats a little higher.
--
-- A room says `mats = { x, y, width, height }` in cells, and `posts`, the
-- cells whose left side has a post, besides the two at the ends.  What
-- changes from town to town is in STYLES.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local OldRoomWalls = {}

local CELL, WALL = 16, 32
local INK, BEAM, BOARD, STRAW = Joinery.INK, Joinery.BEAM, Joinery.BOARD, Joinery.STRAW
local GRAY_BEAM = { { 181, 165, 156 }, { 140, 123, 123 }, { 107, 90, 99 }, { 74, 66, 82 } }
local BLACK_BEAM = { { 140, 123, 132 }, { 99, 82, 99 }, { 74, 57, 74 }, { 49, 41, 57 } }
local RED_BEAM = { { 222, 115, 82 }, { 181, 74, 66 }, { 132, 49, 57 }, { 90, 33, 49 } }

-- `plaster` from the light to the shade, `cloth` the edge of the mats.
local STYLES = {
  old = { beam = BEAM, plaster = { { 255, 247, 222 }, { 239, 222, 189 }, { 214, 189, 156 } },
    cloth = { { 107, 132, 189 }, { 66, 90, 140 } } },
  oldRed = { beam = RED_BEAM, plaster = { { 255, 239, 206 }, { 247, 214, 165 }, { 214, 173, 132 } },
    cloth = { { 214, 107, 99 }, { 156, 57, 74 } } },
  oldClay = { beam = BEAM, plaster = { { 239, 214, 165 }, { 222, 189, 132 }, { 189, 148, 99 } },
    cloth = { { 115, 165, 99 }, { 74, 115, 82 } } },
  oldSea = { beam = GRAY_BEAM, plaster = { { 239, 247, 247 }, { 214, 231, 231 }, { 173, 198, 206 } },
    cloth = { { 99, 165, 189 }, { 57, 107, 148 } } },
  oldBlack = { beam = BLACK_BEAM, plaster = { { 255, 255, 247 }, { 231, 231, 231 }, { 198, 198, 214 } },
    cloth = { { 148, 115, 173 }, { 99, 74, 132 } } },
}

local function plaster(c, tones, wide)
  for y = 9, 22 do
    for x = 0, wide - 1 do
      local spot = Pixels.chance(math.floor(x / 3), y, 81)
      local tone = y < 12 and 3 or spot < 0.07 and 2 or 1
      c:dot(tones[tone], x, y)
    end
  end
  for x = 0, wide - 1, 1 do if x % 2 == 0 then c:dot(tones[2], x, 12) end end
end

-- The beam under the ceiling, whose top is seen, and what is nailed below:
-- a rail and upright boards down to the floor.
local function timber(c, beam, wide)
  c:box(INK, 0, 0, wide, 9)
  c:box(beam[1], 0, 1, wide, 3)
  c:box(beam[2], 0, 4, wide, 1)
  c:box(beam[3], 0, 5, wide, 3)
  for x = 7, wide, 37 do c:box(beam[2], x, 2, 14, 1) end
  c:box(INK, 0, 22, wide, 10)
  c:box(beam[1], 0, 23, wide, 1)
  c:box(beam[2], 0, 24, wide, 1)
  for x = 0, wide - 1 do
    local at = x % 8
    c:box(at == 7 and beam[4] or at == 0 and beam[2] or beam[3], x, 26, 1, 5)
  end
end

local function post(c, style, x)
  local beam = style.beam
  c:box(style.plaster[3], x + 7, 9, 2, 13)
  c:box(INK, x, 5, 7, 29)
  c:box(beam[1], x + 1, 5, 1, 27)
  c:box(beam[2], x + 2, 5, 2, 27)
  c:box(beam[3], x + 4, 5, 2, 27)
  c:box(beam[4], x + 1, 9, 5, 1)
  c:box(Joinery.STONE[2], x + 1, 32, 5, 1)
end

local PALE, WORN = { 239, 206, 140 }, { 222, 173, 115 }
local SEAMS = { 41, 97, 13, 71 }
local function board(x, y)
  local row = math.floor(y / 8)
  local line, joint = y % 8, (x + SEAMS[row % 4 + 1]) % 112
  if line == 7 then return BOARD[4] end
  if joint == 0 then return BOARD[3] end
  local isPale = (row + math.floor((x + SEAMS[row % 4 + 1]) / 112)) % 3 == 0
  if line == 0 then return isPale and BOARD[1] or PALE end
  local grain = Pixels.chance(math.floor((x + row * 29) / 13), line, 82 + row % 5)
  if isPale then return grain < 0.12 and BOARD[2] or PALE end
  return grain < 0.12 and WORN or BOARD[2]
end

local function floor(c, wide, high)
  for y = WALL, high - 1 do
    for x = 0, wide - 1 do
      local tone = board(x, y)
      local isDark = y < WALL + 4 or x < 6 and y < high
      c:dot(isDark and Joinery.shade(tone, 0.84) or tone, x, y)
    end
  end
end

-- The house stands higher than the ground: the end of the floor is seen.
local function step(c, beam, wide, high)
  c:box(BOARD[1], 0, high - 1, wide, 1)
  c:box(INK, 0, high, wide, 8)
  c:box(beam[2], 0, high + 1, wide, 1)
  c:box(beam[3], 0, high + 2, wide, 3)
  for x = 0, wide - 1, 32 do c:box(INK, x, high + 1, 1, 4) end
end

local function straw(style, along, across)
  if across == 0 or across == 15 then
    return style.cloth[(across == 15) == (along % 4 < 2) and 2 or 1]
  end
  if along == 0 then return STRAW[3] end
  local thread = Pixels.chance(math.floor(along / 3), across, 83)
  return thread < 0.1 and STRAW[2] or across % 4 == 2 and STRAW[2] or STRAW[1]
end

-- Mats two cells long, two by two, that go one way and the other by turns.
local function mats(c, style, area)
  local left, top, wide, high = area[1] * CELL, area[2] * CELL, area[3] * CELL, area[4] * CELL
  for y = 0, high - 1 do
    for x = 0, wide - 1 do
      local isAcross = (math.floor(x / 32) + math.floor(y / 32)) % 2 == 0
      c:dot(isAcross and straw(style, x % 32, y % CELL) or straw(style, y % 32, x % CELL), left + x, top + y)
    end
  end
  c:box(INK, left - 1, top - 1, wide + 2, 1)
  c:box(INK, left - 1, top, 1, high + 2)
  c:box(INK, left + wide, top, 1, high + 2)
  c:box(BOARD[1], left, top + high - 2, wide, 1)
  c:box(BOARD[4], left, top + high - 1, wide, 2)
  c:box(INK, left - 1, top + high + 1, wide + 2, 1)
  c:box(BOARD[4], left + 1, top + high + 2, wide + 1, 2)
  c:box(BOARD[4], left + wide + 1, top + 3, 2, high + 1)
end

local function draw(style, room)
  local wide, high = room.width * CELL, room.height * CELL
  return Picture.draw(wide, high + CELL, function(c)
    plaster(c, style.plaster, wide)
    timber(c, style.beam, wide)
    floor(c, wide, high)
    step(c, style.beam, wide, high)
    if room.mats then mats(c, style, room.mats) end
    post(c, style, 0)
    post(c, style, wide - 7)
    for _, x in ipairs(room.posts or {}) do post(c, style, x * CELL - 3) end
  end)
end

-- `walls`: those of src/Furniture.lua.
function OldRoomWalls.add(walls)
  for name, style in pairs(STYLES) do
    walls[name] = { draw = function(room) return draw(style, room) end }
  end
  return walls
end

return OldRoomWalls
