-- What a decoration looks like without the floor of the cave it was drawn on:
-- the blocks of Emerald's SECRET BASES, from the player's own import.
local HostSheet = require((...):gsub("[^.]+$", "") .. "HostSheet")

local PieceSheet = {}
PieceSheet.__index = PieceSheet

local ROOT = "data/generated/gba/"
local STANDS = 1 -- the kind of block with a floor and what is on it (METATILE_LAYER_TYPE_COVERED)
local TENT = 10 + 10 * 32 + 10 * 1024 -- the dark in a tent

-- `engine`: Decorations and NativePack; `cache`: dataset.lua's.
function PieceSheet.new(engine, cache)
  return setmetatable({ engine = engine, cache = cache }, PieceSheet)
end

function PieceSheet:sheet()
  if not self.read then
    local import = { ROOT = ROOT, read = function(_, path) return self.cache:read(path) end }
    self.read = HostSheet.new(import, self.engine.Decorations.ICON_PAIR, self.engine.NativePack.decodePalettes)
  end
  return self.read
end

local function only(layer, color)
  local out = {}
  for at, each in pairs(layer) do
    if each == color then out[at] = each end
  end
  return out
end

-- Its colours by pixel, under and over the people.  The other blocks are the
-- top of something: they have floor where a player passes.
function PieceSheet:layers(tile)
  local decor, sheet = self.engine.Decorations, self:sheet()
  local block = tile + decor.PRIMARY
  local under = sheet:layer(block, "middle")
  if decor.layerType(tile) ~= STANDS then under = only(under, TENT) end
  return under, sheet:layer(block, "top")
end

return PieceSheet
