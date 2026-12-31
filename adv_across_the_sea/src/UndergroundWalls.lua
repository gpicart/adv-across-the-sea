-- The walls and the floors under Goldenrod City, for src/PlanPicture.lua:
--
--   arcade   the way under the street: glazed tiles with a band of teal, and
--            terrazzo with a line that goes along the walls
--   salon, boards, straw   the floor of each stall
--   works    where the switches are: bare concrete, and pipes on the wall
--   store    the WAREHOUSE: sheets of steel, and a floor with yellow lines
--   cellar   below the DEPT. STORE: white bricks, green up to the waist
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local PlanPicture = require(folder .. "PlanPicture")
local T = require(folder .. "StudioTones")

local UndergroundWalls = {}

local INK, STEEL, TEAL, GOLD, MAPLE = T.INK, T.STEEL, T.TEAL, T.GOLD, T.MAPLE
local STONE = { { 231, 226, 219 }, { 222, 216, 211 }, { 196, 190, 193 }, { 243, 239, 233 } }
local CHIPS = { { 214, 176, 166 }, { 172, 187, 206 }, { 190, 184, 180 } }
local TILE = { { 250, 247, 238 }, { 239, 234, 223 }, { 212, 206, 201 } }
local SLATE = { { 128, 137, 160 }, { 95, 103, 130 }, { 74, 80, 108 } }
local CONCRETE = { { 165, 172, 188 }, { 154, 161, 179 }, { 128, 135, 157 }, { 178, 184, 198 } }
local PANEL = { { 200, 206, 217 }, { 186, 193, 207 }, { 158, 166, 186 } }
local RUST = { { 236, 162, 122 }, { 206, 114, 88 }, { 150, 74, 74 } }
local DUST = { { 210, 202, 194 }, { 200, 192, 186 }, { 176, 168, 168 }, { 220, 212, 204 } }
local MARKS = { { 232, 206, 142 }, { 214, 182, 118 } }
local LINE = { { 170, 208, 202 }, { 146, 190, 186 } }
local SHEET = { { 214, 222, 232 }, { 188, 198, 214 }, { 156, 167, 190 } }
local BRICK = { { 244, 243, 236 }, { 230, 230, 224 }, { 201, 204, 204 } }
local SAGE = { { 172, 208, 184 }, { 146, 188, 167 }, { 110, 153, 142 } }
local STRAW = { { 214, 210, 158 }, { 202, 197, 144 }, { 172, 164, 116 } }
local ROSY = { { 247, 236, 236 }, { 232, 190, 200 }, { 212, 164, 180 } }

local FLOORS, WALLS = {}, {}

function FLOORS.arcade(x, y, far)
  if far == 2 or far == 3 then return LINE[far - 1] end
  local dx, dy = x % 32, y % 32
  if dx == 0 or dy == 0 then return STONE[3] end
  if dx == 1 or dy == 1 then return STONE[4] end
  local chip = Pixels.chance(x, y, 11)
  if chip > 0.965 then return CHIPS[1 + math.floor((chip - 0.965) / 0.0117) % 3] end
  return (math.floor(x / 32) + math.floor(y / 32)) % 2 == 0 and STONE[1] or STONE[2]
end

function FLOORS.salon(x, y)
  return (math.floor(x / 8) + math.floor(y / 8)) % 2 == 0 and ROSY[1] or (x % 8 == 7 or y % 8 == 7) and ROSY[3]
    or ROSY[2]
end

function FLOORS.boards(x, y)
  if x % 8 == 7 then return MAPLE[3] end
  return (y + math.floor(x / 8) * 13) % 40 == 0 and MAPLE[3] or MAPLE[1 + math.floor(x / 8) % 2]
end

function FLOORS.straw(x, y)
  if x % 16 == 0 then return STRAW[3] end
  return y % 2 == 0 and STRAW[1] or STRAW[2]
end

