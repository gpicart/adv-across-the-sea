-- What stands between Ecruteak City and the sea, as src/MapThings.lua has it:
-- the barn of the MOOMOO FARM and the hall of Olivine City's port.  Drawn here, in
-- the colours of the towns (src/HouseParts.lua).
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local RoofSkins = require(folder .. "RoofSkins")

local SeaThings = {}

local INK, GRAY, DUSK, WHITE = Parts.INK, Parts.GRAY, Parts.DUSK, Parts.WHITE
local BOARDS = { { 239, 123, 99 }, { 206, 82, 74 }, { 173, 57, 66 }, { 123, 41, 57 } }
local SLATE = { { 198, 206, 222 }, { 156, 165, 189 }, { 115, 123, 156 }, { 82, 90, 123 } }
local TOWER = { { 255, 255, 255 }, { 239, 239, 247 }, { 214, 214, 231 }, { 173, 173, 206 }, { 132, 132, 173 } }
local BLUE = { { 173, 214, 255 }, { 115, 173, 239 }, { 82, 132, 214 }, { 57, 99, 173 }, { 41, 66, 132 } }
local STONE = { { 222, 214, 206 }, { 189, 181, 181 }, { 148, 140, 156 }, { 123, 115, 140 }, { 99, 90, 123 } }
local STRAW = { { 255, 231, 132 }, { 222, 181, 82 } }

-- How far down a barn's roof is, from its ridge: gentle, and then steep.
local function gambrel(away)
  return math.floor(away < 22 and away * 0.45 or 10 + (away - 22) * 1.35 + 0.5)
end

local BARN = { w = 96, middle = 47.5, deep = 32, wall = 30, foot = 92 }

-- It is as deep as the barn is long, with a white board along its front edge.
local function barnRoofTone(left, line, away)
  local up = BARN.deep - 1 - line
  if line == 0 or up == 0 then return INK end
  if up < 4 then return left and WHITE or SLATE[1] elseif up == 4 then return SLATE[4] end
  local steep = away >= 22 and 1 or 0
  if math.floor(away) == 22 then return SLATE[left and 1 or 2] end
  local tone = (left and 1 or 2) + steep
  return SLATE[(math.floor(away) % 6 == 5 or line % 12 == 11) and tone + 1 or tone]
end

local function barnRoof(c)
  for column = 0, BARN.w - 1 do
    local away = math.abs(column - BARN.middle)
    local top, border = gambrel(away), column == 0 or column == BARN.w - 1
    for line = 0, BARN.deep - 1 do
      c:dot(border and INK or barnRoofTone(column < BARN.middle, line, away), column, top + line)
    end
  end
end

local function barnWall(c)
  for column = 5, BARN.w - 6 do
    local top = gambrel(math.abs(column - BARN.middle)) + BARN.wall
    for line = top, BARN.foot do
      local tone = column % 6 == 4 and BOARDS[3] or column < 60 and BOARDS[2] or BOARDS[3]
      if column % 6 == 5 and column < 60 then tone = BOARDS[1] end
      if line < top + 5 then tone = BOARDS[4] end
      if column == 5 or column == BARN.w - 6 or line == BARN.foot then tone = INK end
      c:dot(tone, column, line)
    end
  end
  c:box(GRAY, 6, BARN.foot + 1, BARN.w - 12, 1)
end

-- Boards with two more across them, edged in white.
local function crossed(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(WHITE, x + 1, y + 1, w - 2, h - 2)
  c:box(BOARDS[2], x + 3, y + 3, w - 6, h - 5)
  for line = 0, h - 6 do
    local across = math.floor(line * (w - 8) / (h - 6) + 0.5)
    c:box(WHITE, x + 3 + across, y + 3 + line, 2, 1)
    c:box(WHITE, x + w - 5 - across, y + 3 + line, 2, 1)
  end
end

local function loft(c, x, y)
  c:box(WHITE, x, y, 20, 14)
  c:box(INK, x + 1, y + 1, 18, 12)
  for column = 2, 17 do
    local pile = 4 + math.floor(3 * math.sin(column / 3.2))
    c:box(STRAW[2], x + column, y + 13 - pile, 1, pile)
    c:box(STRAW[1], x + column, y + 13 - pile, 1, math.max(1, pile - 2 - column % 2))
  end
end

-- The barn, its door on the third cell.
function SeaThings.barn()
  return Picture.draw(96, 94, function(c)
    barnWall(c)
    loft(c, 38, 40)
    crossed(c, 10, 68, 18, 24)
    crossed(c, 68, 68, 18, 24)
    c:box(WHITE, 29, 61, 38, 2)
    c:box(WHITE, 29, 63, 3, 29)
    c:box(WHITE, 49, 63, 3, 29)
    c:box(INK, 32, 63, 17, 29)
    c:box(DUSK, 34, 65, 13, 27)
    crossed(c, 52, 65, 14, 27)
    barnRoof(c)
  end)
end

local HALL = { x = 0, y = 0, w = 96, flat = 56, high = 9, deep = 36, thick = 5, base = 3, skin = RoofSkins.boards }

local function anchor(c, x, y)
  c:box(INK, x - 1, y - 1, 21, 17)
  c:box(WHITE, x, y, 19, 15)
  c:box(BLUE[4], x + 8, y + 2, 3, 10)
  c:box(BLUE[4], x + 6, y + 4, 7, 2)
  c:box(BLUE[4], x + 4, y + 11, 11, 2)
  c:box(BLUE[4], x + 3, y + 9, 2, 3)
  c:box(BLUE[4], x + 14, y + 9, 2, 3)
end

-- The hall of the port.  Its door is behind, where the pier begins.
function SeaThings.portHall()
  return Picture.draw(96, 74, function(c)
    c:box(INK, 4, 26, 88, 46)
    for column = 5, 90 do
      c:box(TOWER[column < 9 and 1 or column < 78 and 2 or 3], column, 26, 1, 45)
    end
    c:box(STONE[2], 5, 65, 86, 6)
    c:box(STONE[1], 5, 65, 86, 1)
    Parts.window(c, 12, 48, 3, 8, 11)
    Parts.window(c, 55, 48, 3, 8, 11)
    DeepRoof.shade(c, { STONE[2], GRAY }, HALL, 5, 90, 4)
    DeepRoof.draw(c, DeepRoof.tones(BLUE), HALL)
    c:box(BLUE[4], 40, 9, 20, 16)
    anchor(c, 38, 7)
    c:box(GRAY, 5, 72, 86, 1)
  end)
end

local THINGS = {
  barn = { cells = { 6, 3 }, high = 6, draw = SeaThings.barn },
  portHall = { cells = { 6, 3 }, high = 5, draw = SeaThings.portHall },
}

-- `all`: the things of the towns.
function SeaThings.add(all)
  for name, thing in pairs(THINGS) do all[name] = thing end
  return all
end

return SeaThings
