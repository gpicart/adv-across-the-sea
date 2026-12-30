-- The poster: every win at a LEAGUE (src/WinLog.lua), drawn by
-- src/WinsScreen.lua, and the picture the game keeps of each team.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local WinsScreen = require(folder .. "WinsScreen")

local WinsPage = {}
WinsPage.__index = WinsPage

local ENTERED = 10 -- GAME_STAT_ENTERED_HOF

-- `log`: src/WinLog.lua.
function WinsPage.new(engine, log)
  return setmetatable({ engine = engine, log = log, screen = WinsScreen.new(engine), arrows = HeldArrows.new() },
    WinsPage)
end

function WinsPage:open(session, host)
  self.session, self.host, self.cursor, self.wins = session, host, 1, self.log:list(session)
end

-- On the game's own screen, as the PC of a CENTER has it.
function WinsPage:look()
  local win = self.wins[self.cursor]
  if not win then return end
  local alone = { hallOfFameTeams = { win.team }, gameStats = { [ENTERED] = win.number } }
  self.engine.HallOfFamePc.show({ session = setmetatable(alone, { __index = self.session }),
    onDone = function() self.host.isStill = true end })
end

function WinsPage:hear(input, dt)
  self.arrows:tick(dt)
  local by = self.arrows:asked(input)
  if by and #self.wins > 0 then
    self.host:sound()
    self.cursor = (self.cursor - 1 + by) % #self.wins + 1
  elseif input:wasPressed("a") then
    self.host:sound()
    self:look()
  end
end

function WinsPage:view() return { wins = self.wins, cursor = self.cursor } end

return WinsPage
