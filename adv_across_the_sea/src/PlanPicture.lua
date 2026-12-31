-- A picture of an inside of several rooms, from its plan (src/PlanWalls.lua)
-- and a list of finishes:
--
--   floors   by name: the tone of a pixel, from its x and y in the room and
--            how far it is from the nearest wall, up to a cell
--   walls    by name: that of a wall, from its x in the room and its y in the
--            two cells it is high, from below its top
--   top      the first lines of all of them: a tone by its y, or nil
--   rim      a wall seen from above, from the dark to the room: six tones
--   edge     that of the walls inside of a room (src/ThinWalls.lua), if there
--            are any
--
-- A room says `floor`, the finish of all of it, and `zones`, { x, y, width,
-- height, finish } in cells, for those that differ.  A wall has the finish of
-- the floor below it.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")
local PlanWalls = require(folder .. "PlanWalls")
local ThinWalls = require(folder .. "ThinWalls")

local PlanPicture = {}

local CELL = 16

local function finishAt(room, x, y)
  for _, zone in ipairs(room.zones or {}) do
    if x >= zone[1] and y >= zone[2] and x < zone[1] + zone[3] and y < zone[2] + zone[4] then return zone[5] end
  end
  return room.floor
end

local function rims(c, walls, rim, x, y)
  local left, top = x * CELL, y * CELL
  for i = 0, #rim - 1 do
    if walls:kind(x + 1, y) then c:box(rim[#rim - i], left + CELL - #rim + i, top, 1, CELL) end
    if walls:kind(x - 1, y) then c:box(rim[i + 1], left + i, top, 1, CELL) end
  end
end

-- Below the last row of a floor: the edge it ends in.
local function sill(c, walls, rim, x, row)
  local left = walls:kind(x - 1, row) and 0 or #rim
  local wide = CELL + left + (walls:kind(x + 1, row) and 0 or #rim)
  local tones = { rim[1], rim[2], rim[4], rim[5], rim[6] }
  for line, tone in ipairs(tones) do c:box(tone, x * CELL - left, (row + 1) * CELL + line - 1, wide, 1) end
end

-- Whether each cell around one is wall, by dx and dy.
local function around(room, x, y)
  local out = {}
  for dy = -1, 1 do
    out[dy] = {}
    for dx = -1, 1 do
      local letter = (room.plan[y + dy + 1] or ""):sub(x + dx + 1, x + dx + 1)
      out[dy][dx] = letter == "#" or not PlanWalls.isInside(room.plan, x + dx, y + dy)
    end
  end
  return out
end

-- How far a pixel of a cell is from the walls around it, up to a cell.
local function away(isWall, column, line)
  local far = CELL
  for dy = -1, 1 do
    for dx = -1, 1 do
      if isWall[dy][dx] then
        local across = dx < 0 and column or dx > 0 and CELL - 1 - column or 0
        local down = dy < 0 and line or dy > 0 and CELL - 1 - line or 0
        far = math.min(far, math.max(across, down))
      end
    end
  end
  return far
end

local function floorCell(c, room, floors, x, y)
  local left, top, isWall = x * CELL, y * CELL, around(room, x, y)
  for line = 0, CELL - 1 do
    for column = 0, CELL - 1 do
      local paint = floors[finishAt(room, x + column / CELL, y)] -- a zone may end inside of a cell
      local tone = paint(left + column, top + line, away(isWall, column, line))
      local isDark = isWall[-1][0] and line < 5 or isWall[0][-1] and column < 4
      c:dot(isDark and Joinery.shade(tone, 0.82) or tone, left + column, top + line)
    end
  end
end

-- One of the two rows of a face, of the room's walls or of those inside of it.
local function wallCell(c, room, finishes, x, y, isHigh)
  local paint = finishes.walls[finishAt(room, x, y + (isHigh and 2 or 1))]
  for line = 0, CELL - 1 do
    local at = line + (isHigh and 0 or CELL)
    for column = 0, CELL - 1 do
      c:dot(finishes.top(at) or paint(x * CELL + column, at), x * CELL + column, y * CELL + line)
    end
  end
end

local function cell(c, room, finishes, walls, x, y)
  local inner = PlanWalls.inner(room.plan, x, y)
  local kind = inner ~= "top" and inner or walls:kind(x, y)
  if kind == "floor" or kind == "last" then return floorCell(c, room, finishes.floors, x, y) end
  if kind then return wallCell(c, room, finishes, x, y, kind == "high") end
  rims(c, walls, finishes.rim, x, y)
end

function PlanPicture.draw(room, finishes)
  local plan, walls = room.plan, PlanWalls.new(room.plan, {})
  local picture = Picture.draw(#plan[1] * CELL, (#plan + 1) * CELL, function(c)
    for y = 0, #plan - 1 do
      for x = 0, #plan[1] - 1 do cell(c, room, finishes, walls, x, y) end
    end
    for y = 0, #plan - 2 do
      for x = 0, #plan[1] - 1 do
        local endsInFace = walls:kind(x, y + 1) == "high" and finishes.top(0) -- that has a top of its own
        if walls:kind(x, y) == "last" and not endsInFace then sill(c, walls, finishes.rim, x, y) end
      end
    end
  end)
  if finishes.edge then
    for at, color in pairs(ThinWalls.tops(plan, finishes.edge).pixels) do picture.pixels[at] = color end
  end
  return picture
end

-- What is drawn over who walks behind a wall.
function PlanPicture.over(room, finishes)
  local walls = PlanWalls.new(room.plan, {})
  local function isWall(x, y)
    return PlanWalls.inner(room.plan, x, y) ~= nil or walls:kind(x, y) == "high"
  end
  return ThinWalls.behind(room.plan, isWall, finishes.edge)
end

return PlanPicture
