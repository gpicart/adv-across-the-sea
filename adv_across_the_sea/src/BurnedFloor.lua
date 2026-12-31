-- The boards of the BURNED TOWER, each as black as the fire left it, with the
-- light that comes in by its wall (src/BurnedWall.lua), the hole that a floor
-- so old has, the ladder that goes down, and the mat of the door.
local folder = (...):gsub("[^.]+$", "")
local BurnedPlan = require(folder .. "BurnedPlan")
local BurnedWall = require(folder .. "BurnedWall")
local BurnedWood = require(folder .. "BurnedWood")
local GymRoom = require(folder .. "GymRoom")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local BurnedFloor = {}

local INK, DARK, OLD = BurnedWood.INK, BurnedWood.DARK, BurnedWood.OLD
-- The light edge of a board, the board and the line below, from the one in the
-- light to the blackest.
local BOARDS = {
  { { 239, 206, 156 }, { 222, 181, 132 }, { 181, 140, 107 } },
  { { 198, 156, 123 }, { 181, 140, 107 }, { 140, 107, 90 } },
  { { 165, 132, 115 }, { 148, 115, 99 }, { 115, 90, 82 } },
  { { 132, 107, 107 }, { 115, 90, 90 }, { 90, 66, 74 } },
}
local LIT, HIGH = 1, 8 -- the first of them, and a board's height
local FIRE = { x = 128, y = 136, wide = 120, high = 105 } -- where it began
local PIT, LADDER, MAT = { 128, 160 }, { 80, 256 }, { 96, 256 }

-- How much of the fire a spot got, in patches.
local function heat(x, y)
  local dx, dy = (x - FIRE.x) / FIRE.wide, (y - FIRE.y) / FIRE.high
  return 1 - math.sqrt(dx * dx + dy * dy) + Pixels.rough(x + y * 3, 5, 44) * 0.28 + Pixels.rough(y - x, 9, 60) * 0.2
end

-- What comes in by the wall falls to the left.
local function isLit(x, y)
  local down = y - BurnedWall.HIGH
  if down < 0 or down > 38 then return false end
  for _, open in ipairs(BurnedWall.OPEN) do
    local moved = math.floor(down * 0.4)
    if x > open[1] + 4 - moved and x < open[2] - 6 - moved then return true end
  end
  return false
end

local function boardAt(x, y)
  local row, line = math.floor(y / HIGH), y % HIGH
  local middle = row * HIGH + 4
  local hot = heat(x + Pixels.chance(math.floor(line / 2), row, 3) * 5, middle)
  local tones = BOARDS[isLit(x, y) and LIT or hot > 0.62 and 4 or hot > 0.24 and 3 or 2]
  if line == HIGH - 1 or (x + row * 37) % 72 == 0 then return tones[3] end
  if line == 4 and Pixels.chance(math.floor(x / 9), row, 7) > 0.86 then return tones[3] end
  return tones[line == 0 and 1 or 2]
end

-- A hole with its edge full of broken boards; `reach(line)` gives how far it
-- goes to each side of its middle.
local function pit(c, x, y, high, reach)
  for line = 0, high - 1 do
    local left, right = reach(line)
    c:box(DARK, x - left, y + line, left + right, 1)
    c:dot(OLD[1], x - left - 1, y + line)
    c:dot(OLD[2], x + right, y + line)
    if line < 3 then c:box(BurnedWood.CHAR[2], x - left, y + line, left + right, 1) end
    if line == 0 then c:box(INK, x - left, y, left + right, 1) end
  end
end

local CRACKS = { { -9, 4, -20, 1 }, { -8, 12, -17, 17 }, { 8, 3, 19, 1 }, { 8, 12, 21, 14 }, { -2, 15, -5, 22 } }

local function weakSpot(c)
  local x, y = PIT[1] + 8, PIT[2]
  for _, crack in ipairs(CRACKS) do c:line(INK, x + crack[1], y + crack[2], x + crack[3], y + crack[4]) end
  local left, right = { 4, 6, 8, 6, 7, 5, 8, 7 }, { 5, 7, 5, 7, 6, 8, 6, 4 }
  pit(c, x, y, 16, function(line) return left[math.floor(line / 2) + 1], right[math.floor(line / 2) + 1] end)
