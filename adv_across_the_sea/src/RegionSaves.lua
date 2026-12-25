-- A save made in a region, opened without this mod: Emerald has no such map
-- and would stay on a black screen.  So the file says that the player is at
-- home, in Hoenn, and keeps the real place beside it; this mod puts it back
-- when it reads the file.
local RegionSaves = {}

-- What says where the player stands and where they wake up after losing.
local STANDING = {
  "map", "x", "y", "facing", "biking", "surfing", "underwater", "elevation", "objectEvents", "continueGameWarp",
}
local RESTING = { "healMap", "healX", "healY" }
local RETURNS = { "dynamicWarp", "escapeWarp" }

-- The heal places in front of the player's own bed, by gender.
local BEDS = { [0] = 1, [1] = 2 }

local function copy(from)
  local out = {}
  for key, value in pairs(from or {}) do out[key] = value end
  return out
end

-- Moves some fields of the save to `kept`, where nil is told by its absence.
local function put(save, kept, fields, instead)
  kept[#kept + 1] = { fields = fields, values = {} }
  for _, field in ipairs(fields) do
    kept[#kept].values[field] = save[field]
    save[field] = instead[field]
  end
end

-- The save as it is written: `save` itself is left as it was.
function RegionSaves.pack(id, save, owns, bed)
  local out, kept = copy(save), {}
  if owns(save.map) then
    put(out, kept, STANDING, { map = bed.map, x = bed.x, y = bed.y, facing = "down" })
  end
  if owns(save.healMap) then put(out, kept, RESTING, { healMap = bed.map, healX = bed.x, healY = bed.y }) end
  for _, field in ipairs(RETURNS) do
    if type(save[field]) == "table" and owns(save[field].map) then put(out, kept, { field }, {}) end
  end
  if #kept == 0 then return save end
  out.modData = copy(save.modData)
  out.modData[id] = copy(out.modData[id])
  out.modData[id].places = kept
  return out
end

local function madeWith(id, save)
  for _, mod in ipairs(save.meta and save.meta.mods or {}) do
    if mod.id == id then return true end
  end
  return false
end

-- Puts the real places back.  When the file was written without this mod
-- since, the player has moved: the place it says is the good one.
function RegionSaves.unpack(id, save)
  local own = type(save.modData) == "table" and save.modData[id]
  if type(own) ~= "table" or not own.places then return save end
  if madeWith(id, save) then
    for _, kept in ipairs(own.places) do
      for _, field in ipairs(kept.fields) do save[field] = kept.values[field] end
    end
  end
  own.places = nil
  return save
end

function RegionSaves.install(id, saveData, owns, healLocations)
  local write, read = saveData.save, saveData.load
  function saveData.save(save, ...)
    local bed = healLocations.get(BEDS[tonumber(save.gender) or 0] or BEDS[0])
    return write(bed and RegionSaves.pack(id, save, owns, bed) or save, ...)
  end
  function saveData.load(...)
    local result = { read(...) }
    if type(result[1]) == "table" then RegionSaves.unpack(id, result[1]) end
    return unpack(result, 1, table.maxn(result))
  end
end

return RegionSaves
