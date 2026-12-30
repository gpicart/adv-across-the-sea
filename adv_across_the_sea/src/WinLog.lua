-- Every win at a LEAGUE, for the poster of the player's homes.  The game keeps
-- the last fifty teams, of all the regions together, and how many wins there
-- were; this adds in which region each one was, after how long, and the day.
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")
local PassLog = require(folder .. "PassLog")

local WinLog = {}
WinLog.__index = WinLog

local KEY, FIRST_ONES = "wins", "leagues" -- the second one is src/PassLog.lua's
local ENTERED, MOST = 10, 50 -- GAME_STAT_ENTERED_HOF; how many the game keeps

-- `here()`: the id of the region the player is in; `save`: the mod's values.
function WinLog.new(engine, here, save) return setmetatable({ engine = engine, here = here, save = save }, WinLog) end

local function countOf(session) return tonumber((session.gameStats or {})[ENTERED]) or 0 end

function WinLog:write(session)
  local out, today = {}, os.date("*t", OwnCalendar.now())
  for _, win in ipairs(self.save:get(KEY) or {}) do out[#out + 1] = win end
  if #out == MOST then table.remove(out, 1) end
  out[#out + 1] = { number = countOf(session) + 1, region = self.here(), time = PassLog.clock(session),
    day = today.day, month = today.month, year = today.year }
  self.save:set(KEY, out)
end

-- Of a win from before this was written: its region, when only one has been
-- won, and its time, when it was the first.
function WinLog:guessed(number)
  local leagues = self.save:get(FIRST_ONES) or {}
  local region, time = next(leagues)
  if not region or next(leagues, region) then return { number = number } end
  return { number = number, region = region, time = number == 1 and time or nil }
end

-- { number, region, time, day, month, year, team }, the last one first.  What
-- is not known is not there.
function WinLog:list(session)
  local known, out = {}, {}
  for _, win in ipairs(self.save:get(KEY) or {}) do known[win.number] = win end
  local teams = session.hallOfFameTeams or {}
  for at = #teams, 1, -1 do
    local number = countOf(session) - #teams + at
    local row = { team = teams[at] }
    for name, value in pairs(known[number] or self:guessed(number)) do row[name] = value end
    out[#out + 1] = row
  end
  return out
end

function WinLog.hasWon(session) return #(session.hallOfFameTeams or {}) > 0 end

-- As src/PassLog.lua: the Hall of Fame saves the game itself, so this is
-- written as it opens.
function WinLog:install()
  local hall = self.engine.HallOfFame
  local start = hall.start
  function hall.start(opts)
    if opts and opts.session and not opts.dontSave then self:write(opts.session) end
    return start(opts)
  end
end

return WinLog
