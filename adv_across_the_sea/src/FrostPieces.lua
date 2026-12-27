-- What grows by the frozen lake of Mahogany Town's GYM (src/IceFloor.lua):
-- clusters of ice crystals, and fir trees under the snow.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local FrostPieces = {}

local SNOW = { { 255, 255, 255 }, { 231, 239, 255 }, { 198, 214, 247 }, { 148, 173, 222 } }
local CRYSTAL = { { 255, 255, 255 }, { 198, 239, 255 }, { 132, 206, 247 }, { 82, 156, 222 }, { 57, 115, 189 },
  { 33, 66, 132 } }

-- Which of the tones a prism has at a point: `along` from its foot, `across`
-- from its middle; nil outside.  Its tip is cut slanted, brighter on a side.
local function facet(along, across, high, half)
  local tip = high - half * 2.2
  local reach = along > tip and half * (high - along) / (high - tip) or half
  if along < 0 or along > high or math.abs(across) > reach + 0.4 then return nil end
  if math.abs(across) > reach - 0.6 then return 6 end
  local ridge = -half * 0.3
  if along > tip then return across < ridge * 0.5 and 1 or 3 end
  if math.abs(across - ridge) < 0.5 then return 1 end
  return across < ridge and 2 or across < half * 0.45 and 3 or along < high * 0.35 and 5 or 4
end

-- One prism from x, y on that leans by `angle`.
local function prism(c, x, y, high, half, angle)
  local cos, sin = math.cos(angle), math.sin(angle)
  for dy = -math.ceil(high) - 2, 0 do
    for dx = -math.ceil(high) - 4, math.ceil(high) + 4 do
      local along, across = dx * sin - dy * cos, dx * cos + dy * sin
      local tone = facet(along, across, high, half)
      if tone then c:dot(CRYSTAL[tone], x + dx, y + dy) end
    end
  end
end

-- Those of a cluster, the ones behind first: { x, y, how tall, half how wide,
-- how far it leans }.
local CLUSTERS = {
  { { -3, -3, 18, 2.9, -0.3 }, { 4, -3, 15, 2.7, 0.42 }, { 0, -2, 25, 3.8, 0.04 }, { -4, 0, 11, 2.5, -0.7 },
    { 4, 0, 10, 2.4, 0.75 } },
  { { 2, -3, 20, 3.4, 0.16 }, { -3, -2, 15, 2.9, -0.38 }, { 5, 0, 10, 2.4, 0.7 }, { 0, 0, 9, 2.4, -0.1 } },
  { { -3, -1, 11, 2.6, -0.5 }, { 4, -1, 10, 2.5, 0.55 }, { 0, -1, 16, 3.2, 0.05 } },
}

-- Cluster number `kind`, its foot in the snow at x, y.
function FrostPieces.crystals(c, x, y, kind)
  for column = -8, 11 do c:box(SNOW[3], x + column, y, 1, 1) end
  for _, one in ipairs(CLUSTERS[kind]) do prism(c, x + one[1], y + one[2], one[3], one[4], one[5]) end
  for column = -8, 8 do
    local high = 1 + math.floor(3 * math.sqrt(1 - (column / 8.5) ^ 2) + Pixels.rough(x + column, 7, 4) * 1.5)
    c:box(SNOW[1], x + column, y - high, 1, high)
    c:box(SNOW[2], x + column, y, 1, 1)
  end
end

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
