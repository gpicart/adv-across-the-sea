-- The ground of Olivine City's harbour, over that of its letters
-- (src/PlaceOlivine.lua): streets of pale stone with a wave of darker ones in
-- the wide one, as in the old ports, a rose of the winds where they meet, and
-- a wall of stone where the town ends in the sea.  It lies on the ground
-- (`flat` in src/MapThings.lua) and changes nothing of what a cell does.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local PlaceOlivine = require(folder .. "PlaceOlivine")
local Pixels = require(folder .. "Pixels")

local OlivineQuay = {}

local CELL = 16
local INK = { 66, 74, 107 }
local SLAB = { { 239, 231, 214 }, { 230, 220, 202 }, { 221, 209, 191 }, { 198, 184, 173 } }
local WAVE = { { 165, 181, 206 }, { 148, 165, 194 } }
local KERB = { { 255, 255, 247 }, { 231, 226, 222 }, { 173, 165, 173 }, { 132, 127, 148 } }
local WALL = { { 206, 198, 198 }, { 181, 173, 181 }, { 148, 142, 162 }, { 107, 115, 132 }, { 74, 115, 123 } }
local WET = { 49, 99, 181 } -- the sea in the shade of the wall
local ROSE = { { 82, 140, 222 }, { 49, 82, 156 }, { 247, 206, 74 }, { 255, 255, 247 } }

-- Where the stones begin: sand goes on to the roads and to the beach.
local WEST, NORTH, EAST, SOUTH = 5, 8, 36, 36
local QUAY_WEST, QUAY_NORTH, STREET = 17, 14, 25 -- and the wall: farther on the shore is as it always was

