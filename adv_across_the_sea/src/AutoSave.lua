-- AUTOSAVE: after a change of map and after a battle, as soon as the game
-- would let the player save, it is kept as SAVE would write it, but in this
-- mod's own storage.  The player's save is only written by SAVE.
-- src/AutoSaveRow.lua offers the copy in the title's menu.
local AutoSave = {}
AutoSave.__index = AutoSave

local KEY = "autosave"

-- `gameCopy`: src/GameCopy.lua; `storage`: mod.storage.
function AutoSave.new(engine, gameCopy, storage, isOn)
  return setmetatable({ engine = engine, gameCopy = gameCopy, storage = storage, isOn = isOn, isDue = false }, AutoSave)
end

function AutoSave:keep(game)
  local save = self.gameCopy:take(game)
  if not save then return false end
  local place = self.engine.SaveMenu.locationName(game.session)
  local bytes = self.engine.SaveData.encode({ place = place, save = self.gameCopy.withoutOptions(save) })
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
  local copy = self.chosen
  self.chosen = nil
  if not copy or action.action ~= "continue" then return handle(game, action) end
  return self.gameCopy:from(copy.save, function() return handle(game, action) end)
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
