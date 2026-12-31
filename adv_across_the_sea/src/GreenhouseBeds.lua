-- The beds that make the maze of Goldenrod City's GYM
-- (src/GreenhouseFloor.lua): low hedges in white planters, joined where they
-- touch, with a kind of flower for each stretch.  Each stays in its own cell:
-- drawn over the one behind, who stands there would seem to be on it.
local GreenhouseBeds = {}

local HEDGE = 10 -- lines of a cell; the rest are the planter's
local INK = { 57, 82, 74 }
local LEAF = { { 156, 231, 107 }, { 115, 198, 82 }, { 74, 156, 74 } }
local PLANTER = { { 255, 247, 239 }, { 222, 206, 214 }, { 198, 181, 198 } }
local STEM = { 41, 115, 66 }

local TULIP = { "a.a.a", "aabaa", ".aaa.", "..g.." }
local DAISY = { ".aa.", "abba", "abba", ".aa." }

-- { drawing, its colour, its heart }.
local KINDS = {
  { TULIP, { 247, 82, 99 }, { 255, 156, 148 } }, { DAISY, { 255, 222, 82 }, { 231, 148, 41 } },
  { DAISY, { 255, 255, 255 }, { 255, 214, 99 } }, { TULIP, { 198, 140, 255 }, { 140, 90, 214 } },
  { DAISY, { 255, 148, 189 }, { 222, 74, 132 } },
}

-- Where the flowers are in a cell, one way and the other by turns.
local SPOTS = { [0] = { { 1, 5 }, { 6, 1 }, { 11, 3 }, { 7, 6 } }, { { 2, 2 }, { 9, 1 }, { 6, 6 }, { 12, 6 } } }

local function hedge(c, left, top, isFirst, isLast)
  for line = 0, HEDGE - 1 do
    for x = 0, 15 do
      local isEdge = line == 0 or isFirst and (x == 0 or x == 1 and line == 0) or isLast and x == 15
      local tuft, row = (x + math.floor(line / 4) % 2 * 3) % 6, line % 4
      local tone = row == 1 and (tuft == 1 or tuft == 2) and 1 or (row == 3 and tuft > 2 or line > 7) and 3 or 2
      c:dot(isEdge and INK or LEAF[tone], left + x, top + line)
    end
  end
end

local function planter(c, left, top, isFirst, isLast)
  local from = isFirst and 1 or 0
  local wide = 16 - from - (isLast and 1 or 0)
  c:boxes({ { INK, 0, 0, 16, 6 }, { PLANTER[1], from, 1, wide, 2 }, { PLANTER[2], from, 3, wide, 2 } }, left, top)
end

local function flowers(c, x, y, left, top, isLast)
  local kind = KINDS[(math.floor(x / 3) + math.floor(y / 2) * 2) % #KINDS + 1]
  for _, spot in ipairs(SPOTS[(x + y) % 2]) do
    if spot[1] + #kind[1][1] <= (isLast and 15 or 16) then
      c:stamp(kind[1], { a = kind[2], b = kind[3], g = STEM }, left + spot[1], top + spot[2])
    end
  end
end

function GreenhouseBeds.draw(c)
  c:cells("F", function(x, y, left, top)
    if not c:is("F", x + 1, y) then c:shade(left + 16, top + 3, 3, 13) end
  end)
  c:cells("F", function(x, y, left, top)
    local isFirst, isLast = not c:is("F", x - 1, y), not c:is("F", x + 1, y)
    hedge(c, left, top, isFirst, isLast)
    planter(c, left, top + HEDGE, isFirst, isLast)
    if not isLast and x % 2 == 1 then c:box(PLANTER[3], left + 15, top + HEDGE + 1, 1, 4) end
    flowers(c, x, y, left, top, isLast)
  end)
end

return GreenhouseBeds
