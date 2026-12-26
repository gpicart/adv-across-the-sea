-- The land of a page of the map, read from the picture its game draws: how
-- high each pixel is, with what the game paints over it taken out.  The
-- pictures of these games use a few exact colours, and each has one meaning.
local MapLand = { WIDTH = 224, HEIGHT = 120, SQUARE = 8 }

local W, H, SQUARE = MapLand.WIDTH, MapLand.HEIGHT, MapLand.SQUARE
MapLand.SEA, MapLand.DEEP = 0, 6 -- 1 to 5 is land, from the lowest
local SEA, DEEP, KINDS = MapLand.SEA, MapLand.DEEP, 6

-- The ground's colours and those of a route over it, by height.
local TINTS = {
  { "198408", "007300", "e6a500" }, { "3aad08", "efbd3a" }, { "52ce08", "63d600", "f7d652" },
  { "73e621", "adef31", "efe673" }, { "adf73a", "d6ff7b", "f7ef8c" },
}
local WATER = { "90b8f8", "a5b5ff", "9cd6ff", "5294d6", "5aade6", "4a9ce6", "2984e6", "7bb5d6" }
local BRIDGE = { "e6dea5", "cece94", "efe6ad" } -- a route over the sea, on posts
local DIVE = { "426bce", "214ac5" }
-- How much of a picture may be in no list before it is told unknown.
local STRANGE = 0.04

local kinds, wet = {}, {}
for height, list in ipairs(TINTS) do
  for _, hex in ipairs(list) do kinds[tonumber(hex, 16)] = height end
end
for _, hex in ipairs(WATER) do kinds[tonumber(hex, 16)], wet[tonumber(hex, 16)] = SEA, true end
for _, hex in ipairs(DIVE) do kinds[tonumber(hex, 16)], wet[tonumber(hex, 16)] = DEEP, true end
for _, hex in ipairs(BRIDGE) do kinds[tonumber(hex, 16)] = SEA end

function MapLand.at(land, x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return SEA end
  return land[y * W + x]
end

-- Calls `work(x, y)` for each pixel of the square, and `more` around it.
function MapLand.within(column, row, more, work)
  for y = math.max(0, row * SQUARE - more), math.min(H, (row + 1) * SQUARE + more) - 1 do
    for x = math.max(0, column * SQUARE - more), math.min(W, (column + 1) * SQUARE + more) - 1 do work(x, y) end
  end
end

-- What there is most of among the nine pixels round one, itself counted
-- `own` times; nil when none is known.
local function commonest(land, x, y, own)
  local count, best, most = {}, nil, 0
  for down = -1, 1 do
    for across = -1, 1 do
      local px, py = math.max(0, math.min(W - 1, x + across)), math.max(0, math.min(H - 1, y + down))
      local kind = land[py * W + px]
      if kind then count[kind] = (count[kind] or 0) + ((down == 0 and across == 0) and own or 1) end
    end
  end
  for kind = SEA, KINDS do
    if (count[kind] or 0) > most then best, most = kind, count[kind] end
  end
  return best
end

-- Gives the pixels that are not known what is beside them, from the edge in.
local function fill(land, holes)
  while #holes > 0 do
    local found, left = {}, {}
    for _, i in ipairs(holes) do
      local kind = commonest(land, i % W, math.floor(i / W), 1)
      if kind then found[i] = kind else left[#left + 1] = i end
    end
    if not next(found) then break end
    for i, kind in pairs(found) do land[i] = kind end
    holes = left
  end
  for _, i in ipairs(holes) do land[i] = SEA end
end

-- Without the steps of the game's squares.
function MapLand.smooth(land)
  local out = {}
  for y = 0, H - 1 do
    for x = 0, W - 1 do out[y * W + x] = commonest(land, x, y, 2.5) end
  end
  return out
end

-- `at(x, y)`: the colour of a pixel, as one number.  `towns`: the squares
-- { column, row } the game draws a town on.  Returns nil for a picture with
-- other colours than the known ones.
function MapLand.read(at, towns)
  local land, holes, strange = {}, {}, 0
  for i = 0, W * H - 1 do land[i] = kinds[at(i % W, math.floor(i / W))] end
  for _, town in ipairs(towns) do
    MapLand.within(town[1], town[2], 1, function(x, y) land[y * W + x] = -1 end)
  end
  for i = 0, W * H - 1 do
    if land[i] == nil then strange = strange + 1 end
    if land[i] == nil or land[i] == -1 then
      holes[#holes + 1], land[i] = i, nil
    end
  end
  if strange > STRANGE * W * H then return nil end
  fill(land, holes)
  return MapLand.smooth(MapLand.smooth(land))
end

-- Whether the game draws a square as water.
function MapLand.isWet(at, column, row)
  local count = 0
  MapLand.within(column, row, -1, function(x, y)
    if wet[at(x, y)] then count = count + 1 end
  end)
  return count > 0.6 * (SQUARE - 2) ^ 2
end

return MapLand
