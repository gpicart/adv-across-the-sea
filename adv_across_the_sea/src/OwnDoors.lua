-- The doors of the houses drawn here, as they open: the leaf goes back to its
-- hinges, on the left (a door with `leaf = "right"` is the other half of a
-- double one), and inside it is dark.  They are made out of what is
-- seen on the door's cell, so a house needs no more pictures.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local OwnDoors = {}
OwnDoors.__index = OwnDoors

local CELL, FRAMES = 16, 3
local LEAF = { x = 2, y = 0, w = 14, h = 12 } -- on the cell, as src/HouseParts.lua draws a door
local LEFT_OPEN = { [0] = LEAF.w, 8, 3 } -- columns of the leaf that are seen, by frame
local DARK = Picture.color({ 33, 33, 57 })

-- `import`: src/OwnImport.lua, whose places have the doors.
function OwnDoors.new(import)
  return setmetatable({ import = import, lists = {} }, OwnDoors)
end

local function name(mapId, x, y) return ("%s_%d_%d"):format(mapId, x, y) end

-- A colour of a frame: its own, one of the leaf seen from the side, or dark.
-- `mirrored`: its hinges are on the right.
local function colorAt(cell, frame, x, y, mirrored)
  local side = mirrored and CELL - 1 - x or x
  local column, seen = side - LEAF.x, LEFT_OPEN[frame]
  local inside = column >= 0 and column < LEAF.w and y >= LEAF.y and y < LEAF.y + LEAF.h
  if not inside then return cell[y * CELL + x] end
  if column >= seen then return DARK end
  local from = LEAF.x + math.floor(column * LEAF.w / seen)
  return cell[y * CELL + (mirrored and CELL - 1 - from or from)]
end

local function mirrored(place, x, y)
  for _, door in ipairs(place.doors or {}) do
    if door[1] == x and door[2] == y then return door.leaf == "right" end
  end
end

function OwnDoors:draw(mapId, x, y)
  local cell, out = self.import:cell(mapId, x, y), {}
  local right = mirrored(self.import.blocks[mapId].grid.place, x, y)
  for frame = 0, FRAMES - 1 do
    for at = 0, CELL * CELL - 1 do
      local r, g, b = Picture.rgb(colorAt(cell, frame, at % CELL, math.floor(at / CELL), right) or DARK)
      out[#out + 1] = string.char(r, g, b, 255)
    end
  end
  return table.concat(out)
end

-- The engine's list of the doors of a map: by name, and by the block they are
-- on (core/game3/doors.lua).
function OwnDoors:list(mapId)
  if self.lists[mapId] then return self.lists[mapId] end
  local out, blocks = { doors = {}, by_mid = {} }, self.import.blocks[mapId]
  for _, door in ipairs(blocks and blocks.numbers and blocks.grid.place.doors or {}) do
    if door[3] == "door" then
      local key, x, y = name(mapId, door[1], door[2]), door[1], door[2]
      out.doors[key] = { file = self.import.region.tag .. key .. ".rgba", width = CELL, height = CELL * FRAMES,
        frame_width = CELL, frame_height = CELL, frames = FRAMES }
      out.by_mid[blocks.numbers[y * blocks.grid.width + x + 1]] = { tile = key, size = "1x1", sound = "normal" }
    end
  end
  self.lists[mapId] = out
  return out
end

function OwnDoors:find(rel)
  local mapId, x, y = rel:match("/doors/(.+)_(%d+)_(%d+)%.rgba$")
  if self.import.blocks[mapId] then return mapId, tonumber(x), tonumber(y) end
end

function OwnDoors:exists(rel) return self:find(rel) ~= nil end

function OwnDoors:read(rel)
  local mapId, x, y = self:find(rel)
  return mapId and self:draw(mapId, x, y)
end

return OwnDoors
