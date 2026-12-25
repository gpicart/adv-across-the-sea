-- What the passport remembers and the game does not: when each region's
-- League was won, and how many times the player has crossed the sea.
local PassLog = {}
PassLog.__index = PassLog

PassLog.HOST = "hoenn"
local LEAGUES, CROSSINGS = "leagues", "crossings"

-- `save` is the mod's own values in the save, with get and set.
function PassLog.new(engine, rows, save)
  return setmetatable({ engine = engine, rows = rows, save = save }, PassLog)
end

-- The hour of the first time, "24:10"; nil until then.
function PassLog:league(id)
  return (self.save:get(LEAGUES) or {})[id]
end

function PassLog:crossings() return self.save:get(CROSSINGS) or 0 end

function PassLog:here()
  for _, row in ipairs(self.rows) do
    if row.here() then return row.region.id end
  end
  return PassLog.HOST
end

function PassLog.clock(session)
  return ("%d:%02d"):format(tonumber(session.playTimeHours) or 0, tonumber(session.playTimeMinutes) or 0)
end

function PassLog:won(session)
  local id = self:here()
  if self:league(id) then return end
  local leagues = {}
  for region, time in pairs(self.save:get(LEAGUES) or {}) do leagues[region] = time end
  leagues[id] = PassLog.clock(session)
  self.save:set(LEAGUES, leagues)
end

-- The Hall of Fame saves the game itself, so this is written as it opens;
-- the one that is only looked at does not save.
function PassLog:install(voyage)
  local hall, land = self.engine.HallOfFame, voyage.land
  local start = hall.start
  function hall.start(opts)
    if opts and opts.session and not opts.dontSave then self:won(opts.session) end
    return start(opts)
  end
  function voyage.land(...)
    self.save:set(CROSSINGS, self:crossings() + 1)
    return land(...)
  end
end

return PassLog
