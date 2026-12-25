-- Emerald's import with the regions' files in it.  The engine asks for a
-- file by its path; the ones that belong to a region are recognised by the
-- path and read from that region's import:
--
--   native/<tag><pair>/...      a tileset pair
--   native/layouts/<map>.mid    a map's blocks
--   doors/<tag><file>           a door's picture
--   ow/<sprites + n>.<ext>      a person's or an object's picture
local RegionCache = {}

local function startsWith(text, start)
  return text:sub(1, #start) == start
end

function RegionCache.ownsMap(region, mapId)
  for _, prefix in ipairs(region.mapPrefixes) do
    if startsWith(mapId, prefix) then return true end
  end
  return false
end

local function tagged(region, rel)
  for _, folder in ipairs({ "native/", "doors/" }) do
    local at, last = rel:find("/" .. folder .. region.tag, 1, true)
    if at then return rel:sub(1, last - #region.tag) .. rel:sub(last + 1) end
  end
end

local function sprite(region, rel)
  local folder, id, extension = rel:match("^(.*/ow/)(%d+)(%.%a+)$")
  id = tonumber(id)
  if id and id >= region.sprites then return folder .. (id - region.sprites) .. extension end
end

local function layout(region, rel)
  local mapId = rel:match("/native/layouts/([^/]+)%.mid$")
  if mapId and RegionCache.ownsMap(region, mapId) then return rel end
end

-- The file's path in the region's import; nil when it is not the region's.
function RegionCache.pathIn(region, rel)
  return tagged(region, rel) or sprite(region, rel) or layout(region, rel)
end

-- Is a tileset pair or a picture number (what the engine calls a key) the
-- region's?
function RegionCache.ownsKey(region, key)
  if type(key) == "string" and startsWith(key, region.tag) then return true end
  return (tonumber(key) or 0) >= region.sprites
end

-- Changes `cache`, the one the engine shares, in place: whoever holds it
-- already sees the region too.
function RegionCache.install(cache, region, import)
  local read, exists, write, spec = cache.read, cache.exists, cache.write, cache.assetWorkerSpec
  function cache:read(rel)
    local path = RegionCache.pathIn(region, rel)
    if path then return import:read(path) end
    return read(self, rel)
  end
  function cache:exists(rel)
    local path = RegionCache.pathIn(region, rel)
    if path then return import:exists(path) end
    return exists(self, rel)
  end
  function cache:write(rel, bytes)
    if RegionCache.pathIn(region, rel) then return false end
    return write(self, rel, bytes)
  end
  -- The engine's worker thread builds the paths by itself and would not find
  -- a region's file; without a spec the picture is read on the main one.
  function cache:assetWorkerSpec(root, kind, key)
    if RegionCache.ownsKey(region, key) then return nil end
    return spec(self, root, kind, key)
  end
  return cache
end

return RegionCache
