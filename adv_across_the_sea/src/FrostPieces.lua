-- The fir trees under the snow of Mahogany Town's GYM (src/IceFloor.lua).
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local FrostPieces = {}

local SNOW = { { 255, 255, 255 }, { 231, 239, 255 }, { 198, 214, 247 }, { 148, 173, 222 } }
local LEAF = { { 107, 181, 140 }, { 66, 140, 115 }, { 41, 99, 99 }, { 24, 66, 82 } }
local BARK = { { 132, 90, 74 }, { 82, 57, 66 } }
local INK, RIM = { 24, 49, 74 }, { 99, 132, 189 }

-- The skirts of branches of a fir from the ground up: { top, foot, half its
-- width there }.  It is low, so that the face of who stands behind is seen.
local SKIRTS = { { 27, 41, 12 }, { 21, 34, 9.5 }, { 15, 27, 6.5 } }

-- From which line to which a skirt is seen at a column, and down to where the
-- snow covers it.
local function twigs(one, x, seed)
  local top, foot, half = one[1], one[2], one[3]
  local out = math.abs(x) / half
  if out > 1 then return 1, 0, 0 end
  local twig = math.abs((x + seed) % 5 - 2)
  local from = top + math.floor((foot - top) * out ^ 1.25)
  local to = foot - math.floor(out * 3.5) + (2 - twig)
  return from, to, from + 3 + math.floor((to - from) * 0.4) - twig + (x < 0 and 1 or -1)
end

local function leaf(one, x, y, to, seed)
  local shade = (x > one[3] * 0.35 and 1 or 0) + (y > to - 3 and 1 or 0)
  local isTip = (x + seed) % 5 == 2 and y % 3 ~= 0
  return LEAF[math.max(1, 2 + shade - (isTip and 1 or 0))]
end

-- One skirt: snow lies on its branches, that end in points, and it is dark
-- below them.
local function skirt(c, middle, one, seed)
  local function has(x, y)
    local from, to = twigs(one, x, seed)
    return y >= from and y <= to
  end
  for x = -math.ceil(one[3]), math.ceil(one[3]) do
    local from, to, snow = twigs(one, x, seed)
    for y = from, to do
      local isRim = not (has(x - 1, y) and has(x + 1, y) and has(x, y - 1) and has(x, y + 1))
      local tone = leaf(one, x, y, to, seed)
      if y <= snow then tone = SNOW[(x > one[3] * 0.35 or y > snow - 2) and 3 or 1] end
      if isRim then tone = y <= snow and RIM or INK end
      c:dot(tone, middle + x, y)
    end
  end
end

local WIDE, HIGH = 48, 48

local function fir()
  return Picture.draw(WIDE, HIGH, function(c)
    local middle = WIDE / 2
    for x = -10, 11 do
      local deep = math.floor(2.9 * math.sqrt(1 - (x / 11.5) ^ 2))
      c:box(SNOW[4], middle + x, 44 - deep, 1, deep * 2)
    end
    c:box(INK, middle - 3, 38, 6, 7)
    c:box(BARK[1], middle - 2, 38, 2, 6)
    c:box(BARK[2], middle, 38, 2, 6)
    for i, one in ipairs(SKIRTS) do skirt(c, middle, one, i * 2) end
    for x = -5, 5 do
      local high = 3 - math.floor(math.abs(x) / 2)
      c:box(SNOW[1], middle + x, 45 - high, 1, high)
      c:box(SNOW[3], middle + x, 45, 1, 1)
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.  Only the middle of its foot is taken.
function FrostPieces.add(pieces)
  pieces.snowFir = { draw = fir, high = 3, solid = { "", "", " #" } }
  return pieces
end

return FrostPieces
