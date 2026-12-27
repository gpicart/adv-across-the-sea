-- The game as SAVE would write it, without writing it, and going on from one
-- of those: what AUTOSAVE and RETRY BOSSES share.
local GameCopy = {}
GameCopy.__index = GameCopy

function GameCopy.new(engine) return setmetatable({ engine = engine }, GameCopy) end

-- Runs `run` with one of SaveData's functions replaced.
function GameCopy:with(name, instead, run)
  local saveData = self.engine.SaveData
  local own = saveData[name]
  saveData[name] = instead
  local result = { pcall(run) }
  saveData[name] = own
  if not result[1] then error(result[2], 0) end
  return result[2]
end

-- The table that SAVE would write now, or nil where something forbids it.
-- Parts of it are the game's own, alive: it has to be encoded at once.
function GameCopy:take(game)
  local taken
  self:with("save", function(save)
    taken = save
    return true
  end, function() return game:saveGame() end)
  return taken
end

-- The options have a file of their own.
function GameCopy.withoutOptions(save)
  local out = {}
  for key, value in pairs(save) do
    if key ~= "options" then out[key] = value end
  end
  return out
end

-- Runs `continue`, for which the player's save is `save`.
function GameCopy:from(save, continue)
  local saveData = self.engine.SaveData
  return self:with("load", function()
    saveData.runMigrations(save)
    save.options = saveData.loadOptions()
    return save
  end, continue)
end

return GameCopy
