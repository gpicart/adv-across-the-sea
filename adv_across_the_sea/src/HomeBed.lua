-- The bed of the player's houses.  With Advance Day it asks until when to
-- sleep, as the one of the player's room.  Without that mod, or with its hour
-- on REAL, it is only a rest: while the screen is dark the team's Balls shine
-- to the song of a POKéMON CENTER (src/BedHeal.lua), and it is healed.
local folder = (...):gsub("[^.]+$", "")
local BedHeal = require(folder .. "BedHeal")
local OwnCalendar = require(folder .. "OwnCalendar")

local ASKED = 1
local HomeBed = { NAMES = { "teamHeals", "bedAsks" } }
HomeBed.__index = HomeBed

-- What A on it does, as src/OwnScripts.lua reads it.
HomeBed.STEPS = {
  { "watch", "bedAsks" }, { "ifAnswer", ASKED, no = {
    { "ask", "It's your bed.\nDo you want to rest?", yes = {
      { "dark", { "watch", "teamHeals" } }, { "say", "{PLAYER} and the POKéMON are full of\nenergy!" },
    } },
  } },
}

-- `engine`: Natives, Party, Runtime, Flags, Space, and what src/BedHeal.lua
-- needs; `find(id)`: another mod.
function HomeBed.new(engine, find) return setmetatable({ engine = engine, find = find }, HomeBed) end

function HomeBed:teamHeals(ctx)
  local engine = self.engine
  local party, isOver = engine.Runtime.getSession().party, false
  engine.Natives.awaitState(ctx, function() return isOver end)
  BedHeal.open(engine, party, function()
    engine.Party.healAll(party)
    isOver = true
  end)
  return false
end

function HomeBed:bedAsks(ctx)
  local engine, day, isOver = self.engine, self.find("adv_day"), false
  local ask = day and day.exports and day.exports.askBed
  local isAsked = ask and ask(function() isOver = true end)
  engine.Flags.setVar(engine.Space.store, ctx, OwnCalendar.RESULT, isAsked and ASKED or 0)
  engine.Natives.awaitState(ctx, function() return isOver or not isAsked end)
  return false
end

function HomeBed:handlers()
  local out = {}
  for _, name in ipairs(HomeBed.NAMES) do out[name] = function(ctx) return self[name](self, ctx) end end
  return out
end

return HomeBed
