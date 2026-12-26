-- The BUG-CATCHING CONTEST: what a POKéMON is worth, who wins, and that the
-- player's own balls and party come out as they went in.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BugContest, ContestScore, Johto = Kit.module("BugContest"), Kit.module("ContestScore"), Kit.module("Johto")

-- Points.
local function bug(hp, stat, iv)
  return { species = 123, level = 14, maxHp = hp, hp = hp, atk = stat, def = stat, spe = stat, spa = stat, spd = stat,
    ivs = { hp = iv, atk = iv, def = iv, spe = iv, spa = iv, spd = iv } }
end
t.equal(ContestScore.of(bug(40, 30, 12)), 160 + 150 + 12 + 5, "a healthy SCYTHER")
local hurt = bug(40, 30, 12)
hurt.hp = 8
t.equal(ContestScore.of(hurt), 160 + 150 + 12 + 1, "and a hurt one")

local function lowest() return 1 end
local drawn = ContestScore.draw(lowest)
t.equal(table.concat(drawn, ","), "1,2,3,4,5", "five of them come")
local order = ContestScore.order(drawn, { name = "RED", player = true, species = 123, points = 326 }, lowest)
t.equal(order[1].name .. " " .. order[2].name, "RED NICK", "the player wins a tie")
t.equal(#ContestScore.order(drawn, nil, lowest), 5, "without a POKéMON they have no place")

-- The engine, as little of it as the contest asks for.
local function newBag()
  local bag = { pockets = { POKE_BALLS = { { id = 4, qty = 7 }, { id = 2, qty = 3 } } } }
  local Bag = {}
  function Bag.get(_, id)
    for _, slot in ipairs(bag.pockets.POKE_BALLS) do if slot.id == id then return slot.qty end end
    return 0
  end
  function Bag.add(_, id, qty) table.insert(bag.pockets.POKE_BALLS, { id = id, qty = qty }) end
  function Bag.remove(_, id)
    for i, slot in ipairs(bag.pockets.POKE_BALLS) do
      if slot.id == id then return table.remove(bag.pockets.POKE_BALLS, i) end
    end
  end
  return bag, Bag
end

local bag, Bag = newBag()
local vars, flags, started, wildOpts = {}, {}, nil, nil
local session = { name = "RED", bag = bag, playTime = { hours = 1, minutes = 5, seconds = 0 },
  party = { { personality = 11, hp = 10 }, { personality = 22, hp = 10 } } }
local engine = {
  Runtime = { getSession = function() return session end }, Bag = Bag, Map = { current = BugContest.PARK },
  Flags = { getVar = function(_, _, id) return vars[id] or 0 end, setVar = function(_, _, id, v) vars[id] = v end,
    setFlag = function(_, _, id, on) flags[id] = on end },
  Space = { startScript = function(key) started = key end }, Battle = { isActive = function() return false end },
  Warp = { isBusy = function() return false end }, Field = { pollSafariBalls = function() return "asked" end },
  ItemsData = { displayName = function(id) return "ITEM " .. id end, toNumericId = tonumber },
  BattleBridge = { startWild = function(_, _, _, opts) wildOpts = opts end },
  Catching = { storeCaught = function(who, mon)
    table.insert(who.party, mon)
    return { success = true, mon = mon }
  end },
  Pokemon = { name = function(id) return "N" .. id end, displayName = function(mon) return "N" .. mon.species end },
  Constants = { of = function() return { species = { byName = {} } } end }, GameVersion = { get = function() end },
}
local kept = {}
local contest = BugContest.new(Johto, engine, { get = function(_, key) return kept[key] end,
  set = function(_, key, value) kept[key] = value end })
contest:install()
local ask = contest:handlers()
local function special(name, argument)
  local ctx = { stringVars = {} }
  vars[0x8004] = argument
  ask[name](ctx)
  return vars[0x800D], ctx.stringVars
end
local function poll()
  started = nil
  t.equal(engine.Field.pollSafariBalls(), "asked", "the Safari Zone goes on")
  return started and started:match("[^:]+$")
end
local function balls()
  local out = {}
  for _, slot in ipairs(bag.pockets.POKE_BALLS) do out[#out + 1] = slot.id .. "x" .. slot.qty end
  return table.concat(out, " ")
end

t.equal(poll(), nil, "nothing happens on another day")
special("contestStart")
t.equal(balls(), "5x20", "only PARK BALLS")
t.equal(engine.ItemsData.displayName(5), "PARK BALL", "under their name")
t.equal(vars[Johto.vars + Johto.story.vars.CONTEST], 1, "it runs")
local seen = 0
for _, on in pairs(flags) do seen = seen + (on and 0 or 1) end
t.equal(seen, ContestScore.FIELD, "five contestants are seen")

-- A battle: the first POKéMON alone, wherever it is by then.
session.party[1], session.party[2] = session.party[2], session.party[1]
engine.BattleBridge.startWild(nil, nil, {}, {})
t.equal(wildOpts.playerPartyIndices[1], 2, "the one that was first takes part")
engine.Catching.storeCaught(session, bug(30, 20, 0))
t.equal(#session.party, 2, "what is caught waits")
t.equal(poll(), "caught", "and is told")
t.equal(special("contestCaught"), 0, "the first one is kept")
engine.Catching.storeCaught(session, bug(40, 30, 31))
local answer, words = special("contestCaught")
t.equal(answer .. words[1] .. words[2], "1N123, Lv. 14N123, Lv. 14", "the second asks for its place")
special("contestKeep")
t.equal(kept.bug_contest.kept.maxHp, 40, "and gets it")
t.equal(poll(), nil, "then all is quiet")

-- Each way it ends.
session.playTime.minutes = 24
t.equal(select(2, special("contestLeft"))[1], "1", "a minute left")
session.playTime.minutes = 25
t.equal(poll(), "late", "time is up")
session.playTime.minutes = 10
wildOpts.done("lose")
t.equal(poll(), "fainted", "the POKéMON fainted")
special("contestJudge")
t.equal(balls(), "4x7 2x3", "their own balls are back")
t.equal(special("contestPrize"), 1, "a SCYTHER like that wins")
t.equal(select(2, special("contestPlace", 1))[1], "RED", "and its owner is named")
t.equal(special("contestBug"), 1, "it joins them")
t.equal(#session.party, 3, "in the party")
t.equal(special("contestBug"), 0, "only once")

special("contestStart")
Bag.remove(bag, 5)
t.equal(poll(), "empty", "without balls it is over, too")
engine.Map.current = "EM_OLDALE_TOWN"
t.equal(poll(), nil, "whoever leaves some other way is told nothing")
t.equal(balls(), "4x7 2x3", "and has their balls")
t.equal(kept.bug_contest, nil, "and no contest")
t.finish()
