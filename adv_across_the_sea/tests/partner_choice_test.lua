-- Who battles beside an ally, without the game: when it is asked, who may go,
-- what B does, and what the ally brings.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Choice, Beside = Kit.module("PartnerChoice"), Kit.module("BesidePlayer")

local function mon(level, hp, isEgg) return { level = level, hp = hp or 10, isEgg = isEgg } end
local function said(places) return places and table.concat(places, " ") or "nothing" end

-- The engine's party menu, as far as it goes here.
local menu = {}
function menu.askCancelChooseMons() menu.isLeft = true end
function menu.chosenOrder() return { unpack(menu.order) } end
function menu.removeChosenMon(place)
  for i, chosen in ipairs(menu.order) do if chosen == place then table.remove(menu.order, i) end end
end
function menu.showMessage(words, onDismiss) menu.said, menu.mode, menu.dismiss = words, "message", onDismiss end
function menu.show(party, _, options) menu.party, menu.options, menu.order = party, options, {} end
local later = {}
local session = { party = {} }
local function defer(act)
  later[#later + 1] = act
  return true
end
local engine = { PartyMenu = menu, Runtime = { defer = defer, getSession = function() return session end } }

local chosen
local function ask(...)
  chosen, menu.options = nil, nil
  session.party = { ... }
  Choice.ask(engine, session, "LANCE", function(places) chosen = places end)
end

ask(mon(5), mon(5, 0), mon(5), mon(5, 10, true), mon(5))
t.equal(said(chosen), "1 3 5", "three who can battle: nothing is asked")
t.equal(menu.options, nil, "and no screen is seen")

local leave = menu.askCancelChooseMons
ask(mon(5), mon(5, 0), mon(5), mon(5), mon(5), mon(5, 10, true))
t.equal(chosen, nil, "with four it waits")
t.check(menu.said:find("LANCE") and menu.mode == "message", "it says who is there")
menu.dismiss()
t.equal(menu.mode, "choose_multi", "and then one chooses")
t.equal(menu.options.count, 3, "three")
local able = {}
for place, one in ipairs(session.party) do if menu.options.eligible(place, one) then able[#able + 1] = place end end
t.equal(said(able), "1 3 4 5", "neither who fainted nor an EGG")
menu.askCancelChooseMons()
t.check(menu.mode == "message" and not menu.isLeft, "B does not leave")
menu.order = { 5, 1 }
menu.askCancelChooseMons()
t.equal(said(menu.order), "5", "it takes the last one back")
menu.options.onSelect({ 5, 1, 3 })
t.equal(chosen, nil, "the battle waits until the screen is closed")
later[1]()
t.equal(said(chosen), "5 1 3", "in the order chosen")
t.equal(menu.askCancelChooseMons, leave, "and B is the engine's again")

function Choice.isLocked(one) return one.level > 50 end
ask(mon(60), mon(5), mon(60), mon(5), mon(5))
t.equal(said(chosen), "2 4 5", "nobody over FRESH START's level")
ask(mon(60), mon(60))
t.equal(said(chosen), "", "or nobody at all")

-- The ally's.
engine.TrainerPic = { backIdleFrame = function() return 0 end }
local pics = {}
engine.BattleProfile = { get = function() return { backPics = pics } end }
engine.Party = { giveMon = function(_, species, level)
  return true, nil, { species = species, level = level, ivs = {}, evs = {}, maxHp = level }
end }
engine.Pokemon = { applyStats = function() end, movePp = function() return 15 end }
local ally = { id = "lance", number = 7, name = "LANCE", back = { emerald = 1, firered = 2 },
  party = { { species = 149, level = 38 },
    { species = 6, level = 36, moves = { 53 } }, { species = 130, level = 35 } } }
local strong = { level = 40, ivs = { hp = 31, atk = 30 }, evs = { hp = 6, atk = 252, spe = 252 } }
local both = { party = { mon(33), strong, mon(39) } }
local function two() return both, 2 end
engine.BattleBridge = { twoOpponentFoe = two }
local result
local options, starts = { trainerIdB = 9, done = function(how) result = how end }, 0
local function start()
  starts = starts + 1
  local party, half = engine.BattleBridge.twoOpponentFoe()
  t.check(party == both and half == 2, "the foes are those from before he came")
end
session.party = { mon(20), mon(20, 0), mon(20) }
Beside.bring(engine, ally, {}, options, start)
local levels = {}
for i = 4, 6 do levels[#levels + 1] = session.party[i].level end
t.equal(said(levels), "45 43 42", "five levels over the best, and the others as far as they are written")
t.equal(said(options.playerPartyIndices) .. " / " .. options.playerHalf, "1 3 4 5 6 / 2", "after the player's")
t.equal(session.party[4].ivs.atk .. " " .. session.party[4].evs.spd, "30 85", "as well trained as the best of them")
t.equal(session.party[5].moves[1] .. " " .. session.party[5].pp[1], "53 15", "with the moves written")
t.equal(engine.BattleBridge.twoOpponentFoe, two, "for this battle alone")
t.equal(pics.lance, 2, "his back goes with the player's")
options.done("win")
t.equal(#session.party .. " " .. result .. " " .. starts, "3 win 1", "and they leave with him")

session.party, options = { mon(60) }, { done = function() end }
Beside.bring(engine, ally, {}, options, start)
t.check(starts == 2 and not options.partner and #session.party == 1, "with nobody to send he stays out")

t.finish()
