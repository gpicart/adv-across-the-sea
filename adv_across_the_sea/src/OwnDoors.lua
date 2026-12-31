-- The doors of the houses drawn here, as they open.  Each house says where in
-- its picture its door is (Pixels:door), and only that is drawn again
-- (src/DoorLeaves.lua), so what opens is what was closed.  A building made of
-- Kanto's blocks has the door that Kanto's game has for them.
local folder = (...):gsub("[^.]+$", "")
local DoorLeaves = require(folder .. "DoorLeaves")
local Furniture = require(folder .. "Furniture")
local HostTiles = require(folder .. "HostTiles")
local Picture = require(folder .. "Picture")
local TreeTips = require(folder .. "TreeTips")

local OwnDoors = {}
OwnDoors.__index = OwnDoors

local CELL = 16

-- `import`: src/OwnImport.lua, whose places have the doors.
function OwnDoors.new(import)
  return setmetatable({ import = import, lists = {} }, OwnDoors)
end

-- `list`: Kanto's doors, as src/RegionDoors.lua adapts them.
function OwnDoors:lend(list) self.host = list end

local function name(mapId, x, y) return ("%s_%d_%d"):format(mapId, x, y) end

-- Whether a picture's door is on a cell, whose upper left corner is at (x, y).
local function isOn(door, x, y)
  return door.x < x + CELL and door.x + door.w > x and door.y < y + CELL and door.y + door.h > y
end

function OwnDoors:block(mapId, x, y)
  local blocks = self.import.blocks[mapId]
  return blocks.list[blocks.numbers[y * blocks.grid.width + x + 1]]
end

function OwnDoors:room(mapId) return self.import.blocks[mapId].grid.place.room end

-- The door of a picture on the cell whose corner is at (left, top) of it.
local function doorOf(picture, left, top)
  for _, door in ipairs(picture.doors or {}) do
    if isOn(door, left, top) then return picture, door, door.x - left, door.y - top end
  end
end

-- That of a room: a piece of furniture that `opens`.
function OwnDoors:inRoom(mapId, x, y)
  for _, row in ipairs(self.import.blocks[mapId].grid.place.things) do
    local piece = Furniture.pieces[row[1]]
    if piece.opens then
      local picture, door, left, down = doorOf(piece.draw(), (x - row[2]) * CELL, (y - row[3]) * CELL)
      if door then return picture, door, left, down end
    end
  end
end

-- The door that is seen on a cell of a map: its picture, its row there, and
-- how far it is from the corner of the cell.
function OwnDoors:at(mapId, x, y)
  if self:room(mapId) then return self:inRoom(mapId, x, y) end
  local cell = self:block(mapId, x, y).cell
  for i = #(cell and cell.things or {}), 1, -1 do
    local thing = cell.things[i]
    local picture = thing.kind.draw and self.import:picture(thing.name) or {}
    local left, top = (x - thing.x) * CELL, (picture.height or 0) - (thing.y + 1 - y) * CELL
    local _, door, right, down = doorOf(picture, left, top)
    if door then return picture, door, right, down end
  end
end

-- The number of the block of Kanto's that a cell is made of.
function OwnDoors:hostBlock(mapId, x, y)
  local block = self:block(mapId, x, y)
  return (select(2, HostTiles.nameOf(block.side or (TreeTips.split(block.ground)))))
end

function OwnDoors:draw(mapId, x, y)
  local picture, door = self:at(mapId, x, y)
  local out = {}
  for frame = 0, DoorLeaves.FRAMES - 1 do
    local colors = DoorLeaves.frame(picture, door, frame)
    for at = 0, door.w * door.h - 1 do
      local r, g, b = Picture.rgb(colors[at])
      out[#out + 1] = string.char(r, g, b, 255)
    end
  end
  return table.concat(out)
end

-- What the engine is told of a door of ours; `left` and `down` are for
-- src/RegionDoors.lua, as the engine only knows doors that fill their cell.
function OwnDoors:row(mapId, x, y)
  local _, door, left, down = self:at(mapId, x, y)
  if not door then return nil end
  local key = name(mapId, x, y)
  return { file = self.import.region.tag .. key .. ".rgba", width = door.w, height = door.h * DoorLeaves.FRAMES,
    frame_width = door.w, frame_height = door.h, frames = DoorLeaves.FRAMES, left = left, down = down },
    { tile = key, size = "1x1", sound = door.kind == "glass" and "sliding" or "normal" }
end

function OwnDoors:hostRow(mapId, x, y)
  local entry = self.host and self.host.by_mid[self:hostBlock(mapId, x, y)]
  if entry then return self.host.doors[entry.tile], entry end
end

-- The engine's list of the doors of a map: by name, and by the block they are
-- on (core/game3/doors.lua).
function OwnDoors:list(mapId)
  if self.lists[mapId] then return self.lists[mapId] end
  local out, blocks = { doors = {}, by_mid = {} }, self.import.blocks[mapId]
  for _, door in ipairs(blocks and blocks.numbers and blocks.grid.place.doors or {}) do
    if door[3] == "door" then
      local row, entry = self:row(mapId, door[1], door[2])
      if not row and not self:room(mapId) then row, entry = self:hostRow(mapId, door[1], door[2]) end
      if row then
        out.doors[entry.tile] = row
        out.by_mid[blocks.numbers[door[2] * blocks.grid.width + door[1] + 1]] = entry
      end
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
