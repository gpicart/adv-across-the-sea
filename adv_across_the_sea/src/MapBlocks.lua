-- The blocks of a map of ours, by number: one for each block of Kanto's
-- towns it uses and what it does there, and one for each cell that a picture is
-- seen on.  What a map is and does is known from this before anything of it is
-- painted.
--
--   list  by number: { ground = <Kanto's block>, behavior, cell, side }.  `side`
--         is a block of which only the building goes on the ground, and `cell` is
--         { x, y, things, tip } where there are pictures: `tip` is the block
--         whose tree is before them, and a thing is
--         { name, x, y, kind = <its row in src/MapThings.lua> }
--
-- Block 0 is left empty.
local folder = (...):gsub("[^.]+$", "")
local BlockPainter = require(folder .. "BlockPainter")
local GroundBlocks = require(folder .. "GroundBlocks")
local MapGrid = require(folder .. "MapGrid")
local TreeTips = require(folder .. "TreeTips")
local WoodsAround = require(folder .. "WoodsAround")

local MapBlocks = {}
MapBlocks.__index = MapBlocks

local BORDER = 2 -- cells of what is seen past the edges, each way

function MapBlocks.new(grid, things)
  local self = setmetatable({
    grid = grid, solids = grid:solids(things), list = {}, plain = {}, numbers = {}, tiles = {}, feet = {},
    tops = {}, sides = {}, pictured = {},
  }, MapBlocks)
  for _, row in ipairs(grid.place.things or {}) do self:place(row, things[row[1]]) end
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do self.numbers[#self.numbers + 1] = self:number(x, y) end
  end
  self.border, self.borderWidth, self.borderHeight = self:borderOf(grid.place), BORDER, BORDER
  if grid.place.woods or grid.place.past then self:addAround() end
  self.gates = self:gatesOf(grid.place)
  return self
end

-- What is there only `later`, once its flag is set, as src/RoomGates.lua has
-- those of a room: until then its cells are nothing but ground, and walked.
function MapBlocks:gatesOf(place)
  local out = {}
  for i, row in ipairs(place.later or {}) do
    local cells = {}
    for at, cell in ipairs(row[2]) do
      local x, y = cell[1], cell[2]
      cells[at] = { x, y, bridge = true, open = self.numbers[self:key(x, y) + 1],
        shut = self:plainNumber(GroundBlocks.at(self.grid, x, y), self.grid:cell(x, y, {}).behavior) }
    end
    out[i] = { row[1], cells = cells }
  end
  return out
end

function MapBlocks:key(x, y) return y * self.grid.width + x end

-- Whether only what stands in a column of a thing is seen there, on the ground
-- of its cell: always, or where a path goes on past that end of it.
function MapBlocks:isOnGround(key, kind, column)
  if kind.onGround and kind.onGround[column] then return true end
  local way, width = kind.ends and kind.ends[column], self.grid.width
  return way ~= nil and self.grid:ground(key % width + way, math.floor(key / width)) == "path"
end

-- Notes what of a thing is on a cell: that in one of its columns and lines,
-- from 1, of `high`.
function MapBlocks:put(key, thing, column, line, high)
  local kind = thing.kind
  self.feet[key] = self.feet[key] or line == high and kind.cells[2] > 0
  self.tops[key] = line <= high - kind.cells[2]
  if kind.blocks and self:isOnGround(key, kind, column) then
    self.sides[key] = kind.blocks[line][column] or nil
  elseif kind.blocks then
    self.tiles[key] = kind.blocks[line][column]
  else
    self.pictured[key] = self.pictured[key] or {}
    table.insert(self.pictured[key], thing)
  end
end

-- Notes on which cells a thing is seen.
function MapBlocks:place(row, kind)
  local left, foot = row[2], row[3]
  local high = kind.blocks and #kind.blocks or kind.high
  local thing = { name = row[1], x = left, y = foot, kind = kind }
  for line = 1, high do
    for column = 1, kind.cells[1] do
      if not kind.seen or kind.seen(column - 1, line - 1) then
        self:put(self:key(left + column - 1, foot - high + line), thing, column, line, high)
      end
    end
  end
end

-- What a cell does: { coll, elev, behavior }.
function MapBlocks:cell(x, y) return self.grid:cell(x, y, self.solids) end

function MapBlocks:add(block)
  self.list[#self.list + 1] = block
  return #self.list
end

-- The number of a block that is only ground: one for each thing it does, as the
-- floor of a cave does nothing but at its way out.
function MapBlocks:plainNumber(ground, behavior, side)
  local key = ground .. ":" .. behavior .. ":" .. (side or "")
  self.plain[key] = self.plain[key] or self:add({ ground = ground, behavior = behavior, side = side })
  return self.plain[key]
end

-- Whether some of these pictures lies on the ground: a building of Kanto's
-- blocks goes over it then, without its own ground.
local function lies(things)
  for _, thing in ipairs(things) do
    if thing.kind.flat then return true end
  end
  return false
end

function MapBlocks:number(x, y)
  local key = self:key(x, y)
  local ground = self:groundAt(x, y, key)
  local behavior, things = self:cell(x, y).behavior, self.pictured[key]
  if not things then
    return self:plainNumber(ground, behavior, self.sides[key] or GroundBlocks.ledgeAt(self.grid, x, y))
  end
  local _, tip = TreeTips.split(GroundBlocks.withTip(self.grid, x, y, 0))
  local side = self.tiles[key]
  if side and lies(things) then
    return self:add({ ground = GroundBlocks.at(self.grid, x, y), behavior = behavior, side = side,
      cell = { x = x, y = y, things = things, tip = self.feet[key] and tip or nil } })
  end
  return self:add({ ground = ground, behavior = behavior,
    cell = { x = x, y = y, things = things, tip = self.feet[key] and tip or nil } })
end

-- A thing hides the ground, but not the tips of the trees before it, nor what
-- is behind the top of its roof.
function MapBlocks:groundAt(x, y, key)
  local tile = self.tiles[key]
  if not tile or self.tops[key] then return TreeTips.roof(GroundBlocks.at(self.grid, x, y), tile) end
  return self.feet[key] and GroundBlocks.withTip(self.grid, x, y, tile) or tile
end

-- Whether a cell of the pattern around a place with `past` is never seen: it is
-- the place's own, or of the map next to it.
local function isHidden(grid, x, y)
  if not grid.place.past then return false end
  local isInside = x >= 0 and y >= 0 and x < grid.width and y < grid.height
  return isInside or grid.edges ~= nil and grid.edges:nearLetter(x, y) ~= nil
end

-- What is seen past the edges of a place that has its own for each cell: one
-- among trees, or with `past` (src/MapEdges.lua).
function MapBlocks:addAround()
  local grid, border, out = self.grid.around or self.grid, self.border, {}
  local pattern = WoodsAround.pattern(grid)
  for row = 0, pattern.height - 1 do
    for column = 0, pattern.width - 1 do
      local x, y = pattern.at(column, row)
      out[#out + 1] = isHidden(grid, x, y) and border[y % BORDER * BORDER + x % BORDER + 1]
        or self:plainNumber(GroundBlocks.at(grid, x, y), grid:cell(x, y, {}).behavior)
    end
  end
  self.border, self.borderWidth, self.borderHeight = out, pattern.width, pattern.height
end

-- And of any other, out of a map of nothing but the place's border.
function MapBlocks:borderOf(place)
  local row, out = place.border:rep(BORDER), {}
  local grid = MapGrid.new({ id = place.id, cold = place.cold, grid = table.concat({ row, row }, "\n") })
  for y = 0, BORDER - 1 do
    for x = 0, BORDER - 1 do
      out[#out + 1] = self:plainNumber(GroundBlocks.at(grid, x, y), grid:cell(x, y, {}).behavior)
    end
  end
  return out
end

-- As the engine keeps a map's blocks once read (native_pack.lua,
-- decodeMidLayout).
function MapBlocks:layout()
  local grid, cells = self.grid, {}
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      local cell = self:cell(x, y)
      cells[#cells + 1] = { mid = self.numbers[#cells + 1], coll = cell.coll, elev = cell.elev }
    end
  end
  return {
    width = grid.width, height = grid.height, trueWidth = grid.width, trueHeight = grid.height,
    borderWidth = self.borderWidth, borderHeight = self.borderHeight, borderMids = self.border, cells = cells,
  }
end

-- What each block does when stepped on.
function MapBlocks:behaviors()
  local out = { [0] = 0 }
  for id, block in ipairs(self.list) do out[id] = block.behavior end
  return out
end

-- Who paints them; `pictures(name)` gives the picture of one of
-- src/MapThings.lua.
function MapBlocks:painter(tiles, pictures) return BlockPainter.new(self, tiles, pictures) end

return MapBlocks
