-- Emerald's import with the regions' files in it.  The engine asks for a
-- file by its path; the ones that belong to a region are recognised by the
-- path and read from that region's import:
--
--   native/<tag><pair>/...      a tileset pair
--   native/layouts/<map>.mid    a map's blocks
--   native/layouts/<tag><name>  the second blocks some maps change to
--   doors/<tag><file>           a door's picture
--   ow/<sprites + n>.<ext>      a person's or an object's picture
--   trainers/front/<sprites + n>.<ext>
--                               a trainer's; trainers/back_<n>.<ext>, from
--                               behind
--
-- The files of `region.files` have the same path in both: the region's is
-- read when Emerald has none.
local RegionRanges = require((...):gsub("[^.]+$", "") .. "RegionRanges")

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
  for _, folder in ipairs({ "native/", "native/layouts/", "doors/" }) do
    local at, last = rel:find("/" .. folder .. region.tag, 1, true)
    if at then return rel:sub(1, last - #region.tag) .. rel:sub(last + 1) end
  end
end

local function sprite(region, rel)
  local folder, id, extension = rel:match("^(.*/ow/)(%d+)(%.%a+)$")
  if not folder then folder, id, extension = rel:match("^(.*/trainers/front/)(%d+)(%.%a+)$") end
  if not folder then folder, id, extension = rel:match("^(.*/trainers/back_)(%d+)(%.%a+)$") end
  if RegionRanges.owns(region, "sprites", id) then return folder .. (id - region.sprites) .. extension end
end

local function layout(region, rel)
  local mapId = rel:match("/native/layouts/([^/]+)%.mid$")
  if mapId and RegionCache.ownsMap(region, mapId) then return rel end
end

-- The file's path in the region's import; nil when it is not the region's.
function RegionCache.pathIn(region, rel)
  return tagged(region, rel) or sprite(region, rel) or layout(region, rel)
end

-- One of the files the region lends Emerald.
function RegionCache.lent(region, rel)
  for _, name in ipairs(region.files) do
    if rel:find("/generated/gba/" .. name, 1, true) then return true end
  end
  return false
end

local LAST_LAYOUT = 400
local SECOND = "native/layouts/alt_%d.mid"

-- Emerald's list of the second blocks of a map, by number, with the
-- region's after them.
function RegionCache.withLayouts(region, import, source)
  local out = { "local files = (function() " .. source .. "\nend)()" }
  for id = 1, LAST_LAYOUT do
    if import:exists(import.ROOT .. SECOND:format(id)) then
      out[#out + 1] = ("files[%d] = %q"):format(id + region.layouts, region.tag .. "alt_" .. id)
    end
  end
  out[#out + 1] = "return files"
  return table.concat(out, "\n")
end

-- Is a tileset pair or a picture number (what the engine calls a key) the
-- region's?
function RegionCache.ownsKey(region, key)
  if type(key) == "string" and startsWith(key, region.tag) then return true end
  return RegionRanges.owns(region, "sprites", key)
end

-- Changes `cache`, the one the engine shares, in place: whoever holds it
-- already sees the region too.
function RegionCache.install(cache, region, import)
  local read, exists, write, spec = cache.read, cache.exists, cache.write, cache.assetWorkerSpec
  local function lends(self, rel) return RegionCache.lent(region, rel) and not exists(self, rel) end
  function cache:read(rel)
    local path = RegionCache.pathIn(region, rel)
    if path then return import:read(path) end
    if lends(self, rel) then return import:read(rel) end
    local bytes = read(self, rel)
    if bytes and rel:find("/native/layout_files.lua", 1, true) then
      return RegionCache.withLayouts(region, import, bytes)
    end
    return bytes
  end
  function cache:exists(rel)
    local path = RegionCache.pathIn(region, rel)
    if path then return import:exists(path) end
    return exists(self, rel) or lends(self, rel) and import:exists(rel)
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
