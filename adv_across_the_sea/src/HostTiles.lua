-- The tiles Johto is made of: those of Kanto's towns and houses, read from
-- the player's own import.  Nothing of them is kept in this mod.
--
-- Colours are the numbers of src/Picture.lua.
local folder = (...):gsub("[^.]+$", "")
local HostSheet = require(folder .. "HostSheet")
local Picture = require(folder .. "Picture")

local HostTiles = {}
HostTiles.__index = HostTiles

HostTiles.PAIR = "pallet_outdoor" -- the ground's
-- What moves, as FireRed counts it (tileset_anim.lua): each of its files has
-- all its blocks in a frame, and then again in the next.
HostTiles.MOVING = { "water", "flower" }

local SIZE = 256 -- pixels of a block

-- `import`: src/RegionImport.lua, Kanto's.  `decodePalettes`: native_pack.lua.
function HostTiles.new(import, decodePalettes)
  return setmetatable({ import = import, decodePalettes = decodePalettes, sheets = {}, kept = {} }, HostTiles)
end

-- One of Kanto's sets of tiles, by the engine's name for it.
function HostTiles:sheet(pair)
  self.sheets[pair] = self.sheets[pair] or HostSheet.new(self.import, pair, self.decodePalettes)
  return self.sheets[pair]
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
  if self.moving then return end
  local source = self:sheet(HostTiles.PAIR):file("anim_manifest.lua")
  self.moving = moving(assert(load(source, "@anim_manifest.lua", "t", {}))())
end

-- A block of the ground, "under" the people or "over" them: its colours by
-- pixel, from 0 to 255, nil where it is see-through.
function HostTiles:block(block, name)
  local sheet = self:sheet(HostTiles.PAIR)
  if name == "over" then return sheet:layer(block, "top") end
  if not self.kept[block] then
    local out, bottom, middle = {}, sheet:layer(block, "bottom"), sheet:layer(block, "middle")
    for at = 0, SIZE - 1 do out[at] = middle[at] or bottom[at] end
    self.kept[block] = out
  end
  return self.kept[block]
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
  row.file = row.file or self:sheet(HostTiles.PAIR):file("anim_" .. kind .. ".rgba")
  local start, out = (frame * row.count + row.slots[block]) * SIZE * 4, {}
  for at = 0, SIZE - 1 do
    out[at] = Picture.color({ row.file:byte(start + at * 4 + 1, start + at * 4 + 3) })
  end
  return out
end

return HostTiles
