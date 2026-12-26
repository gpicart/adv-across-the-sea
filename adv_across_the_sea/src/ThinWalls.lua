-- The walls inside a plan (src/PlanWalls.lua) that are one cell thick, drawn
-- by us over its floor: dark on top with white edges, as those of Kanto's
-- hideouts, and their face where there is floor below.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local ThinWalls = {}

local CELL, EDGE = 16, 4 -- pixels
local FACE = 11 -- how high the face is
local BLACK, INK, WHITE, DUST = { 0, 0, 0 }, { 82, 82, 107 }, { 255, 255, 255 }, { 181, 181, 165 }
local SHADE = { 123, 123, 123 }
local PAINT = { face = { 198, 206, 214 }, line = { 107, 165, 173 } }

local function face(c, left, top, paint)
  c:box(WHITE, left, top, CELL, 5)
  c:box(DUST, left, top, CELL, 1)
  local y = top + CELL - FACE
  c:box(paint.line, left, y, CELL, 2)
  c:box(WHITE, left, y + 2, CELL, 1)
  c:box(paint.face, left, y + 3, CELL, 4)
  c:box(paint.line, left + 8, y + 3, 1, 4)
  c:box(paint.line, left, y + 7, CELL, 2)
  c:box(INK, left, y + 9, CELL, 1)
  c:box(SHADE, left, y + 10, CELL, 1)
end

-- The white edges of a cell seen from above: those that no wall goes on from.
-- `ends` are the sides without any wall at all, which have a line.
local function edges(c, left, top, open, ends)
  if open.left then c:box(WHITE, left, top, EDGE + 1, CELL) end
  if open.right then c:box(WHITE, left + CELL - EDGE - 1, top, EDGE + 1, CELL) end
  if open.up then
    c:box(WHITE, left, top, CELL, EDGE)
    c:box(DUST, left, top, CELL, 1)
  end
  if ends.left then c:box(INK, left, top, 1, CELL) end
  if ends.right then c:box(INK, left + CELL - 1, top, 1, CELL) end
end

-- `seen`: whether a cell is a wall seen from above, with no floor below it.
local function cell(c, x, y, isWall, seen, paint)
  local left, top = x * CELL, y * CELL
  local ends = { left = not isWall(x - 1, y), right = not isWall(x + 1, y) }
  if seen(x, y) then
    c:box(BLACK, left, top, CELL, CELL)
    edges(c, left, top, { up = not isWall(x, y - 1), left = not seen(x - 1, y), right = not seen(x + 1, y) }, ends)
    return
  end
  face(c, left, top, paint)
  if ends.left then c:box(INK, left, top, 1, CELL - 1) end
  if ends.right then c:box(INK, left + CELL - 1, top, 1, CELL - 1) end
end

-- All of those of a plan, as one picture of its size.  `paint`: the colours of
-- their face and of its lines, those of the hideouts when it is not given.
function ThinWalls.draw(plan, paint)
  local function at(x, y)
    local row = plan[y + 1]
    return x >= 0 and row and row:sub(x + 1, x + 1) or ""
  end
  local function isWall(x, y) return at(x, y) == "#" end
  local function seen(x, y) return isWall(x, y) and (isWall(x, y + 1) or at(x, y + 1) == " ") end
  return Picture.draw(#plan[1] * CELL, #plan * CELL, function(c)
    for y = 0, #plan - 1 do
      for x = 0, #plan[1] - 1 do
        if isWall(x, y) then cell(c, x, y, isWall, seen, paint or PAINT) end
      end
    end
  end)
end

return ThinWalls
