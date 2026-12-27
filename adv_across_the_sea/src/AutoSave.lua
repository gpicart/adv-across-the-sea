-- AUTOSAVE: after a change of map and after a battle, as soon as the game
-- would let the player save, it is kept as SAVE would write it, but in this
-- mod's own storage.  The player's save is only written by SAVE.
-- src/AutoSaveRow.lua offers the copy in the title's menu.
local AutoSave = {}
AutoSave.__index = AutoSave

local KEY = "autosave"

-- `storage`: mod.storage.
function AutoSave.new(engine, storage, isOn)
  return setmetatable({ engine = engine, storage = storage, isOn = isOn, isDue = false }, AutoSave)
end

-- The table that SAVE would write now, or nil where something forbids it.
function AutoSave:capture(game)
  local saveData, taken = self.engine.SaveData, nil
  local write = saveData.save
  saveData.save = function(save)
    taken = save
    return true
  end
  local ok, why = pcall(game.saveGame, game)
  saveData.save = write
  if not ok then error(why, 0) end
  return taken
end

local function withoutOptions(save)
  local out = {}
  for key, value in pairs(save) do
    if key ~= "options" then out[key] = value end
  end
  return out
end

function AutoSave:keep(game)
  local save = self:capture(game)
  if not save then return false end
  local place = self.engine.SaveMenu.locationName(game.session)
  local bytes = self.engine.SaveData.encode({ place = place, save = withoutOptions(save) })
  return self.storage:writeBytes(game, KEY, bytes)
end

-- Every step of the game.
function AutoSave:tick(game)
  if not (self.isDue and self.isOn() and game:quickSaveAllowed()) then return end
  self.isDue = false
  self:keep(game)
end

-- Continuing is not news: the copy would only repeat what was just read.
function AutoSave:entered()
  self.isDue = self.engine.Map._nextEnterVia ~= "continue"
end

local function savedAt(save) return tonumber(save.meta and save.meta.savedAt) or 0 end

local function isSameGame(one, other)
  return one.trainerId == other.trainerId and one.secretId == other.secretId and one.name == other.name
end

-- The copy, { place, save }, where it is worth offering: there is no save, or
-- the save is of the same game and older.
function AutoSave:newer()
  local saveData = self.engine.SaveData
  local own = saveData.load()
  local version = self.engine.GameVersion.get()
  local id = saveData.selectedPlaythroughId(own or { version = version })
  if not id then return nil end
  local game = { save = { version = version, meta = { playthroughId = id } } }
  local bytes = self.storage:readBytes(game, KEY)
  local copy = bytes and saveData.decode(bytes)
  if type(copy) ~= "table" or type(copy.save) ~= "table" then return nil end
  if own and not (isSameGame(own, copy.save) and savedAt(copy.save) > savedAt(own)) then return nil end
  return copy
end

-- CONTINUE goes on from `copy`, this one time.
function AutoSave:choose(copy) self.chosen = copy end

function AutoSave:continue(game, action, handle)
  local copy, saveData = self.chosen, self.engine.SaveData
  self.chosen = nil
  if not copy or action.action ~= "continue" then return handle(game, action) end
  local read = saveData.load
  function saveData.load()
    saveData.runMigrations(copy.save)
    copy.save.options = saveData.loadOptions()
    return copy.save
  end
  local ok, why = pcall(handle, game, action)
  saveData.load = read
  if not ok then error(why, 0) end
end

function AutoSave:install(events, hooks)
  events:on("map.entered", function() self:entered() end)
  events:on("battle.ended", function() self.isDue = true end)
  hooks:wrap("input.step", function(next, game, ...)
    local result = next(game, ...)
    self:tick(game)
    return result
  end)
  local class = self.engine.Game
  local handle = class._handleBootAction
  function class._handleBootAction(game, action, ...)
    if not action then return handle(game, action, ...) end
    return self:continue(game, action, handle)
  end
end

return AutoSave
