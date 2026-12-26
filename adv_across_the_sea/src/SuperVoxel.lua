-- SuperVoxel69, a mod of bryanthaboi's that shows the map in three
-- dimensions, with the regions.  It has a model of each building of FireRed's
-- and Emerald's towns, found by the open game, and paints it with the map's
-- tiles; here a region's map gets those of its own game.  What it lends is in
-- its exports, `lib`; when a version of it has something else there, it is left
-- as it is.
local SuperVoxel = { ID = "supervoxel69" }
SuperVoxel.__index = SuperVoxel

local TREE = "data/generated/gba/map_tree/"
local SLOTS = "gen3/e3ds/frlg_layout_slots.txt" -- its list: a layout's number and a map that has it

-- `import` is the region's (src/RegionImport.lua) and `folders` the folder of
-- each of its maps there, by the map's id and by its slot, "3_0".
function SuperVoxel.new(lib, import, folders, decode)
  return setmetatable({ lib = lib, import = import, folders = folders, decode = decode, sources = {} }, SuperVoxel)
end

local function hasAll(lib)
  if not (type(lib) == "table" and type(lib.gen3) == "function" and type(lib.read) == "function") then return false end
  local tex, scene = lib.gen3("ModelTex"), lib.gen3("Scene")
  return type(tex.sourceFor) == "function" and type(tex.pageSource) == "function" and type(tex.source) == "function"
    and type(tex.tilesFromPng) == "function" and type(tex.FRLG) == "table"
    and type(lib.gen3("Snapshot").build) == "function"
    and type(scene.source) == "table" and type(scene.source.prepare) == "function"
end

function SuperVoxel:file(rel) return self.import:read(TREE .. rel) end

function SuperVoxel:tiles(tex, name)
  local folder = "tilesets/" .. name .. "/"
  local raw = self:file(folder .. "tiles.4bpp")
  if raw then return raw end
  local meta = self:file(folder .. "meta.json")
  return tex.tilesFromPng(self:file(folder .. "tiles.png"), meta and tonumber(meta:match('"tiles_bytes"%s*:%s*(%d+)')))
end

-- The tiles and colors of a map of the region, as ModelTex gives those of the
-- open game; nil when the import has none.
function SuperVoxel:painted(tex, folder)
  local header = self:file("maps/" .. folder .. "/header.json")
  header = header and self.decode(header)
  local first, second = header and header.primaryTileset, header and header.secondaryTileset
  if not (first and second) then return nil end
  local function colors(name) return self:file("tilesets/" .. name .. "/palettes.bin") end
  local source = tex.source(self:tiles(tex, first), self:tiles(tex, second), colors(first), colors(second), tex.FRLG)
  if source then source.tilesets, source.layoutId = { first, second }, header.layoutId end
  return source
end

function SuperVoxel:sourceIn(tex, folder)
  if not folder then return nil end
  if self.sources[folder] == nil then self.sources[folder] = self:painted(tex, folder) or false end
  return self.sources[folder] or nil
end

-- The map whose tiles a model was made for, by the number of its layout.
function SuperVoxel:folderOfLayout(number)
  if not self.slots then
    self.slots = {}
    for id, slot in (self.lib.read(SLOTS) or ""):gmatch("(%d+) (%d+_%d+)") do self.slots[tonumber(id)] = slot end
  end
  return self.folders[self.slots[number]]
end

function SuperVoxel:installSources(tex)
  local sourceFor, pageSource = tex.sourceFor, tex.pageSource
  function tex.sourceFor(mapId)
    if self.folders[mapId] then return self:sourceIn(tex, self.folders[mapId]) end
    return sourceFor(mapId)
  end
  function tex.pageSource(blob, mapId)
    if not self.folders[mapId] then return pageSource(blob, mapId) end
    local source = tex.sourceFor(mapId)
    if not source or type(blob) ~= "string" then return source end
    local number = blob:byte(7) + blob:byte(8) * 256
    if source.layoutId == number then return source end
    return self:sourceIn(tex, self:folderOfLayout(number)) or source
  end
end

-- `rules` is src/RegionRules.lua.  False when the mod is not as expected.
function SuperVoxel:install(rules)
  if not hasAll(self.lib) then return false end
  self:installSources(self.lib.gen3("ModelTex"))
  rules:wrap(self.lib.gen3("Snapshot"), "build", function(_, mapId) return mapId end)
  local source = self.lib.gen3("Scene").source
  for _, name in ipairs({ "prepare", "buildSync" }) do
    if source[name] then rules:wrap(source, name, function(map) return map.id end) end
  end
  return true
end

return SuperVoxel
