-- Where two maps of Johto meet, each is seen from the other one, with the
-- other's border around.  No cell seen so may have been drawn for something
-- else beside it: a tree's tip with rock below, a cliff cut by the sea.
-- `past` (src/MapEdges.lua) puts right those this test finds.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapGrid, MapBlocks, MapEdges = Kit.module("MapGrid"), Kit.module("MapBlocks"), Kit.module("MapEdges")
local GroundBlocks, MapThings = Kit.module("GroundBlocks"), Kit.module("MapThings")
local Johto = Kit.module("Johto")
local ACROSS, DOWN, SOLID = 8, 6, 0x07 -- what the screen shows each way from the player
local DEEP = 3 -- cells from its edge that what is past it may change

local places, grids = {}, {}
for _, place in ipairs(Johto.places) do
  if place.grid and not place.room then places[place.id] = place end
end
for id, place in pairs(places) do grids[id] = MapGrid.new(place, places) end

local WHERE = {
  north = function(offset, _, other) return offset, -other.height end,
  south = function(offset, own) return offset, own.height end,
  west = function(offset, _, other) return -other.width, offset end,
  east = function(offset, own) return own.width, offset end,
}

-- The map and those next to it: { x, y, grid, id }.
local function together(id)
  local own = grids[id]
  local out = { { x = 0, y = 0, grid = own, id = id } }
  for _, row in ipairs(places[id].connections or {}) do
    local other = grids[row.map]
    if other then
      local x, y = WHERE[row.dir](row.offset, own, other)
      out[#out + 1] = { x = x, y = y, grid = other, id = row.map }
    end
  end
  return out
end

-- The cells on the screen from wherever one stands in a map.
local function seenFrom(grid)
  local solids, seen = grid:solids(MapThings), {}
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      if grid:cell(x, y, solids).coll ~= SOLID then
        for dy = -DOWN, DOWN do
          for dx = -ACROSS, ACROSS do seen[x + dx .. "," .. y + dy] = true end
        end
      end
    end
  end
  return seen
end

-- The letter of a cell of a map, also if it was painted since.
local function letterIn(grid, x, y)
  if grid.rows then return grid:letter(x, y) end
  local at = y * grid.width + x + 1
  return (grid.place.grid:gsub("%s+", "")):sub(at, at)
end

-- What is around the map `at` as seen from the first of `maps`.
local function edgesSeen(maps, at)
  local first = maps[1].grid
  local edges = first.edges or first.around and first.around.edges
    or MapEdges.new(places[maps[1].id], first.width, first.height, places)
  return { letter = function(_, x, y)
    x, y = x + at.x, y + at.y
    for _, map in ipairs(maps) do
      local grid, column, row = map.grid, x - map.x, y - map.y
      local isIn = column >= 0 and row >= 0 and column < grid.width and row < grid.height
      if isIn then return letterIn(grid, column, row) end
    end
    return MapEdges.letter(edges, x, y)
  end }
end

local function isByEdge(grid, x, y)
  return x < DEEP or y < DEEP or x >= grid.width - DEEP or y >= grid.height - DEEP
end

-- The cells of the map `at` that are drawn for something else around it.
local function wrong(maps, at, seen)
  local grid, own, out = at.grid, at.grid.edges, {}
  if not own then return out end -- a painted one is as it was painted
  local others = edgesSeen(maps, at)
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      if isByEdge(grid, x, y) and seen[x + at.x .. "," .. y + at.y] then
        local block = GroundBlocks.at(grid, x, y)
        grid.edges = others
        if GroundBlocks.at(grid, x, y) ~= block then out[#out + 1] = x .. "," .. y end
        grid.edges = own
      end
    end
  end
  return out
end

local function checkSeams()
  for id in pairs(places) do
    local maps, seen = together(id), seenFrom(grids[id])
    for _, at in ipairs(maps) do
      t.equal(table.concat(wrong(maps, at, seen), " "), "", at.id .. " has no cut cell as seen from " .. id)
    end
  end
end

-- What the engine repeats around a place with `past` has each cell of it.
local function checkPattern(id)
  local grid = grids[id]
  local blocks = MapBlocks.new(grid, MapThings)
  local layout, around = blocks:layout(), grid.around or grid
  t.check(layout.borderWidth < 256 and layout.borderHeight < 256, id .. ": the engine keeps each size in a byte")
  local odd = {}
  for y = -DOWN, grid.height + DOWN - 1 do
    for x = -ACROSS, grid.width + ACROSS - 1 do
      local isIn = x >= 0 and y >= 0 and x < grid.width and y < grid.height
      local at = y % layout.borderHeight * layout.borderWidth + x % layout.borderWidth + 1
      local ground = blocks.list[layout.borderMids[at]].ground
      if not isIn and not around.edges:nearLetter(x, y) and ground ~= GroundBlocks.at(around, x, y) then
        odd[#odd + 1] = x .. "," .. y
      end
    end
  end
  t.equal(table.concat(odd, " "), "", id .. ": the engine finds what is past each edge")
end

checkSeams()
for id, place in pairs(places) do
  if place.past then checkPattern(id) end
end
t.equal(grids.JO_ROUTE_42:letter(60, 22), "^", "the mountain of MAHOGANY goes on below ROUTE 42")
t.equal(grids.JO_ROUTE_42:letter(57, 22), "t", "and the woods beside it")
t.finish()
