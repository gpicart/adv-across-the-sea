-- One set of tiles of the player's own import: its blocks in three layers,
-- "bottom", "middle" (what stands on the floor, under the people) and "top"
-- (over them), as colours of src/Picture.lua.
local HostSheet = {}
HostSheet.__index = HostSheet

local NATIVE = "native/"
local SIZE = 256 -- pixels of a block
local HEADER = 12 -- bytes of a sheet of blocks before its numbers
local FILES = { bottom = "mids.idx", middle = "mids_mid.idx", top = "mids_over.idx" }

local function word(blob, at) return blob:byte(at) + blob:byte(at + 1) * 256 end

-- One layer of the blocks: colour numbers by block and pixel, 0 for none.
local function layer(blob)
  if not blob then return function() return 0 end end
  local count, slots = word(blob, 7), {}
  for i = 0, count - 1 do slots[word(blob, HEADER + 1 + i * 2)] = i end
  local start = HEADER + count * 2 + 1
  return function(block, at) return slots[block] and blob:byte(start + slots[block] * SIZE + at) or 0 end
end

-- `import`: src/RegionImport.lua, Kanto's.  `decodePalettes`: native_pack.lua.
function HostSheet.new(import, pair, decodePalettes)
  local self = setmetatable({ import = import, pair = pair, layers = {}, kept = {} }, HostSheet)
  if not self:file(FILES.bottom) then error("Kanto's import has no " .. pair .. ": import it again", 0) end
  for name, file in pairs(FILES) do self.layers[name] = layer(self:file(file)) end
  self.colors = assert(decodePalettes(self:file("palettes.bin")))
  return self
end

function HostSheet:file(name)
  return self.import:read(self.import.ROOT .. NATIVE .. self.pair .. "/" .. name)
end

-- A layer of a block: its colours by pixel, from 0 to 255, nil where it is
-- see-through.
function HostSheet:layer(block, name)
  local key = name .. block
  if not self.kept[key] then
    local out, read = {}, self.layers[name]
    for at = 0, SIZE - 1 do
      local index = read(block, at)
      if index ~= 0 then out[at] = self.colors[math.floor(index / 16)][index % 16] end
    end
    self.kept[key] = out
  end
  return self.kept[key]
end

return HostSheet