end

local function ladder(c)
  local x, y = LADDER[1], LADDER[2]
  c:box(INK, x, y, 16, 16)
  c:frame(OLD[3], x, y, 16, 16)
  c:box(DARK, x + 1, y + 1, 14, 14)
  for _, side in ipairs({ 3, 11 }) do
    c:box(OLD[2], x + side, y + 1, 2, 14)
    c:box(OLD[1], x + side, y + 1, 1, 11)
  end
  for line = 3, 11, 4 do c:box(line < 9 and OLD[1] or OLD[3], x + 5, y + line, 6, 2) end
end

local CLOTH = { { 222, 123, 107 }, { 181, 66, 66 }, { 123, 41, 57 } }

-- What the visitors of today step on.
local function mat(c)
  local x, y = MAT[1] + 2, MAT[2] + 3
  c:box(INK, x, y, 44, 13)
  c:box(CLOTH[2], x + 1, y + 1, 42, 11)
  c:frame(CLOTH[1], x + 3, y + 3, 38, 8)
  c:box(CLOTH[3], x + 1, y + 11, 42, 1)
end

local LEAF = { "aa.", "abb", ".bb" }
local FALLEN = { { 34, 40, 1 }, { 52, 58, 2 }, { 72, 66, 1 }, { 63, 43, 2 }, { 178, 46, 1 }, { 206, 64, 2 },
  { 188, 76, 1 }, { 214, 42, 2 }, { 90, 82, 2 }, { 24, 100, 1 }, { 232, 88, 1 } }
local AUTUMN = { { a = { 231, 107, 66 }, b = { 165, 57, 49 } }, { a = { 255, 198, 82 }, b = { 206, 132, 49 } } }

local function leaves(c)
  for _, one in ipairs(FALLEN) do c:stamp(LEAF, AUTUMN[one[3]], one[1], one[2]) end
end

-- The step before us, open at the door.
local function front(c)
  local top = c.height - 16
  c:box(GymRoom.BLACK, 0, top, c.width, 16)
  c:box(OLD[3], 0, top, c.width, 4)
  c:box(OLD[2], 0, top, c.width, 1)
  c:box(INK, 0, top + 4, c.width, 1)
  for x = 9, c.width, 38 do c:box(BurnedWood.CHAR[2], x, top + 1, 17, 3) end
end

-- As src/Furniture.lua wants the walls and the floor of a room.
function BurnedFloor.draw()
  local c = GymRoom.new(BurnedPlan)
  for y = BurnedWall.HIGH, c.height - 1 do
    for x = 0, c.width - 1 do c:dot(boardAt(x, y), x, y) end
  end
  BurnedWall.draw(c)
  c:shade(0, BurnedWall.HIGH, c.width, 4, { 0.72, 0.68, 0.74 })
  weakSpot(c)
  ladder(c)
  leaves(c)
  front(c)
  mat(c)
  return { width = c.width, height = c.height, pixels = c.pixels }
end

-- The floor where the ladder will be, for as long as nobody can go down it.
local function whole()
  return Picture.draw(16, 16, function(c)
    for y = 0, 15 do
      for x = 0, 15 do c:dot(boardAt(LADDER[1] + x, LADDER[2] + y), x, y) end
    end
  end)
end

local NEAR = 16 -- from the hole to the ends of its cracks, at each side

-- The floor where the hole will be: only what the hole changes is painted.
local function unbroken()
  local wide, high = NEAR * 2 + 16, 32
  local broken = GymRoom.new(BurnedPlan)
  broken.pixels = {}
  weakSpot(broken)
  return Picture.draw(wide, high, function(c)
    for y = 0, high - 1 do
      for x = 0, wide - 1 do
        local column, line = PIT[1] - NEAR + x, PIT[2] + y
        if broken.pixels[line * broken.width + column] then c:dot(boardAt(column, line), x, y) end
      end
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function BurnedFloor.add(pieces)
  pieces.wholeBoards = { draw = whole, high = 1, flat = true, solid = { "." } }
  pieces.soundBoards = { draw = unbroken, high = 2, flat = true, solid = { "...", "..." } }
  return pieces
end

return BurnedFloor