local ROWS = {}
for row in PlaceOlivine.grid:gmatch("%S+") do ROWS[#ROWS + 1] = row end

local function letter(x, y)
  local row = ROWS[math.max(1, math.min(#ROWS, y + 1))]
  x = math.max(0, math.min(#row - 1, x))
  return row:sub(x + 1, x + 1)
end

local function isPaved(x, y) return letter(x, y) == "." and x >= WEST and y >= NORTH and x < EAST and y < SOUTH end
local function isSea(x, y) return letter(x, y) == "~" or letter(x, y) == "w" end

-- Whether a cell is land that ends in a wall.
local function isQuay(x, y)
  local ground, west = letter(x, y), y == STREET and 10 or QUAY_WEST
  return x >= west and y >= QUAY_NORTH and x < EAST and y < SOUTH and ground ~= "~" and ground ~= "w"
    and ground ~= "r" and ground ~= "t" and ground ~= "^"
end

local function isWall(x, y)
  if not isSea(x, y) then return false end
  return isQuay(x - 1, y) or isQuay(x + 1, y) or isQuay(x, y - 1) or isQuay(x - 1, y - 1) or isQuay(x + 1, y - 1)
end

-- The stones: in rows, each half of one from the next.
local function slabTone(x, y)
  local row = math.floor(y / 8)
  local at = x + row % 2 * 8
  if y % 8 == 7 or at % 16 == 15 then return SLAB[4] end
  local pick = Pixels.chance(math.floor(at / 16), row, 21)
  return SLAB[pick > 0.82 and 1 or pick < 0.2 and 3 or 2]
end

local AVENUE = { middle = 20 * CELL, half = 14, from = NORTH * CELL, to = 22 * CELL }

-- Three waves side by side, that go down the wide street.
local function waveTone(x, y)
  local across = x - AVENUE.middle
  if y < AVENUE.from or y >= AVENUE.to or math.abs(across) > AVENUE.half + 3 then return end
  if math.abs(across) >= AVENUE.half + 2 then return WAVE[2] end
  if math.abs(across) >= AVENUE.half then return end
  local at = (across + 4 * math.sin(y * math.pi / 16)) % 9
  if at >= 4.5 then return end
  return (y % 8 == 7 or at < 1) and WAVE[2] or WAVE[1]
end

local WINDS = { x = 20 * CELL, y = 25 * CELL, r = 22 }

-- Eight points, the four long ones over the rest, in a ring.
local function windTone(x, y)
  local dx, dy = x + 0.5 - WINDS.x, y + 0.5 - WINDS.y
  local far = math.sqrt(dx * dx + dy * dy)
  if far > WINDS.r then return end
  if far > WINDS.r - 1.2 then return ROSE[2] elseif far > WINDS.r - 4 then return ROSE[4] end
  if far > WINDS.r - 5 then return ROSE[1] end
  local ax, ay = math.abs(dx), math.abs(dy)
  local long, wide = math.max(ax, ay), math.min(ax, ay)
  if far < 2.2 then return ROSE[3] end
  if wide <= (17 - long) * 0.25 then return (dx > 0) == (dy > 0) == (ax > ay) and ROSE[2] or ROSE[1] end
  local slant, off = (ax + ay) * 0.707, math.abs(ax - ay) * 0.707
  if off <= (13 - slant) * 0.35 then return dx > dy and WAVE[2] or ROSE[3] end
  return SLAB[1]
end

-- How far a pixel of a cell is from a side where the stones end, or nil.
local function kerbAt(cx, cy, column, line)
  local far
  local function near(isOpen, away) if not isOpen then far = math.min(far or 99, away) end end
  near(isPaved(cx - 1, cy), column)
  near(isPaved(cx + 1, cy), CELL - 1 - column)
  near(isPaved(cx, cy - 1), line)
  near(isPaved(cx, cy + 1), CELL - 1 - line)
  for _, way in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
    local across = way[1] < 0 and column or CELL - 1 - column
    local down = way[2] < 0 and line or CELL - 1 - line
    near(isPaved(cx + way[1], cy + way[2]), math.max(across, down))
  end
  return far
end

local function streetTone(cx, cy, column, line)
  local x, y = cx * CELL + column, cy * CELL + line
  local far = kerbAt(cx, cy, column, line)
  if far and far < 4 then
    if far == 0 then return KERB[4] elseif far == 3 then return KERB[3] end
    return (x + y) % 12 == 0 and KERB[3] or KERB[far == 1 and 1 or 2]
  end
  return windTone(x, y) or waveTone(x, y) or slabTone(x, y)
end

local FACE, CAP = 11, 5 -- the wall towards us, and its upper side

local function faceTone(x, line)
  if line > FACE then return line < FACE + 4 and WET or nil end
  if line == FACE then return INK elseif line == 0 then return KERB[1] elseif line == 1 then return KERB[2] end
  if line == 2 then return INK end
  if line > FACE - 3 then return WALL[line == FACE - 1 and 5 or 4] end
  local isJoint = line == 6 or (x + (line > 6 and 6 or 0)) % 12 == 0
  return isJoint and WALL[3] or line == 3 and WALL[1] or WALL[2]
end

-- `away`: from the land.
local function capTone(along, away)
  if away > CAP then return away < CAP + 4 and WET or nil end
  if away == CAP then return INK end
  if along % 16 == 15 then return KERB[3] end
  return KERB[away == 0 and 3 or away < 3 and 1 or 2]
end

-- The sea beside the land.
local function wallTone(cx, cy, column, line)
  local x, y = cx * CELL + column, cy * CELL + line
  if isQuay(cx - 1, cy) and column <= CAP then return capTone(y, column) end
  if isQuay(cx + 1, cy) and CELL - 1 - column <= CAP then return capTone(y, CELL - 1 - column) end
  if isQuay(cx, cy - 1) then return faceTone(x, line) end
  if isQuay(cx - 1, cy) then return capTone(y, column) end
  if isQuay(cx - 1, cy - 1) and column <= CAP then
    return column == CAP and line <= FACE and INK or faceTone(x, line)
  end
  if isQuay(cx + 1, cy - 1) and column >= CELL - 1 - CAP then
    return column == CELL - 1 - CAP and line <= FACE and INK or faceTone(x, line)
  end
end

-- The upper side of the wall, on land with the sea behind it.
local function backTone(cx, cy, column, line)
  if isPaved(cx, cy) or not (isQuay(cx, cy) and isSea(cx, cy - 1)) or line > CAP then return end
  if line == 0 then return INK end
  return capTone(cx * CELL + column, CAP - line)
end

local function toneAt(cx, cy, column, line)
  if isWall(cx, cy) then return wallTone(cx, cy, column, line) end
  if isPaved(cx, cy) then return streetTone(cx, cy, column, line) end
  return backTone(cx, cy, column, line)
end

-- Whether something of it is seen on a cell.
function OlivineQuay.seen(x, y)
  return isWall(x, y) or isPaved(x, y) or isQuay(x, y) and isSea(x, y - 1)
end

OlivineQuay.WIDE, OlivineQuay.HIGH = #ROWS[1], #ROWS

function OlivineQuay.draw()
  return Picture.draw(OlivineQuay.WIDE * CELL, OlivineQuay.HIGH * CELL, function(c)
    for cy = 0, OlivineQuay.HIGH - 1 do
      for cx = 0, OlivineQuay.WIDE - 1 do
        for at = 0, OlivineQuay.seen(cx, cy) and CELL * CELL - 1 or -1 do
          local column, line = at % CELL, math.floor(at / CELL)
          c:dot(toneAt(cx, cy, column, line), cx * CELL + column, cy * CELL + line)
        end
      end
    end
  end)
end

return OlivineQuay
