-- The tiles Johto's ground is made of: those of Kanto's towns, read from the
-- player's own import.  Nothing of them is kept in this mod.
--
-- Colours are the numbers of src/Picture.lua.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local HostTiles = {}
HostTiles.__index = HostTiles

HostTiles.PAIR = "pallet_outdoor"
-- What moves, as FireRed counts it (tileset_anim.lua): each of its files has
-- all its blocks in a frame, and then again in the next.
HostTiles.MOVING = { "water", "flower" }

local NATIVE = "native/"
local SIZE = 256 -- pixels of a block
local HEADER = 12 -- bytes of a sheet of blocks before its numbers

-- `import`: src/RegionImport.lua, Kanto's.  `decodePalettes`: native_pack.lua.
function HostTiles.new(import, decodePalettes)
  return setmetatable({ import = import, decodePalettes = decodePalettes, kept = {} }, HostTiles)
end

local function word(blob, at) return blob:byte(at) + blob:byte(at + 1) * 256 end

-- One layer of the blocks: colour numbers by block and pixel, 0 for none.
local function sheet(blob)
  if not blob then return function() return 0 end end
  local count, slots = word(blob, 7), {}
  for i = 0, count - 1 do slots[word(blob, HEADER + 1 + i * 2)] = i end
  local start = HEADER + count * 2 + 1
  return function(block, at) return slots[block] and blob:byte(start + slots[block] * SIZE + at) or 0 end
end

function HostTiles:file(name)
  return self.import:read(self.import.ROOT .. NATIVE .. HostTiles.PAIR .. "/" .. name)
end

local function moving(rows)
  local out = {}
  for _, kind in ipairs(HostTiles.MOVING) do
    local row = { frames = rows[kind].frames, slots = {}, count = #rows[kind].mids }
    for i, block in ipairs(rows[kind].mids) do row.slots[block] = i - 1 end
    out[kind] = row
  end
  return out
end

function HostTiles:load()
  if self.layers then return end
  local blob = self:file("mids.idx")
  if not blob then error("Kanto's import has no " .. HostTiles.PAIR .. ": import it again", 0) end
  self.layers = {
    -- The upper one first.
    under = { sheet(self:file("mids_mid.idx")), sheet(blob) }, over = { sheet(self:file("mids_over.idx")) },
  }
  self.colors = assert(self.decodePalettes(self:file("palettes.bin")))
  self.moving = moving(assert(load(self:file("anim_manifest.lua"), "@anim_manifest.lua", "t", {}))())
end

local function colorAt(self, layers, block, at)
  for _, layer in ipairs(layers) do
    local index = layer(block, at)
    if index ~= 0 then return self.colors[math.floor(index / 16)][index % 16] end
  end
end

-- A block of one layer, "under" the people or "over" them: its colours by
-- pixel, from 0 to 255, nil where it is see-through.
function HostTiles:block(block, name)
  self:load()
  local key = name .. block
  if not self.kept[key] then
    local out = {}
    for at = 0, SIZE - 1 do out[at] = colorAt(self, self.layers[name], block, at) end
    self.kept[key] = out
  end
  return self.kept[key]
end

-- How a block moves: "water", "flower", or nil.
function HostTiles:motion(block)
  self:load()
  for kind, row in pairs(self.moving) do
    if row.slots[block] then return kind end
  end
end

function HostTiles:frames(kind)
  self:load()
  return self.moving[kind].frames
end

-- A block that moves, as it is in a frame.
function HostTiles:frame(kind, block, frame)
  self:load()
  local row = self.moving[kind]
  row.file = row.file or self:file("anim_" .. kind .. ".rgba")
  local start, out = (frame * row.count + row.slots[block]) * SIZE * 4, {}
  for at = 0, SIZE - 1 do
    out[at] = Picture.color({ row.file:byte(start + at * 4 + 1, start + at * 4 + 3) })
  end
  return out
end

return HostTiles
