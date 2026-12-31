-- A painted map of ours as the files the engine reads a tileset from:
-- palettes.bin, mids.idx (under the people), mids_over.idx (over them),
-- mids_mid.idx (what of the first hides a reflection in the water),
-- anim_manifest.lua and an anim_<name>.idx for each kind of block that moves,
-- two of them for what is drawn by us and sways (src/RoomPainter.lua,
-- src/BlockPainter.lua).
local BlockFiles = {}
BlockFiles.__index = BlockFiles

local SIZE = 256 -- pixels of a block
BlockFiles.ACROSS = 16 -- blocks side by side in a sheet
local LAYERED = 2 -- native_pack.lua, FLAG_LAYERED
local PERIOD = 16 -- game frames a frame is seen, as in FireRed
local SWAY = 8 -- and each picture of what sways, or of a current

-- The engine's sixteen palettes of sixteen, the first colour of each unused.
local PALETTES, COLORS = 16, 15

function BlockFiles.new(id)
  return setmetatable({ id = id, indices = {}, palettes = {}, used = 0 }, BlockFiles)
end

local function apart(a, b)
  local red, green = a % 32 - b % 32, math.floor(a / 32) % 32 - math.floor(b / 32) % 32
  local blue = math.floor(a / 1024) - math.floor(b / 1024)
  return red * red + green * green + blue * blue
end

-- The number of the colour there is that is most like one.
function BlockFiles:nearest(color)
  local best, least
  for known, index in pairs(self.indices) do
    local far = apart(color, known)
    if not least or far < least or far == least and index < best then best, least = index, far end
  end
  return best
end

function BlockFiles:index(color)
  if not color then return 0 end
  local index = self.indices[color]
  if not index and self.settles and self.used == PALETTES * COLORS then
    index = self:nearest(color)
    self.indices[color] = index
  end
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

-- A block's colours by pixel, as 256 bytes.
function BlockFiles:block(colors)
  local out = {}
  for at = 0, SIZE - 1 do out[at + 1] = self:index(colors[at]) end
  return string.char(unpack(out))
end

local function u16(value) return string.char(value % 256, math.floor(value / 256)) end

-- native_pack.lua, encodeIdx.
local function sheet(blocks, count)
  local out = { "SVMI", string.char(1, LAYERED), u16(count), u16(BlockFiles.ACROSS),
    u16(math.ceil(count / BlockFiles.ACROSS)) }
  for block = 0, count - 1 do out[#out + 1] = u16(block) end
  for block = 0, count - 1 do out[#out + 1] = blocks[block] end
  return table.concat(out)
end

-- The blocks whose ground moves in one way, by number, and their file: every
-- frame with all of them, and what stands there on it.
function BlockFiles:moving(kind, blocks, tiles, painter)
  local ids, out = {}, {}
  for id, block in ipairs(blocks.list) do
    local isStill = not (block.cell and painter:sways(block, "under"))
    if isStill and tiles:motion(block.ground) == kind then ids[#ids + 1] = id end
  end
  local frames = #ids > 0 and tiles:frames(kind) or 0
  for frame = 0, frames - 1 do
    for _, id in ipairs(ids) do
      local block = blocks.list[id]
      local ground = tiles:frame(kind, block.ground, frame)
      out[#out + 1] = self:block(block.cell and painter:paint(block, 0, ground) or ground)
    end
  end
  return { kind = kind, ids = ids, frames = frames, file = table.concat(out),
    period = kind == "current" and SWAY or nil }
end

-- The same for what sways in a layer, "under" or "over" the people.
function BlockFiles:swaying(blocks, painter, layer)
  local ids, out, frames = {}, {}, painter:frames()
  for id, block in ipairs(blocks.list) do
    if frames > 0 and painter:sways(block, layer) then ids[#ids + 1] = id end
  end
  for frame = 0, frames - 1 do
    for _, id in ipairs(ids) do
      local under, over = painter:paint(blocks.list[id], frame)
      out[#out + 1] = self:block(layer == "over" and over or under)
    end
  end
  return { kind = "sway_" .. layer, ids = ids, frames = frames, file = table.concat(out), over = layer == "over",
    period = SWAY }
end

local MANIFEST = [[return { anim_version = 1, family = "rse",
  counters = { primary = { max = %d }, secondary = { max = 0 } }, banks = { %s } }]]
local BANK = [[{ name = %q, kind = "tiles", fn = "mod", counter = "primary", period = %d, phase = 0,
    frames = %d, file = "anim_%s.idx", mids = { %s }, overMids = {} }]]
local OVER = [[{ name = %q, kind = "tiles", fn = "mod", counter = "primary", period = %d, phase = 0,
    frames = %d, overFile = "anim_%s.idx", overMids = { %s }, mids = {} }]]

-- `rows`: what `moving` and `swaying` give.  The clock starts again when all
-- are back at their first frame.
local function manifest(rows)
  local banks, turn = {}, PERIOD
  for _, row in ipairs(rows) do
    if row.frames > 0 then
      local bank = row.over and OVER or BANK
      banks[#banks + 1] = bank:format(row.kind, row.period or PERIOD, row.frames, row.kind, table.concat(row.ids, ","))
      turn = turn * row.frames
    end
  end
  return MANIFEST:format(turn, table.concat(banks, ", "))
end

-- native_pack.lua, encodePalettes.
function BlockFiles:paletteFile()
  local out = { "SVMP", string.char(1, 6, 13, 0) }
  for palette = 0, PALETTES - 1 do
    for place = 0, COLORS do out[#out + 1] = u16((self.palettes[palette] or {})[place] or 0) end
  end
  return table.concat(out)
end

-- All of them by name.  `blocks` is the map's src/MapBlocks.lua or
-- src/RoomBlocks.lua, `tiles`
-- src/HostTiles.lua, and `pictures(name, frame)` draws one of src/MapThings.lua.
function BlockFiles.of(blocks, tiles, pictures)
  local self = BlockFiles.new(blocks.grid.place.id)
  local painter = blocks:painter(tiles, pictures)
  self.settles = painter.settles -- when there is no room for more colours, takes what is like them
  local empty = self:block({})
  local under, over, middle = { [0] = empty }, { [0] = empty }, { [0] = empty }
  for id, block in ipairs(blocks.list) do
    local low, high = painter:paint(block)
    under[id], over[id] = self:block(low), self:block(high)
    middle[id] = painter.cover and self:block(painter:cover(block, low)) or empty
  end
  local files, rows = {}, {}
  for i, kind in ipairs(tiles.MOVING) do
    rows[i] = self:moving(kind, blocks, tiles, painter)
  end
  rows[#rows + 1] = self:swaying(blocks, painter, "under")
  rows[#rows + 1] = self:swaying(blocks, painter, "over")
  for _, row in ipairs(rows) do files["anim_" .. row.kind .. ".idx"] = row.file end
  files["mids.idx"], files["mids_over.idx"] = sheet(under, #blocks.list + 1), sheet(over, #blocks.list + 1)
  files["mids_mid.idx"] = sheet(middle, #blocks.list + 1)
  files["anim_manifest.lua"], files["palettes.bin"] = manifest(rows), self:paletteFile()
  return files
end

return BlockFiles
