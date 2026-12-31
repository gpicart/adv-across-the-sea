-- The ground of a big city: which block (src/HostTiles.lua) each cell of its
-- paving, of the darker stones around its houses and of its railings is.
local HostTiles = require((...):gsub("[^.]+$", "") .. "HostTiles")
local SAFFRON, STONES = HostTiles.SAFFRON, HostTiles.STONES

local CityBlocks = {}

local ACROSS = 8
local PLAZA = 0x2E9 -- in the middle of the nine that end in grass
local SHADE = 0x2E3 -- the first of nine

local STREETS = { plaza = true, shade = true, railing = true }

local function isStreet(grid, x, y) return STREETS[grid:ground(x, y)] == true end
local function isCity(grid, x, y) return isStreet(grid, x, y) or grid:ground(x, y) == "path" end

-- The paving goes on to the rocks of a shore, without grass between them.
local function isPaving(grid, x, y) return isCity(grid, x, y) or grid:ground(x, y) == "sea" end

-- Whether a cell of the sea is beside a city.
function CityBlocks.isShore(grid, x, y)
  return isStreet(grid, x - 1, y) or isStreet(grid, x + 1, y) or isStreet(grid, x, y - 1) or isStreet(grid, x, y + 1)
end

-- Which of three blocks: the first, the middle or the last.
local function side(before, after) return not before and 0 or after and 1 or 2 end

local function plaza(grid, x, y)
  local column = side(isPaving(grid, x - 1, y), isPaving(grid, x + 1, y))
  local row = side(isPaving(grid, x, y - 1), isPaving(grid, x, y + 1))
  return PLAZA + column - 1 + (row - 1) * ACROSS
end

local function shade(grid, x, y)
  local function on(dx, dy) return grid:ground(x + dx, y + dy) == "shade" end
  return SHADE + side(on(-1, 0), on(1, 0)) + side(on(0, -1), on(0, 1)) * ACROSS
end

-- By the sides it goes on to, from "left" to "down".
local RAILS = { ["0101"] = 0x318, ["1001"] = 0x31A, ["0110"] = 0x328, ["1010"] = 0x32A, ["1100"] = 0x329,
  ["0100"] = 0x31B, ["1000"] = 0x31C }
local WEST, EAST = 0x320, 0x322 -- those that go down, by the side the grass is on

local function railing(grid, x, y)
  local key = ""
  for _, way in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do
    key = key .. (grid:ground(x + way[1], y + way[2]) == "railing" and "1" or "0")
  end
  return RAILS[key] or isCity(grid, x - 1, y) and EAST or WEST
end

local function isByTheSea(grid, x, y)
  return grid:ground(x - 1, y) == "sea" or grid:ground(x + 1, y) == "sea" or grid:ground(x, y - 1) == "sea"
    or grid:ground(x, y + 1) == "sea"
end

local KINDS = { plaza = plaza, shade = shade, railing = railing }

function CityBlocks.at(grid, x, y)
  local ground = grid:ground(x, y)
  local kind = KINDS[ground]
  if not kind then return nil end
  return (ground == "railing" and isByTheSea(grid, x, y) and STONES or SAFFRON) + kind(grid, x, y)
end

return CityBlocks
