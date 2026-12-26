-- More blocks for a set of tiles of the region across the sea, after those it
-- has: a picture of ours, cut in cells, over one of its own blocks.  The
-- player's import is not touched: only what is read from it.  The files are
-- those of src/BlockFiles.lua and native_pack.lua.
local folder = (...):gsub("[^.]+$", "")
local BlockFiles = require(folder .. "BlockFiles")

local AddedBlocks = {}
AddedBlocks.__index = AddedBlocks

local CELL, SIZE = 16, 256
local HEADER, COUNT, PALETTES = 12, 7, 8 -- bytes before the list, where its length is, bytes before the colours
local FREE, LAST, COLORS = 13, 15, 15 -- the palettes no map uses

local function u16(blob, at) return blob:byte(at) + blob:byte(at + 1) * 256 end
local function bytes(value) return string.char(value % 256, math.floor(value / 256)) end

-- `picture`: src/Picture.lua; `ground`: the block it stands on; `first`: the
-- number of the first new one.  They go from left to right, and then down.
-- `tall`: how many of its rows, from the top, are over the people.
function AddedBlocks.new(picture, ground, first, tall)
  local self = setmetatable({ picture = picture, ground = ground, first = first, tall = tall or 0, indices = {},
    colors = {} }, AddedBlocks)
  self.across, self.down = picture.width / CELL, picture.height / CELL
  for at = 0, picture.width * picture.height - 1 do self:index(picture.pixels[at]) end
  return self
end

function AddedBlocks:number(column, row) return self.first + row * self.across + column end

-- What a colour is called in the files: its palette and its place there.
function AddedBlocks:index(color)
  if not color then return nil end
  if not self.indices[color] then
    local used = #self.colors
    local palette = FREE + math.floor(used / COLORS)
    assert(palette <= LAST, "too many colours for a set of tiles")
    self.indices[color], self.colors[used + 1] = palette * 16 + used % COLORS + 1, color
  end
  return self.indices[color]
end

-- A cell of the picture over `under`, the 256 bytes of a block.
function AddedBlocks:cell(column, row, under)
  local out = {}
  for at = 0, SIZE - 1 do
    local x, y = column * CELL + at % CELL, row * CELL + math.floor(at / CELL)
    out[at + 1] = self:index(self.picture.pixels[y * self.picture.width + x]) or under:byte(at + 1)
  end
  return string.char(unpack(out))
end

local function blockOf(sheet, number)
  local count = u16(sheet, COUNT)
  for slot = 0, count - 1 do
    if u16(sheet, HEADER + slot * 2 + 1) == number then
      local at = HEADER + count * 2 + slot * SIZE
      return sheet:sub(at + 1, at + SIZE)
    end
  end
end

local NOTHING = ("\0"):rep(SIZE)

-- What goes in one of the three sheets, for a cell.
function AddedBlocks:drawn(name, column, row, sheet)
  local over = row < self.tall
  if name == "mids.idx" then
    local ground = assert(blockOf(sheet, self.ground), "no block " .. self.ground)
    return over and ground or self:cell(column, row, ground)
  end
  return name == "mids_over.idx" and over and self:cell(column, row, NOTHING) or NOTHING
end

-- One of the sheets with the new blocks after its own.
function AddedBlocks:sheet(name, sheet)
  local count, more = u16(sheet, COUNT), self.across * self.down
  local ids, drawn = {}, {}
  for number = 0, more - 1 do
    ids[number + 1] = bytes(self.first + number)
    drawn[number + 1] = self:drawn(name, number % self.across, math.floor(number / self.across), sheet)
  end
  local list = HEADER + count * 2
  return sheet:sub(1, COUNT - 1) .. bytes(count + more) .. bytes(BlockFiles.ACROSS)
    .. bytes(math.ceil((count + more) / BlockFiles.ACROSS)) .. sheet:sub(HEADER + 1, list) .. table.concat(ids)
    .. sheet:sub(list + 1) .. table.concat(drawn)
end

function AddedBlocks:palettes(file)
  local out = file
  for place, color in ipairs(self.colors) do
    local palette, inside = FREE + math.floor((place - 1) / COLORS), (place - 1) % COLORS + 1
    local at = PALETTES + (palette * 16 + inside) * 2
    out = out:sub(1, at) .. bytes(color) .. out:sub(at + 3)
  end
  return out
end

local SHEETS = { ["mids.idx"] = true, ["mids_mid.idx"] = true, ["mids_over.idx"] = true }

-- `cache` reads the files of the set in `path` with the new blocks in them.
function AddedBlocks:install(cache, path)
  local read, kept = cache.read, {}
  function cache.read(this, rel)
    local file = read(this, rel)
    local start, last = rel:find(path, 1, true)
    local name = file and start and rel:sub(last + 1)
    if not (name and (SHEETS[name] or name == "palettes.bin")) then return file end
    kept[name] = kept[name] or (SHEETS[name] and self:sheet(name, file) or self:palettes(file))
    return kept[name]
  end
end

return AddedBlocks
