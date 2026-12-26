-- The routes of a page of the map: which squares go on into which, and the
-- line that joins them, by land or by sea.
local MapLand = require((...):gsub("[^.]+$", "") .. "MapLand")

local MapRoads = {}

local W, SQUARE = MapLand.WIDTH, MapLand.SQUARE
local COLUMNS, ROWS = W / SQUARE, MapLand.HEIGHT / SQUARE
local MIDDLE = 3 -- the line is two pixels wide, and starts here in its square
local DASH = 4 -- a line over the sea: two pixels, and two of water

-- Squares that touch but have no way from one to the other, and wide seas
-- where a line would say nothing.
local HOENN_SEAS = { 12, 13, 14, 39, 40, 41, 42, 43, 56 }
MapRoads.RULES = {
  hoenn = { open = {}, apart = { ["6 2 6 3"] = true, ["7 2 7 3"] = true, ["6 1 7 1"] = true, ["6 2 7 2"] = true },
    alone = { [56] = true } },
}
for _, sec in ipairs(HOENN_SEAS) do MapRoads.RULES.hoenn.open[sec] = true end

local function squareOf(squares, x, y)
  return x >= 0 and y >= 0 and x < COLUMNS and y < ROWS and squares[y * COLUMNS + x] or nil
end
MapRoads.squareOf = squareOf

-- Is it in the middle of a sea of two squares by two or more?
local function isOpenSea(squares, x, y)
  for top = y - 1, y do
    for left = x - 1, x do
      local all = true
      for i = 0, 3 do
        local square = squareOf(squares, left + i % 2, top + math.floor(i / 2))
        all = all and square and square.isSea
      end
      if all then return true end
    end
  end
  return false
end

local function joins(squares, rule, x, y, x2, y2)
  local one, two = squareOf(squares, x, y), squareOf(squares, x2, y2)
  if not one or not two then return false end
  if isOpenSea(squares, x, y) and isOpenSea(squares, x2, y2) then return false end
  if not rule then return true end
  if rule.alone[one.sec] or rule.alone[two.sec] or rule.open[one.sec] and rule.open[two.sec] then return false end
  return not rule.apart[table.concat({ x, y, x2, y2 }, " ")]
end

-- `squares`: by row * 28 + column, { sec, isSea }.  Returns the ways between
-- two squares: { x, y, isDown, isSea }.
function MapRoads.links(squares, rule)
  local out = {}
  for y = 0, ROWS - 1 do
    for x = 0, COLUMNS - 1 do
      for down = 0, 1 do
        local x2, y2 = x + 1 - down, y + down
        if joins(squares, rule, x, y, x2, y2) then
          local isSea = squareOf(squares, x, y).isSea or squareOf(squares, x2, y2).isSea
          out[#out + 1] = { x = x, y = y, isDown = down == 1, isSea = isSea }
        end
      end
    end
  end
  return out
end

local function trace(link, road, lane)
  local left, top = link.x * SQUARE + MIDDLE, link.y * SQUARE + MIDDLE
  for along = 0, SQUARE + (link.isSea and 0 or 1) do
    for side = 0, 1 do
      local x, y = left + (link.isDown and side or along), top + (link.isDown and along or side)
      if not link.isSea then road[y * W + x] = true
      elseif along % DASH < 2 then lane[y * W + x] = true end
    end
  end
end

-- Returns the pixels of the routes by land, and of those by sea.
function MapRoads.trace(links)
  local road, lane = {}, {}
  for _, link in ipairs(links) do trace(link, road, lane) end
  return road, lane
end

return MapRoads
