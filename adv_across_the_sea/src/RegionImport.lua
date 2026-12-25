-- A region's own game as the player imported it: which one there is, and
-- reading its files.  Nothing is ever written there.
local RegionImport = {}
RegionImport.__index = RegionImport

RegionImport.ROOT = "data/generated/gba/"

-- `engine`: CacheFs, GameVersion and isReady(version).  Nil when the player
-- has imported none of the region's games.
function RegionImport.find(region, engine)
  for _, game in ipairs(region.games) do
    if engine.isReady(game) then
      return setmetatable({
        game = game,
        fs = engine.CacheFs,
        prefix = engine.GameVersion.cachePrefix(game),
      }, RegionImport)
    end
  end
  return nil
end

function RegionImport:read(rel)
  return self.fs.readAt(self.prefix .. rel)
end

function RegionImport:exists(rel)
  return self.fs.existsAt(self.prefix .. rel)
end

-- One of its pictures, kept once read; nil when the import has none there.
function RegionImport:picture(rel)
  self.pictures = self.pictures or {}
  if self.pictures[rel] == nil then
    local bytes = self:read(rel)
    local image = bytes and love.graphics.newImage(love.filesystem.newFileData(bytes, rel:match("[^/]+$")))
    if image then image:setFilter("nearest", "nearest") end
    self.pictures[rel] = image or false
  end
  return self.pictures[rel] or nil
end

-- One of its pictures under ROOT, to be worked on.
function RegionImport:pixels(name)
  local rel = RegionImport.ROOT .. name
  local bytes = self:read(rel)
  if not bytes then error(("%s's import has no %s: import it again"):format(self.game, name), 0) end
  return love.image.newImageData(love.filesystem.newFileData(bytes, name:match("[^/]+$")))
end

-- One of its Lua tables, by its path under ROOT.
function RegionImport:table(name)
  local rel = RegionImport.ROOT .. name
  local source = self:read(rel)
  if not source then error(("%s's import has no %s: import it again"):format(self.game, name), 0) end
  local chunk = assert(load(source, "@" .. self.prefix .. rel, "t", {}))
  return chunk()
end

return RegionImport
