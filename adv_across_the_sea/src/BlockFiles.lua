-- A painted map of ours as the files the engine reads a tileset from:
-- palettes.bin, mids.idx (under the people), mids_over.idx (over them),
-- anim_manifest.lua and anim_sea.idx.
local folder = (...):gsub("[^.]+$", "")
local GroundPainter = require(folder .. "GroundPainter")
local MapBlocks = require(folder .. "MapBlocks")
local MapGrid = require(folder .. "MapGrid")
local MapPainter = require(folder .. "MapPainter")
local Picture = require(folder .. "Picture")

local BlockFiles = {}
BlockFiles.__index = BlockFiles

local CELL, ACROSS = 16, 16 -- blocks side by side in a sheet
local LAYERED = 2 -- native_pack.lua, FLAG_LAYERED
local PERIOD = 16 -- game frames a picture of the sea is seen

-- The engine's sixteen palettes of sixteen, the first colour of each unused.
local PALETTES, COLORS = 16, 15

function BlockFiles.new(id)
  return setmetatable({ id = id, indices = {}, palettes = {}, used = 0 }, BlockFiles)
end

function BlockFiles:index(color)
  if not color then return 0 end
  local index = self.indices[color]
  if not index then
    local palette, place = math.floor(self.used / COLORS), self.used % COLORS + 1
    assert(palette < PALETTES, self.id .. " has too many colours")
    self.palettes[palette] = self.palettes[palette] or {}
    self.palettes[palette][place] = color
    index = palette * 16 + place
    self.indices[color], self.used = index, self.used + 1
  end
  return index
end

-- One cell of a picture by its pixels, `colorAt(x, y)`, as 256 bytes.
function BlockFiles:block(cellX, cellY, colorAt)
  local rows, row = {}, {}
  for y = 0, CELL - 1 do
    for x = 0, CELL - 1 do row[x + 1] = self:index(colorAt(cellX * CELL + x, cellY * CELL + y)) end
    rows[y + 1] = string.char(unpack(row, 1, CELL))
  end
  return table.concat(rows)
end

local EMPTY = ("\0"):rep(CELL * CELL)

local function u16(value) return string.char(value % 256, math.floor(value / 256)) end

-- native_pack.lua, encodeIdx.
local function sheet(blocks, count)
  local out = { "SVMI", string.char(1, LAYERED), u16(count), u16(ACROSS), u16(math.ceil(count / ACROSS)) }
  for block = 0, count - 1 do out[#out + 1] = u16(block) end
  for block = 0, count - 1 do out[#out + 1] = blocks[block] or EMPTY end
  return table.concat(out)
end

local function layerOf(painter, name)
  local layer, width = painter[name], painter.width
  return function(x, y) return layer[y * width + x] end
end

-- Writes one layer of `painter`'s cells to `into`; `blockAt(x, y)` numbers them.
function BlockFiles:addLayer(into, painter, name, blockAt)
  local colorAt = layerOf(painter, name)
  for y = 0, painter.grid.height - 1 do
    for x = 0, painter.grid.width - 1 do
      local block = blockAt(x, y)
      if block then into[block] = self:block(x, y, colorAt) end
    end
  end
end

-- What is seen past the edges: a map of nothing but the place's border, from
-- which the first cells are taken.
local function borderPainter(place, things, pictures)
  local row = place.border:rep(MapBlocks.BORDER)
  local grid = MapGrid.new({ id = place.id, grid = table.concat({ row, row, row, row }, "\n") })
  return MapPainter.new(grid, things, pictures):paint()
end

function BlockFiles:addBorder(layers, blocks, painter)
  local function blockAt(x, y) return y < MapBlocks.BORDER and blocks:borderBlock(x, y) end
  for name, into in pairs(layers) do self:addLayer(into, painter, name, blockAt) end
end

-- What a cell of the sea shows; what stands on it stays still.
local function seaCell(cell, painter)
  if cell.open then return function(x, y, frame) return GroundPainter.sea(x, y, frame, CELL) end end
  local paint, stood, under, width = painter.ground:cell(cell.x, cell.y), painter.stood, painter.under, painter.width
  return function(x, y, frame)
    local spot = y * width + x
    return paint(x, y, frame), stood[spot] and under[spot]
  end
end

-- The sea's pictures, one after the other, each with all its blocks.
function BlockFiles:sea(list, painter)
  local out, cells = {}, {}
  for i, cell in ipairs(list) do cells[i] = seaCell(cell, painter) end
  for frame = 0, GroundPainter.FRAMES - 1 do
    for i, cell in ipairs(list) do
      out[#out + 1] = self:block(cell.x, cell.y, function(x, y)
        local rgb, still = cells[i](x, y, frame)
        return still or Picture.color(rgb)
      end)
    end
  end
  return table.concat(out)
end

local MANIFEST = [[return { anim_version = 1, family = "rse",
  counters = { primary = { max = %d }, secondary = { max = 0 } },
  banks = { { name = "sea", kind = "tiles", fn = "mod", counter = "primary", period = %d, phase = 0,
    frames = %d, file = "anim_sea.idx", mids = { %s }, overMids = {} } } }]]

local function manifest(list)
  local frames, ids = GroundPainter.FRAMES, {}
  for i, cell in ipairs(list) do ids[i] = cell.block end
  return MANIFEST:format(PERIOD * frames, PERIOD, frames, table.concat(ids, ","))
end

-- native_pack.lua, encodePalettes.
function BlockFiles:paletteFile()
  local out = { "SVMP", string.char(1, 6, 13, 0) }
  for palette = 0, PALETTES - 1 do
    for place = 0, COLORS do out[#out + 1] = u16((self.palettes[palette] or {})[place] or 0) end
  end
  return table.concat(out)
end

-- All of them by name.  `blocks` is the map's src/MapBlocks.lua.
function BlockFiles.of(blocks, things, pictures)
  local grid = blocks.grid
  local self = BlockFiles.new(grid.place.id)
  local painter = MapPainter.new(grid, things, pictures):paint()
  local layers = { under = {}, over = {} }
  for name, into in pairs(layers) do
    self:addLayer(into, painter, name, function(x, y) return blocks:at(x, y) end)
  end
  self:addBorder(layers, blocks, borderPainter(grid.place, things, pictures))
  local sea = blocks:sea()
  local moving = self:sea(sea, painter)
  for i, cell in ipairs(sea) do layers.under[cell.block] = moving:sub((i - 1) * 256 + 1, i * 256) end
  local count = blocks:count()
  return {
    ["mids.idx"] = sheet(layers.under, count), ["mids_over.idx"] = sheet(layers.over, count),
    ["anim_sea.idx"] = moving, ["anim_manifest.lua"] = manifest(sea), ["palettes.bin"] = self:paletteFile(),
  }
end

return BlockFiles
