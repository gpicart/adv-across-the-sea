-- The walls and the floors inside of Olivine City's lighthouse, for
-- src/PlanPicture.lua: white stone over a dado of the sea's blue, with a line
-- of brass between them, and what one treads:
--
--   hall      where one comes in: pale tiles, one in two bluish
--   deck      the floors above: boards, as on a ship
--   lantern   the top: small tiles, warm where the great lamp shines
--   dark      the same while it does not
--
-- The tower is round, so its corners are outside and dark.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")
local PlanPicture = require(folder .. "PlanPicture")
local PlanWalls = require(folder .. "PlanWalls")
local T = require(folder .. "StudioTones")

local LighthouseWalls = {}

local CELL = 16
local INK, GOLD = T.INK, T.GOLD
local LIME = { { 255, 255, 255 }, { 240, 241, 249 }, { 216, 220, 237 }, { 184, 191, 219 } }
local BLUE = { { 128, 180, 238 }, { 88, 143, 218 }, { 62, 108, 184 }, { 46, 78, 146 } }
local TILE = { { 243, 238, 226 }, { 233, 227, 216 }, { 208, 202, 200 } }
local COOL = { { 217, 229, 242 }, { 203, 218, 236 } }
local BOARD = { { 226, 194, 150 }, { 217, 183, 139 }, { 209, 174, 131 }, { 176, 139, 111 }, { 236, 207, 166 } }
local GLOW = { { 255, 250, 214 }, { 255, 240, 186 }, { 249, 230, 184 } }
local LAMP = { x = 72, y = 168, half = 78 } -- where it stands

local FLOORS, WALLS = {}, {}

function FLOORS.hall(x, y, far)
  if far == 4 or far == 5 then return BLUE[far == 4 and 1 or 2] end
  local dx, dy = x % CELL, y % CELL
  local isCool = (math.floor(x / CELL) + math.floor(y / CELL)) % 2 == 0
  if dx == 15 or dy == 15 then return TILE[3] end
  if dx == 0 or dy == 0 then return isCool and COOL[1] or TILE[1] end
  return isCool and COOL[2] or TILE[2]
end

-- Long boards, no two of which end at the same place, and their nails.
function FLOORS.deck(x, y)
  local row, line = math.floor(y / 8), y % 8
  if line == 7 then return BOARD[4] end
  local along = (x + row * 37) % 80
  if along == 0 then return BOARD[4] end
  if (along == 2 or along == 78) and (line == 2 or line == 5) then return BOARD[4] end
  if line == 0 then return BOARD[5] end
  local tone = 1 + math.floor(Pixels.chance(math.floor((x + row * 37) / 80), row, 6) * 3)
  local isGrain = (line == 3 or line == 5) and Pixels.chance(math.floor(x / 7), y, 9) > 0.8
  return BOARD[isGrain and math.min(3, tone + 1) or tone]
end

-- How much of the lamp's light a pixel gets, in uneven steps.
local function lightAt(x, y)
  local across, down = (x - LAMP.x) / LAMP.half, (y - LAMP.y) / LAMP.half * 1.3
  return 1 - math.sqrt(across * across + down * down) + ((x + y) % 2 * 2 + y % 2 - 1.5) * 0.035
end

local function tiles(light)
  return function(x, y)
    local isBlue = (math.floor(x / 8) + math.floor(y / 8)) % 2 == 0
    local shine = light(x, y)
    if x % 8 == 7 or y % 8 == 7 then return shine > 0.25 and GLOW[3] or TILE[3] end
    if shine > 0.5 then return GLOW[isBlue and 2 or 1] end
    if shine > 0.25 then return isBlue and TILE[1] or GLOW[1] end
    if shine > 0.08 and isBlue then return COOL[1] end
    return isBlue and COOL[2] or TILE[1]
  end
end
FLOORS.lantern, FLOORS.dark = tiles(lightAt), tiles(function() return 0 end)

-- Stones of the wall, each row half of one from the next.
local function stones(x, y)
  local dx, dy = (x + math.floor(y / 6) % 2 * 8) % 16, y % 6
  if dy == 5 or dx == 15 then return LIME[3] end
  return (dy == 0 or dx == 0) and LIME[1] or LIME[2]
end

-- The dado: panels eight wide.
local function panels(x, y)
  local dx = x % CELL
  if y == 21 then return BLUE[4] end
  if dx == 0 then return BLUE[4] elseif dx == 1 then return BLUE[1] end
  if y == 27 then return BLUE[3] end
  if (dx == 4 or dx == 12) and y > 22 and y < 26 then return dx == 4 and BLUE[3] or BLUE[1] end
  if (y == 23 or y == 25) and dx > 4 and dx < 12 then return y == 23 and BLUE[3] or BLUE[1] end
  return BLUE[2]
end

local FOOT = { [28] = LIME[1], [29] = LIME[3], [30] = LIME[4], [31] = INK }

local function paintWall(x, y)
  if FOOT[y] then return FOOT[y] end
  if y <= 6 then return LIME[4] elseif y <= 7 then return LIME[3] end
  if y == 19 then return GOLD[1] elseif y == 20 then return GOLD[2] end
  return y < 19 and stones(x, y) or panels(x, y)
end
WALLS.hall, WALLS.deck, WALLS.lantern, WALLS.dark = paintWall, paintWall, paintWall, paintWall

local RIM = { INK, LIME[1], LIME[1], LIME[2], LIME[4], INK }
local function top(y) return RIM[y + 1] end

local FINISHES = { floors = FLOORS, walls = WALLS, top = top, rim = RIM }
local SIDE = { INK, LIME[1], LIME[3], INK } -- from outside

-- The floors reach the sides of the map: there the wall is drawn on them.
local function sides(picture, plan)
  local wide = #plan[1]
  local function line(x, y, step)
    for i, tone in ipairs(SIDE) do
      for row = 0, CELL - 1 do
        picture.pixels[(y * CELL + row) * wide * CELL + x + (i - 1) * step] = Picture.color(tone)
      end
    end
  end
  for y = 0, #plan - 1 do
    if PlanWalls.isInside(plan, 0, y) then line(0, y, 1) end
    if PlanWalls.isInside(plan, wide - 1, y) then line(wide * CELL - 1, y, -1) end
  end
end

-- A picture of the whole floor.
function LighthouseWalls.draw(room)
  local picture = PlanPicture.draw(room, FINISHES)
  sides(picture, room.plan)
  return picture
end

-- What changes on the floor of a plan while the lamp is out, from cell (0, y)
-- and `wide` by `high` cells: only the pixels that are not the same.
function LighthouseWalls.unlit(plan, y, wide, high)
  local lit = LighthouseWalls.draw({ plan = plan, floor = "lantern" })
  local dark = LighthouseWalls.draw({ plan = plan, floor = "dark" })
  local out = { width = wide * CELL, height = high * CELL, pixels = {} }
  for line = 0, out.height - 1 do
    for column = 0, out.width - 1 do
      local at = (y * CELL + line) * lit.width + column
      if lit.pixels[at] ~= dark.pixels[at] then out.pixels[line * out.width + column] = dark.pixels[at] end
    end
  end
  return out
end

return LighthouseWalls