-- Slabs of concrete, worn, with what is left of a line along the walls.
local function slabs(tones, line, seed)
  return function(x, y, far)
    local dx, dy = x % 32, y % 32
    if line and (far == 5 or far == 6) and Pixels.chance(math.floor(x / 2), math.floor(y / 2), seed) > 0.2 then
      return line[far - 4]
    end
    if dx == 0 or dy == 0 then return tones[3] end
    if dx == 1 or dy == 1 then return tones[4] end
    if (dx == 4 or dx == 28) and (dy == 4 or dy == 28) then return tones[3] end
    local spot = Pixels.chance(math.floor(x / 3), math.floor(y / 2), seed)
    return spot > 0.93 and tones[2] or spot < 0.012 and tones[3] or tones[1]
  end
end

FLOORS.works = slabs(CONCRETE, nil, 5)
FLOORS.store = slabs(DUST, MARKS, 8)

function FLOORS.cellar(x, y)
  if x % 8 == 0 or y % 8 == 0 then return DUST[3] end
  if x % 8 == 1 and y % 8 == 1 then return BRICK[1] end
  return Pixels.chance(math.floor(x / 8), math.floor(y / 8), 3) > 0.8 and DUST[2] or DUST[4]
end

local function foot(y)
  return ({ [27] = SLATE[1], [28] = SLATE[2], [29] = SLATE[2], [30] = SLATE[3], [31] = INK })[y]
end

-- A tile of a wall `wide` by `high`, each row half of one to a side.
local function bond(tones, x, y, wide, high)
  local dx, dy = (x + math.floor(y / high) % 2 * wide / 2) % wide, y % high
  if dx == wide - 1 or dy == high - 1 then return tones[3] end
  return (dx == 0 or dy == 0) and tones[1] or tones[2]
end

function WALLS.arcade(x, y)
  if y <= 7 then return TILE[3] end
  if y >= 14 and y <= 19 then
    if y == 14 or y == 19 then return GOLD[2] end
    return (x + y) % 8 == 0 and TEAL[1] or y == 15 and TEAL[1] or TEAL[2]
  end
  return foot(y) or bond(TILE, x, y, 12, 6)
end
WALLS.salon, WALLS.boards, WALLS.straw = WALLS.arcade, WALLS.arcade, WALLS.arcade

-- A pipe along the wall, with its joints: `top` is its first line.
local function pipe(tones, x, y, top, high)
  local isJoint = x % 48 >= 20 and x % 48 < 24
  local first, last = isJoint and top - 1 or top, isJoint and top + high or top + high - 1
  if y < first or y > last then return nil end
  if isJoint and (x % 48 == 20 or x % 48 == 23) then return tones[3] end
  return y == last and tones[3] or y <= first + 1 and tones[1] or tones[2]
end

function WALLS.works(x, y)
  local tone = foot(y) or pipe(RUST, x, y, 9, 4) or pipe(STEEL, x + 17, y, 15, 3)
  if tone then return tone end
  if y == 13 or y == 18 or y <= 6 then return PANEL[3] end
  local at = x % 32
  if at == 0 then return PANEL[3] elseif at == 1 then return PANEL[1] end
  if (at == 5 or at == 27) and y == 24 then return PANEL[3] end
  return y >= 25 and PANEL[3] or PANEL[2]
end

function WALLS.store(x, y)
  if y <= 6 then return SHEET[3] end
  local tone = foot(y)
  if tone then return tone end
  if y == 22 or y == 26 then return GOLD[3] elseif y > 22 then return (x + y) % 10 < 5 and GOLD[2] or T.NIGHT[1] end
  return ({ [0] = SHEET[3], SHEET[1], SHEET[2], SHEET[2] })[x % 4]
end

function WALLS.cellar(x, y)
  if y <= 6 then return BRICK[3] end
  if y == 17 then return SAGE[3] end
  return foot(y) or bond(y < 17 and BRICK or SAGE, x, y, 10, 5)
end

local function top(y) return ({ [0] = INK, STEEL[1], STEEL[1], STEEL[2], STEEL[3], INK })[y] end

local RIM = { INK, STEEL[1], STEEL[1], STEEL[2], STEEL[3], INK }
local FINISHES = { floors = FLOORS, walls = WALLS, top = top, rim = RIM, edge = STEEL[1] }

-- A picture of the whole room.
function UndergroundWalls.draw(room) return PlanPicture.draw(room, FINISHES) end

function UndergroundWalls.over(room) return PlanPicture.over(room, FINISHES) end

return UndergroundWalls
