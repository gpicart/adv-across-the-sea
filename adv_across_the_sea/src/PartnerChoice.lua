-- Which of the player's battle when somebody battles at their side: three at
-- most, chosen on the team's screen, as before the battle beside STEVEN.  The
-- first one chosen goes out first.  With no more than three who can battle
-- there is nothing to choose, and nothing is asked.
--
-- The scene is on its way and cannot be left: B takes back the last one.
local PartnerChoice = {}

PartnerChoice.MOST = 3
local MODE = "choose_multi" -- the engine's, for several
local HELLO = "%s battles at your side!\nChoose who goes with you, up to %d."
local WAITS = "%s is counting on you!\nChoose at least one POKéMON."

-- Whether one may not battle here; FRESH START says so (main.lua).
function PartnerChoice.isLocked() return false end

local function canBattle(mon)
  return not (mon.isEgg or mon.egg) and (tonumber(mon.hp) or 0) > 0 and not PartnerChoice.isLocked(mon)
end

-- The places in the party of up to `most` that can battle, or of all.
function PartnerChoice.ready(party, most)
  local out = {}
  for i, mon in ipairs(party) do
    if #out < (most or #party) and canBattle(mon) then out[#out + 1] = i end
  end
  return out
end

local function say(menu, words)
  menu.showMessage(words, function() menu.mode = MODE end)
end

-- What B does until the menu is closed; the answer puts the engine's back.
local function neverLeaves(menu, name)
  local own = menu.askCancelChooseMons
  function menu.askCancelChooseMons()
    local order = menu.chosenOrder()
    if #order == 0 then return say(menu, WAITS:format(name)) end
    menu.removeChosenMon(order[#order])
  end
  return function() menu.askCancelChooseMons = own end
end

-- `name`: who is at the player's side; `done(places)`, in the order chosen.
function PartnerChoice.ask(engine, session, name, done)
  local places = PartnerChoice.ready(session.party)
  if #places <= PartnerChoice.MOST then return done(places) end
  local menu, runtime = engine.PartyMenu, engine.Runtime
  local restore = neverLeaves(menu, name)
  menu.show(session.party, nil, {
    mode = MODE, count = PartnerChoice.MOST, session = session,
    eligible = function(_, mon) return canBattle(mon) end,
    onSelect = function(order)
      restore()
      local function go() done(order) end
      if not runtime.defer(go) then go() end
    end,
  })
  say(menu, HELLO:format(name, PartnerChoice.MOST))
end

return PartnerChoice
