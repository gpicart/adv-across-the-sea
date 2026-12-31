-- What stands in for the import of a region that is read from no game: it
-- answers the same as src/RegionImport.lua, with maps painted when they are
-- asked for.  Only the last ones painted are kept.
local folder = (...):gsub("[^.]+$", "")
local BlockFiles = require(folder .. "BlockFiles")
local MapBlocks = require(folder .. "MapBlocks")
local MapGrid = require(folder .. "MapGrid")
local OwnDoors = require(folder .. "OwnDoors")
local RoomBlocks = require(folder .. "RoomBlocks")

local OwnImport = { ROOT = "data/generated/gba/" }
OwnImport.__index = OwnImport

local KEPT = 2 -- maps: the engine keeps its own pictures of the last four

-- The floor where the wild come out on any cell of an inside
-- (src/JohtoWilds.lua): the engine asks what is walked on, and a plain one has
-- nobody.
local function letLive(blocks, floor)
  for _, block in ipairs(blocks.list) do
    if block.behavior == 0 then block.behavior = floor end
  end
end

-- `things` is src/MapThings.lua, `tiles` src/HostTiles.lua, `people`
-- src/OwnPictures.lua and `doors` src/OwnDoors.lua: the last two answer for
-- pictures of their own.
function OwnImport.new(region, things, tiles, people)
  local self = setmetatable({
    region = region, game = region.id, things = things, tiles = tiles, people = people,
    blocks = {}, drawn = {}, painted = {},
  }, OwnImport)
  local places = {}
  for _, place in ipairs(region.places) do places[place.id] = place end
  for _, place in ipairs(region.places) do
    if not place.like then
      local blocks = place.room and RoomBlocks.new(place) or MapBlocks.new(MapGrid.new(place, places), things)
      local wild = (region.wilds or {})[place.id]
      if wild and wild.inside then letLive(blocks, place.room and MapGrid.ROOM or MapGrid.CAVE) end
      self.blocks[place.id] = blocks
    end
  end
  self.doors = OwnDoors.new(self)
  return self
end

-- One of src/MapThings.lua; `frame`: which of its pictures, for one that moves.
function OwnImport:picture(name, frame)
  local key = (frame or 0) > 0 and name .. "." .. frame or name
  self.drawn[key] = self.drawn[key] or self.things[name].draw(self.tiles, frame)
  return self.drawn[key]
end

-- The files of a map's tileset, painted now if they are not kept.
function OwnImport:files(mapId)
  for i, row in ipairs(self.painted) do
    if row.id == mapId then
      table.insert(self.painted, 1, table.remove(self.painted, i))
      return row.files
    end
  end
  local files = BlockFiles.of(self.blocks[mapId], self.tiles, function(...) return self:picture(...) end)
  table.insert(self.painted, 1, { id = mapId, files = files })
  self.painted[KEPT + 1] = nil
  return files
end

-- A map that changed is painted again.
function OwnImport:forget(mapId)
  for i = #self.painted, 1, -1 do
    if self.painted[i].id == mapId then table.remove(self.painted, i) end
  end
end

local FILES = { ["mids.idx"] = true, ["mids_over.idx"] = true, ["mids_mid.idx"] = true, ["palettes.bin"] = true,
  ["anim_manifest.lua"] = true, ["anim_water.idx"] = true, ["anim_flower.idx"] = true,
  ["anim_current.idx"] = true, ["anim_sway_under.idx"] = true, ["anim_sway_over.idx"] = true }

-- The map and the file a path is about; nil when there is no such file.
function OwnImport:find(rel)
  local mapId, name = rel:match("/native/([^/]+)/([^/]+)$")
  if self.blocks[mapId] and FILES[name] then return mapId, name end
end

function OwnImport:exists(rel)
  return self:find(rel) ~= nil or self.people:exists(rel) or self.doors:exists(rel)
end

function OwnImport:read(rel)
  local mapId, name = self:find(rel)
  if mapId then return self:files(mapId)[name] end
  return self.people:read(rel) or self.doors:read(rel)
end

-- The colours of a cell under the people, from 0 to 255.
function OwnImport:cell(mapId, x, y)
  local blocks = self.blocks[mapId]
  local painter = blocks:painter(self.tiles, function(name) return self:picture(name) end)
  return (painter:paint(blocks.list[blocks.numbers[y * blocks.grid.width + x + 1]]))
end

return OwnImport
