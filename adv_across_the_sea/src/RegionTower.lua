-- The region's Trainer Tower.  Its floors and its trainers come in a list
-- of their own, with its game's numbers: they are moved like all the others.
local RegionKeys = require((...):gsub("[^.]+$", "") .. "RegionKeys")

local RegionTower = {}

local CLASS_NAMES = "gTrainerClassNames"

local function each(rows, move)
  local out = {}
  for key, value in pairs(rows) do out[key] = move(value) end
  return out
end

-- `pack` is the import's trainer_tower.lua.  Its people on the floor keep
-- their numbers: src/RegionPeople.lua reads them as the region's.
function RegionTower.adapt(region, numbers, pack)
  local out = each(pack, function(value) return value end)
  out.facilityClassPic = each(pack.facilityClassPic, function(id) return id + region.sprites end)
  out.facilityClassTrainerClass = each(pack.facilityClassTrainerClass, function(id) return numbers:trainerClass(id) end)
  out.encounterMusic = each(pack.encounterMusic, function(id) return numbers:song(id) end)
  return out
end

-- The kinds of trainer that Emerald has not got, by their moved number.
function RegionTower.nameClasses(region, numbers, pack, texts, bundle)
  for _, id in pairs(pack.facilityClassTrainerClass) do
    local key = texts.key(CLASS_NAMES, numbers:trainerClass(id))
    if bundle.text[key] == nil then
      bundle.text[key] = bundle.text[RegionKeys.tag(region, texts.key(CLASS_NAMES, id))]
    end
  end
end

-- It puts its floors in place by its own game's numbers.
function RegionTower.wrapFloors(region, numbers, ops, here)
  local own = ops.setMapLayout
  function ops.setMapLayout(id, ...)
    id = tonumber(id)
    if id and id < region.layouts and here() then id = numbers:layout(id) end
    return own(id, ...)
  end
end

-- The tower's clock is stopped by a map that is being entered, and that is
-- a task as well: the engine would lose count of its list and enter the map
-- twice.  One that is ended while they run stays in its place until its turn.
function RegionTower.wrapTasks(task)
  local update, cancel, running = task.update, task.cancel, false
  function task.update(...)
    running = true
    update(...)
    running = false
  end
  function task.cancel(id)
    if not running then return cancel(id) end
    for _, row in ipairs(task._list) do
      if row.id == id then
        row.fn, row.onDone = function() return true end, nil
        return true
      end
    end
    return false
  end
end

function RegionTower.install(region, numbers, pack, engine, here)
  local tower = engine.Tower
  RegionTower.wrapTasks(engine.Task)
  RegionTower.wrapFloors(region, numbers, engine.Ops, here)
  tower.setPack(RegionTower.adapt(region, numbers, pack))
  tower.MUS_ENCOUNTER_BOY = numbers:song(tower.MUS_ENCOUNTER_BOY) or tower.MUS_ENCOUNTER_BOY
end

return RegionTower
