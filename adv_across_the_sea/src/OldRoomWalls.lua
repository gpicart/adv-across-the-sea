-- The walls and the floor of Johto's old houses: plaster between posts of dark
-- wood under a beam, boards that end in a step, and straw mats a little higher.
--
-- A room says `mats = { x, y, width, height }` in cells, and `posts`, the
-- cells whose left side has a post, besides the two at the ends.  What
-- changes from town to town is in STYLES.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")

local OldRoomWalls = {}

local CELL, WALL = 16, 32
local INK, BEAM, BOARD, STRAW = Joinery.INK, Joinery.BEAM, Joinery.BOARD, Joinery.STRAW
local GRAY_BEAM = { { 176, 160, 148 }, { 138, 122, 118 }, { 107, 91, 95 }, { 74, 64, 76 } }
local BLACK_BEAM = { { 136, 120, 124 }, { 99, 84, 95 }, { 74, 60, 74 }, { 52, 43, 57 } }
local RED_BEAM = { { 201, 115, 90 }, { 163, 80, 72 }, { 122, 58, 62 }, { 84, 42, 54 } }
local PALE_BEAM = { { 217, 183, 132 }, { 186, 148, 108 }, { 150, 113, 87 }, { 107, 80, 71 } }

-- `plaster` from the light to the shade, `cloth` the edge of the mats.
local STYLES = {
  old = { beam = BEAM, plaster = { { 252, 246, 229 }, { 234, 222, 199 }, { 207, 190, 167 } },
    cloth = { { 104, 124, 165 }, { 70, 88, 128 } } },
  oldRed = { beam = RED_BEAM, plaster = { { 250, 236, 209 }, { 234, 213, 178 }, { 207, 180, 148 } },
    cloth = { { 186, 105, 98 }, { 138, 66, 76 } } },
  oldClay = { beam = BEAM, plaster = { { 230, 212, 173 }, { 212, 190, 148 }, { 181, 155, 120 } },
    cloth = { { 90, 133, 115 }, { 72, 102, 90 } } },
  oldSea = { beam = GRAY_BEAM, plaster = { { 236, 243, 241 }, { 213, 226, 226 }, { 178, 196, 201 } },
    cloth = { { 98, 146, 165 }, { 66, 104, 132 } } },
  oldFresh = { beam = PALE_BEAM, plaster = { { 243, 248, 228 }, { 220, 231, 204 }, { 184, 202, 176 } },
    cloth = { { 104, 160, 126 }, { 66, 118, 98 } } },
  oldBlossom = { beam = PALE_BEAM, plaster = { { 250, 235, 228 }, { 236, 212, 205 }, { 211, 178, 176 } },
    cloth = { { 204, 140, 153 }, { 160, 92, 116 } } },
  oldCity = { beam = BLACK_BEAM, plaster = { { 248, 234, 186 }, { 234, 214, 157 }, { 204, 178, 127 } },
    cloth = { { 181, 144, 90 }, { 132, 100, 74 } } },
  oldDark = { beam = { { 156, 122, 102 }, { 118, 86, 80 }, { 89, 63, 69 }, { 66, 46, 57 } },
    plaster = { { 228, 226, 206 }, { 206, 203, 183 }, { 171, 168, 152 } },
    cloth = { { 146, 121, 102 }, { 99, 79, 77 } } },
  oldBlack = { beam = BLACK_BEAM, plaster = { { 248, 248, 242 }, { 228, 228, 228 }, { 197, 197, 209 } },
    cloth = { { 136, 113, 155 }, { 96, 76, 123 } } },
}

local function plaster(c, tones, wide)
  c:box(tones[1], 0, 9, wide, 13)
  c:box(tones[3], 0, 9, wide, 2)
  c:box(tones[2], 0, 11, wide, 1)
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

local SEAMS = { 41, 97, 13, 71 }
local function board(x, y)
  local row = math.floor(y / 8)
  local at = x + SEAMS[row % 4 + 1]
  if y % 8 == 7 or at % 112 == 0 then return BOARD[4] end
  return (row + math.floor(at / 112)) % 3 == 0 and BOARD[1] or BOARD[2]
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
  return across % 4 == 2 and STRAW[2] or STRAW[1]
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
