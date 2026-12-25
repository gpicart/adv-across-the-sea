-- The names of a region's scripts, texts and movements.  Its game names them
-- by where they are in its ROM, and Emerald has others at the same places:
-- here each one starts with the region.
local RegionKeys = {}

local PLACE = "^g3:"

function RegionKeys.tag(region, key)
  return region.id .. ":" .. key
end

-- A script the engine calls by number ("std:4").
function RegionKeys.std(region, number)
  return region.id .. ":" .. tostring(number)
end

-- The name a script of the region's import gets.
function RegionKeys.script(region, key)
  local number = tostring(key):match("^std:(.+)$")
  if number then return "std:" .. RegionKeys.std(region, number) end
  return RegionKeys.tag(region, key)
end

function RegionKeys.isPlace(value)
  return type(value) == "string" and value:find(PLACE) ~= nil
end

function RegionKeys.owns(region, key)
  if type(key) ~= "string" then return false end
  local start = region.id .. ":"
  return key:sub(1, #start) == start or key:sub(1, #start + 4) == "std:" .. start
end

-- Is `ctx` a script of the region that is running?
function RegionKeys.runs(region, ctx)
  local at = ctx and ctx.pc
  return at ~= nil and RegionKeys.owns(region, at.listKey)
end

return RegionKeys
