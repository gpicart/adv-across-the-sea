-- Paints the ground of a page of the map: the sea with its waves and shoals,
-- the land by its height, the routes, and some trees and mountains where
-- nothing else is.  Every pixel is told as "rrggbb".
local folder = (...):gsub("[^.]+$", "")
local MapLand = require(folder .. "MapLand")
local MapRoads = require(folder .. "MapRoads")
local Pixels = require(folder .. "Pixels")

local MapPainting = {}

local W, H, SQUARE = MapLand.WIDTH, MapLand.HEIGHT, MapLand.SQUARE
local SEA, DEEP, at = MapLand.SEA, MapLand.DEEP, MapLand.at
local COLOR = {
  sea = "8cc4dc", stripe = "7cb6d2", wave = "a6d4e4", shoal = "b4dfe6", foam = "e6f4ec", deep = "5c94c0",
  coast = "34543c", cliff = "4c7844", road = "fff4d0", edge = "8c5c30", lane = "f4fbff",
}
local LAND = { "7cb860", "98c86c", "b8d480", "d6d08c", "ecdcac" }
local SHADE = { "5c9c4c", "7cac58", "a0b868", "bca870" } -- of a higher ground on this one
local MOUNTAIN = { colors = { l = "f8ecc8", d = "9c8058" }, rows = {
  "...l...", "..lld..", ".llddd.", "lllddd.", "llddddd" } }
local TREE = { colors = { l = "5ca054", d = "3c7c44" }, rows = { ".ll.", "llld", "lddd", ".dd." } }
local WAVE = { 0, 0, -1, -1, -1, 0, 0 }
local FOAM, SHOAL = 2, 10 -- how far from land, squared
local THING = { step = 3, left = 5, top = 4, across = 5, down = 4, seed = 5, trees = 0.75 }

local function isLand(kind) return kind > SEA and kind < DEEP end

-- How far the nearest land is, squared, up to three pixels away.
local function shoreAt(land, x, y)
  local least
  for down = -3, 3 do
    for across = -3, 3 do
      local far = down * down + across * across
      if (not least or far < least) and isLand(at(land, x + across, y + down)) then least = far end
    end
  end
  return least
end

local function seaColor(land, x, y)
  local far = shoreAt(land, x, y)
  if far and far <= FOAM then return COLOR.foam end
  if at(land, x, y) == DEEP then return COLOR.deep end
  if far and far <= SHOAL then return COLOR.shoal end
  return y % 8 == 3 and COLOR.stripe or COLOR.sea
end

local function isShore(land, x, y)
  return not (isLand(at(land, x - 1, y)) and isLand(at(land, x + 1, y)) and isLand(at(land, x, y - 1))
    and isLand(at(land, x, y + 1)))
end

local function landColor(land, x, y)
  local kind = at(land, x, y)
  if isShore(land, x, y) then return COLOR.coast end
  if not isLand(at(land, x, y + 2)) then return COLOR.cliff end
  local above, before = at(land, x, y - 1), at(land, x - 1, y)
  local isShaded = isLand(above) and above > kind or isLand(before) and before > kind
  return isShaded and SHADE[kind] or LAND[kind]
end

local function isFree(land, left, top, right, bottom)
  for y = top, bottom do
    for x = left, right do
      if isLand(at(land, x, y)) then return false end
    end
  end
  return true
end

local function waves(out, land)
  for line = 0, math.floor((H - 6) / 11) do
    local y = 5 + line * 11
    for x = line % 2 * 12 + 4, W - 10, 24 do
      if isFree(land, x - 2, y - 3, x + 10, y + 3) then
        for i, up in ipairs(WAVE) do out[(y + up) * W + x + i - 1] = COLOR.wave end
      end
    end
  end
end

-- Returns the pixels nothing else goes near.
local function routes(out, squares, rule)
  local road, lane = MapRoads.trace(MapRoads.links(squares, rule))
  local taken = {}
  for i in pairs(lane) do out[i], taken[i] = COLOR.lane, true end
  for i in pairs(road) do
    for _, step in ipairs({ 1, -1, W, -W }) do
      if not road[i + step] then out[i + step], taken[i + step] = COLOR.edge, true end
    end
    out[i], taken[i] = COLOR.road, true
  end
  return taken
end

-- The lowest and the highest ground of a thing's place, and whether it is free.
local function placeOf(land, taken, x, y)
  local low, high = DEEP, SEA
  for py = y - THING.down, y + THING.down do
    for px = x - THING.across, x + THING.across do
      if taken[py * W + px] then return nil end
      if math.abs(py - y) <= 3 and math.abs(px - x) <= 4 then
        low, high = math.min(low, at(land, px, py)), math.max(high, at(land, px, py))
      end
    end
  end
  return low, high
end

local function put(out, taken, thing, x, y)
  local left, top = x - math.floor(#thing.rows[1] / 2), y - math.floor(#thing.rows / 2)
  for line, row in ipairs(thing.rows) do
    for column = 1, #row do
      local color = thing.colors[row:sub(column, column)]
      local i = (top + line - 1) * W + left + column - 1
      if color then out[i], taken[i] = color, true end
    end
  end
end

local function spots()
  local out = {}
  for y = THING.top, H - THING.top - 1, THING.step do
    for x = THING.left, W - THING.left - 1, THING.step do
      out[#out + 1] = { x = x, y = y, turn = Pixels.chance(x, y, THING.seed) }
    end
  end
  table.sort(out, function(a, b) return a.turn < b.turn end)
  return out
end

-- Mountains on the high ground, trees on the low.
local function things(out, land, taken)
  for _, spot in ipairs(spots()) do
    local low, high = placeOf(land, taken, spot.x, spot.y)
    if low and low >= 4 and high < DEEP then put(out, taken, MOUNTAIN, spot.x, spot.y)
    elseif low and low > SEA and high <= 2 and Pixels.chance(spot.y, spot.x, THING.seed) < THING.trees then
      put(out, taken, TREE, spot.x, spot.y)
    end
  end
end

-- `land`: of src/MapLand.lua; `squares` and `rule`: of src/MapRoads.lua, and a
-- square with `isMarked` has a drawing over it.
function MapPainting.paint(land, squares, rule)
  local out = {}
  for i = 0, W * H - 1 do
    local x, y = i % W, math.floor(i / W)
    out[i] = (isLand(land[i]) and landColor or seaColor)(land, x, y)
  end
  waves(out, land)
  local taken = routes(out, squares, rule)
  for i, square in pairs(squares) do
    if square.isMarked then
      MapLand.within(i % (W / SQUARE), math.floor(i / (W / SQUARE)), 4, function(x, y) taken[y * W + x] = true end)
    end
  end
  things(out, land, taken)
  return out
end

return MapPainting
