-- What stands in for the import of a region that is read from no game: it
-- answers the same as src/RegionImport.lua, with maps painted when they are
-- asked for.  Only the last ones painted are kept.
local folder = (...):gsub("[^.]+$", "")
local BlockFiles = require(folder .. "BlockFiles")
local HostCuttings = require(folder .. "HostCuttings")
local MapBlocks = require(folder .. "MapBlocks")
local MapGrid = require(folder .. "MapGrid")

local OwnImport = { ROOT = "data/generated/gba/" }
OwnImport.__index = OwnImport

local KEPT = 2 -- maps: the engine keeps its own pictures of the last four

-- `engine`: Dataset and NativePack.  `things` is src/MapThings.lua.
function OwnImport.new(region, engine, things)
  local self = setmetatable({
    region = region, game = region.id, things = things, cuttings = HostCuttings.new(engine),
    blocks = {}, drawn = {}, painted = {},
  }, OwnImport)
  for _, place in ipairs(region.places) do self.blocks[place.id] = MapBlocks.new(MapGrid.new(place), things) end
  return self
end

function OwnImport:picture(name)
  self.drawn[name] = self.drawn[name] or self.things[name].draw(self.cuttings)
  return self.drawn[name]
end

-- The files of a map's tileset, painted now if they are not kept.
function OwnImport:files(mapId)
  for i, row in ipairs(self.painted) do
    if row.id == mapId then
      table.insert(self.painted, 1, table.remove(self.painted, i))
      return row.files
    end
  end
  local files = BlockFiles.of(self.blocks[mapId], self.things, function(name) return self:picture(name) end)
  table.insert(self.painted, 1, { id = mapId, files = files })
  self.painted[KEPT + 1] = nil
  return files
end

local FILES = { ["mids.idx"] = true, ["mids_over.idx"] = true, ["palettes.bin"] = true,
  ["anim_manifest.lua"] = true, ["anim_sea.idx"] = true }

-- The map and the file a path is about; nil when there is no such file.
function OwnImport:find(rel)
  local mapId, name = rel:match("/native/([^/]+)/([^/]+)$")
  if self.blocks[mapId] and FILES[name] then return mapId, name end
end

function OwnImport:exists(rel) return self:find(rel) ~= nil end

function OwnImport:read(rel)
  local mapId, name = self:find(rel)
  return mapId and self:files(mapId)[name]
end

return OwnImport
