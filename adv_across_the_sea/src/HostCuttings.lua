-- Pieces of the player's own Emerald, cut out of one of its maps as it is
-- seen: a tree, a sign.  Nothing of them is kept in this mod.
local HostCuttings = {}
HostCuttings.__index = HostCuttings

local NATIVE = "data/generated/gba/native/"
local CELL, BLOCK = 16, 256
local HEADER = 12 -- bytes of a sheet of blocks before its numbers

-- `engine`: Dataset and NativePack.
function HostCuttings.new(engine)
  return setmetatable({ engine = engine, sheets = {}, layouts = {} }, HostCuttings)
end

local function word(blob, at) return blob:byte(at) + blob:byte(at + 1) * 256 end

-- One layer of a tileset's blocks: colour numbers by block and pixel.
local function sheet(blob)
  if not blob then return function() return 0 end end
  local count, slots = word(blob, 7), {}
  for i = 0, count - 1 do slots[word(blob, HEADER + 1 + i * 2)] = i end
  local start = HEADER + count * 2 + 1
  return function(block, at)
    return slots[block] and blob:byte(start + slots[block] * BLOCK + at) or 0
  end
end

function HostCuttings:tileset(pair)
  local known = self.sheets[pair]
  if known then return known end
  local cache = self.engine.Dataset.cache()
  local function file(name) return cache:read(NATIVE .. pair .. "/" .. name) end
  known = {
    -- The upper one first.
    layers = { sheet(file("mids_over.idx")), sheet(file("mids_mid.idx")), sheet(file("mids.idx")) },
    colors = assert(self.engine.NativePack.decodePalettes(file("palettes.bin"))),
  }
  self.sheets[pair] = known
  return known
end

function HostCuttings:layout(map)
  if not self.layouts[map.id] then
    local blob = self.engine.Dataset.cache():read(NATIVE .. "layouts/" .. map.id .. ".mid")
    self.layouts[map.id] = assert(self.engine.NativePack.decodeMidLayout(blob))
  end
  return self.layouts[map.id]
end

-- The colour seen at a pixel of a map, { id, pair }.
function HostCuttings:pixel(map, x, y)
  local layout, tileset = self:layout(map), self:tileset(map.pair)
  local block = layout.cells[math.floor(y / CELL) * layout.width + math.floor(x / CELL) + 1].mid
  local at, index = y % CELL * CELL + x % CELL, 0
  for _, layer in ipairs(tileset.layers) do
    index = layer(block, at)
    if index ~= 0 then break end
  end
  return tileset.colors[math.floor(index / 16)][index % 16]
end

-- A rectangle { x, y, width, height } of a map, in pixels.
function HostCuttings:piece(map, area)
  local pixels = {}
  for y = 0, area[4] - 1 do
    for x = 0, area[3] - 1 do pixels[y * area[3] + x] = self:pixel(map, area[1] + x, area[2] + y) end
  end
  return { width = area[3], height = area[4], pixels = pixels }
end

local function colorsOf(picture)
  local out = {}
  for _, color in pairs(picture.pixels) do out[color] = true end
  return out
end

-- Takes out of a picture what is around the thing on it: every pixel of the
-- colours of `ground` that is joined to the edge.
function HostCuttings.cutOut(picture, ground)
  local colors, width, height = colorsOf(ground), picture.width, picture.height
  local todo = {}
  local function visit(x, y)
    if x < 0 or y < 0 or x >= width or y >= height then return end
    local at = y * width + x
    if colors[picture.pixels[at]] then
      picture.pixels[at] = nil
      todo[#todo + 1] = at
    end
  end
  for x = 0, width - 1 do visit(x, 0); visit(x, height - 1) end
  for y = 0, height - 1 do visit(0, y); visit(width - 1, y) end
  while #todo > 0 do
    local at = table.remove(todo)
    local x, y = at % width, math.floor(at / width)
    visit(x + 1, y); visit(x - 1, y); visit(x, y + 1); visit(x, y - 1)
  end
  return picture
end

return HostCuttings
