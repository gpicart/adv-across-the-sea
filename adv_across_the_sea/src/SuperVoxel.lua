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

-- Is there all that is used here?  Fails, or answers false, when not.
local function hasAll(lib)
  local tex, scene = lib.gen3("ModelTex"), lib.gen3("Scene")
  for _, name in ipairs({ "sourceFor", "pageSource", "source", "tilesFromPng" }) do
    if type(tex[name]) ~= "function" then return false end
  end
  return type(lib.read) == "function" and type(tex.FRLG) == "table"
    and type(lib.gen3("Snapshot").build) == "function" and type(scene.source.prepare) == "function"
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

-- It finds the models of a town by its cells: one of ours has another building
-- (src/MapLayouts.lua), and the rest of the town is still the game's.
local function installTowns(lib)
  local found, files = pcall(lib.gen3, "E3ds")
  if not found or type(files) ~= "table" or type(files.key) ~= "function" then return end
  local key = files.key
  function files.key(layout)
    if not layout.gameCells then return key(layout) end
    return key({ width = layout.width, height = layout.height, trueWidth = layout.trueWidth,
      trueHeight = layout.trueHeight, cells = layout.gameCells })
  end
end

-- Its models of ships, shown for Emerald's numbers only: a region's ship is
-- given to it with the number of one of those, and gets its own model before
-- it is put on the water.  `ships`: by the picture's number, the `kind` of
-- model, Emerald's number `as`, and the `paint`: whose colors it has.
function SuperVoxel:installShips(sprites, ships)
  local found, fleet = pcall(self.lib.require, "Ships")
  if not found or type(fleet) ~= "table" or type(fleet.place) ~= "function" then return end
  local draw, getDraw, models = sprites.draw, sprites.getDraw, {}
  local function own(id, ...)
    local ship = ships[tonumber(id)]
    if not ship then return draw(id, ...) end
    local picture, paint = getDraw(id), getDraw(ship.paint)
    if not (picture and paint) or sprites.draw == self.drawShip then return draw(id, ...) end
    models[picture.image] = { kind = ship.kind, texture = paint.image }
    sprites.getDraw = function() return picture end
    local ok, drawn = pcall(sprites.draw, ship.as, ...)
    sprites.getDraw = getDraw
    if not ok then error(drawn, 0) end
    return drawn
  end
  self.drawShip, sprites.draw = own, own
  local place = fleet.place
  function fleet.place(vessels, ...)
    for _, boat in ipairs(vessels) do
      local model = models[boat.texture]
      if model then boat.kind, boat.texture = model.kind, model.texture end
    end
    return place(vessels, ...)
  end
end

-- `rules` is src/RegionRules.lua.  False when the mod is not as expected.
function SuperVoxel:install(rules)
  local ok, known = pcall(hasAll, self.lib)
  if not (ok and known) then return false end
  self:installSources(self.lib.gen3("ModelTex"))
  installTowns(self.lib)
  rules:wrap(self.lib.gen3("Snapshot"), "build", function(_, mapId) return mapId end)
  local source = self.lib.gen3("Scene").source
  for _, name in ipairs({ "prepare", "buildSync" }) do
    if source[name] then rules:wrap(source, name, function(map) return map.id end) end
  end
  return true
end

return SuperVoxel
