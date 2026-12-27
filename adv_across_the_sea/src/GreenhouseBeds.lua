-- The beds of flowers that make the maze of Goldenrod City's GYM: white
-- stone, thick leaves, and flowers of a kind for each stretch.  A row of them
-- is drawn whole and then cut, a piece of src/Furniture.lua for each cell.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local GreenhouseBeds = {}
GreenhouseBeds.__index = GreenhouseBeds

local CELL = 16
local BED = "F"
local INK = { 49, 57, 74 }
local STONE = { { 255, 255, 255 }, { 239, 231, 239 }, { 206, 198, 222 }, { 165, 156, 198 } }
local LEAF = { { 24, 90, 74 }, { 41, 123, 74 }, { 74, 165, 74 }, { 123, 206, 82 }, { 189, 239, 115 } }
local EDGE = { 24, 66, 66 }

local ROSE = { ".###..", "#dLd#.", "#LdLL#", "#dLLd#", ".#dd#.", "..##.." }
local DAISY = { "..L..", ".LLL.", "LLyLL", ".LLd.", "..d.." }
local TULIP = { "L.L.L", "LLLLd", "LLLdd", ".Ldd.", "..g..", "..g.." }
local CLUSTER = { ".LLd..", "LLdLLd", "LdLLdL", "dLLdLd", ".dLdd." }
local BLOOM = { ".LL.LL.", "LLLdLLL", ".LdydL.", "LLLdLLd", ".Ld.dd." }

-- { drawing, light, dark, border }.
local KINDS = {
  { ROSE, { 255, 148, 181 }, { 239, 82, 132 }, { 165, 41, 99 } },
  { DAISY, { 255, 255, 255 }, { 222, 214, 239 } },
  { TULIP, { 255, 107, 99 }, { 222, 57, 74 } },
  { CLUSTER, { 206, 173, 255 }, { 156, 115, 231 } },
  { TULIP, { 255, 222, 90 }, { 247, 173, 49 } },
  { BLOOM, { 255, 189, 214 }, { 247, 132, 173 } },
  { ROSE, { 255, 255, 239 }, { 255, 214, 198 }, { 206, 148, 156 } },
  { BLOOM, { 173, 214, 255 }, { 107, 156, 239 } },
}
local HEART, STEM = { 255, 206, 66 }, { 74, 165, 74 }

-- `rows`: the maze, in letters.
function GreenhouseBeds.new(rows)
  return setmetatable({ rows = rows, wide = #rows[1], drawn = {} }, GreenhouseBeds)
end

function GreenhouseBeds:has(x, y)
  local row = self.rows[y + 1]
  return row ~= nil and x >= 0 and row:sub(x + 1, x + 1) == BED
end

-- Calls `each(x, y)` for every cell with flowers.
function GreenhouseBeds:cells(each)
  for y = 0, #self.rows - 1 do
    for x = 0, self.wide - 1 do
      if self:has(x, y) then each(x, y) end
    end
  end
end

local FRONT = 10 -- lines of stone that are seen

-- The stone towards us, with a panel in each cell.
local function stone(c, left, isFirst, isLast)
  local top = CELL * 2 - FRONT
  c:box(STONE[1], left, top, CELL, 2)
  c:box(STONE[4], left, top + 2, CELL, 1)
  c:box(STONE[2], left, top + 3, CELL, FRONT - 4)
  c:box(STONE[3], left + 3, top + 4, 10, 4)
  c:box(STONE[1], left + 4, top + 5, 9, 3)
  c:box(INK, left, CELL * 2 - 1, CELL, 1)
  if isFirst then c:box(INK, left, top, 1, FRONT) end
  if isLast then
    c:box(STONE[3], left + 14, top + 3, 1, FRONT - 4)
    c:box(INK, left + 15, top, 1, FRONT)
  end
end

-- The leaves of a stretch, from pixel `from` to `to`.
local function leaves(c, from, to, line)
  local balls = {}
  c:box(LEAF[1], from + 1, 14, to - from - 2, 9)
  local steps = math.ceil((to - from - 11) / 5)
  for i = 0, steps do
    local x = from + 5.5 + (to - from - 11) * i / steps
    balls[#balls + 1] = { x, 13 + Pixels.chance(x, line, 1) * 3, 5.4 + Pixels.chance(line, x, 2) }
    balls[#balls + 1] = { x, 19, 4.6 + Pixels.chance(line, x, 3) }
  end
  c:balls(LEAF, balls, { edge = EDGE, leaves = 0.5, soft = 0.8 })
end

local function kindOf(x, y)
  return KINDS[math.floor(Pixels.chance(math.floor(x / 4), math.floor(y / 3), 12) * #KINDS) + 1]
end

local function flower(c, kind, x, y)
  c:stamp(kind[1], { L = kind[2], d = kind[3], ["#"] = kind[4], y = HEART, g = STEM }, x, y)
end

-- Three or four flowers in a cell, those in front the last.
local function flowers(c, x, y)
  local kind = kindOf(x, y)
  for i = 0, 3 do
    local dx = (i * 7 + math.floor(Pixels.chance(x, y, i) * 3)) % 11
    local dy = 7 + i * 3 + math.floor(Pixels.chance(y, x, i + 5) * 3)
    if i < 3 or Pixels.chance(x, y, 9) < 0.6 then flower(c, kind, x * CELL + dx, dy) end
  end
end

-- A row of the maze: two cells high, the upper one only for what stands out.
function GreenhouseBeds:drawRow(c, y)
  local from
  for x = 0, self.wide do
    if self:has(x, y) then
      from = from or x
      if not self:has(x, y + 1) then stone(c, x * CELL, not self:has(x - 1, y), not self:has(x + 1, y)) end
    elseif from then
      leaves(c, from * CELL, x * CELL, y)
      from = nil
    end
  end
  for x = 0, self.wide - 1 do
    if self:has(x, y) then
      if self:has(x, y + 1) then c:box(LEAF[1], x * CELL + 1, 23, CELL - 2, 9) end
      flowers(c, x, y)
    end
  end
end

function GreenhouseBeds:cut(x, y)
  self.drawn[y] = self.drawn[y] or Picture.draw(self.wide * CELL, CELL * 2, function(c) self:drawRow(c, y) end)
  local row, pixels = self.drawn[y], {}
  for line = 0, CELL * 2 - 1 do
    for column = 0, CELL - 1 do
      pixels[line * CELL + column] = row.pixels[line * row.width + x * CELL + column]
    end
  end
  return { width = CELL, height = CELL * 2, pixels = pixels }
end

local function nameOf(x, y) return ("flowerBed%d_%d"):format(x, y) end

function GreenhouseBeds:add(pieces)
  self:cells(function(x, y)
    pieces[nameOf(x, y)] = { draw = function() return self:cut(x, y) end, high = 2, solid = { ".", "#" } }
  end)
end

-- The things of a room that has the maze from cell `left`, `top` on, after
-- `things`.
function GreenhouseBeds:things(left, top, things)
  self:cells(function(x, y) things[#things + 1] = { nameOf(x, y), left + x, top + y - 1 } end)
  return things
end

return GreenhouseBeds
