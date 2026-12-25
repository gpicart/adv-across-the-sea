-- A map written with letters, a cell each:
--
--   ,  grass            .  a path          s  sand           ~  the sea
--   w  :  the sea and a path where nobody goes: what is seen past the edges
--   t  trees, four letters a tree          b  a bush         =  a pier
--   f  g  h  flowers, red, yellow and white
--
-- A place (src/Place*.lua) is { id, name, song, border, grid, things }.
-- `border` is the letter of what is seen past its edges, and a thing is
-- { "<name in src/MapThings.lua>", x, y }: the cell its lower left corner
-- stands on, counted from 0.
local MapGrid = {}
MapGrid.__index = MapGrid

-- The engine's own numbers for what a cell does (CollPermissions.lua) and for
-- what is walked on (pokeemerald/include/constants/metatile_behaviors.h).
local WALK, SOLID, SURF = 0x00, 0x07, 0x29
local PLAIN, SEA, BEACH = 0, 21, 33

local KINDS = {
  [","] = { ground = "grass" },
  ["."] = { ground = "path" },
  s = { ground = "sand", behavior = BEACH },
  ["~"] = { ground = "sea", behavior = SEA, coll = SURF, elev = 1 },
  [":"] = { ground = "path", coll = SOLID },
  w = { ground = "sea", behavior = SEA, coll = SOLID, elev = 1 },
  t = { ground = "grass", coll = SOLID },
  b = { ground = "grass", coll = SOLID },
  ["="] = { ground = "pier" },
  f = { ground = "grass" }, g = { ground = "grass" }, h = { ground = "grass" },
}

local LAND = 3 -- the height people walk at
local BIGGEST = 4000 -- blocks: the engine reads no more than 4096 of a map

local function rowsOf(text)
  local rows = {}
  for row in text:gmatch("%S+") do rows[#rows + 1] = row end
  return rows
end

local function check(place, rows)
  local width = #rows[1]
  assert(width * #rows <= BIGGEST, place.id .. " is too big")
  for y, row in ipairs(rows) do
    assert(#row == width, ("%s: row %d is %d letters long, not %d"):format(place.id, y - 1, #row, width))
    local odd = row:gsub(".", function(letter) return KINDS[letter] and "" or letter end)
    assert(odd == "", ("%s: row %d has '%s', which means nothing"):format(place.id, y - 1, odd))
  end
  return width
end

function MapGrid.new(place)
  local rows = rowsOf(place.grid)
  return setmetatable({ place = place, rows = rows, width = check(place, rows), height = #rows }, MapGrid)
end

-- The letter of a cell; past the edges, that of the nearest one.
function MapGrid:letter(x, y)
  x = math.max(0, math.min(self.width - 1, x))
  y = math.max(0, math.min(self.height - 1, y))
  return self.rows[y + 1]:sub(x + 1, x + 1)
end

function MapGrid:ground(x, y) return KINDS[self:letter(x, y)].ground end

-- Is it the sea on every side, so that it looks like any other piece of it?
function MapGrid:isOpenSea(x, y)
  for dy = -1, 1 do
    for dx = -1, 1 do
      if self:ground(x + dx, y + dy) ~= "sea" then return false end
    end
  end
  return true
end

-- The cells a thing stands on, which nobody walks over.  `things` is
-- src/MapThings.lua.
function MapGrid:solids(things)
  local out = {}
  for _, row in ipairs(self.place.things or {}) do
    local thing = assert(things[row[1]], row[1])
    for y = row[3] - thing.cells[2] + 1, row[3] do
      for x = row[2], row[2] + thing.cells[1] - 1 do out[y * self.width + x] = true end
    end
  end
  return out
end

-- What a cell does: { coll, elev, behavior }.
function MapGrid:cell(x, y, solids)
  local kind = KINDS[self:letter(x, y)]
  local coll = solids[y * self.width + x] and SOLID or kind.coll or WALK
  return { coll = coll, elev = kind.elev or LAND, behavior = kind.behavior or PLAIN }
end

return MapGrid
