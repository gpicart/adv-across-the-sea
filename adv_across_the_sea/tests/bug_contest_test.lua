-- The BUG-CATCHING CONTEST: what a POKéMON is worth, who wins, and that the
-- player's own balls and party come out as they went in.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BugContest, ContestScore, Johto = Kit.module("BugContest"), Kit.module("ContestScore"), Kit.module("Johto")
local ContestTeam, ContestLineUp = Kit.module("ContestTeam"), Kit.module("ContestLineUp")

-- At the judges': those who came, each on a cell of their own.
local taken, shown = { [table.concat(ContestLineUp.PLAYER, ",")] = true }, {}
ContestLineUp.gather({ 10, 2, 5, 1, 7 }, 2, function(flag) shown[#shown + 1] = flag end, function(number, x, y)
  t.equal(taken[x .. "," .. y], nil, "nobody else is where " .. number .. " waits")
  taken[x .. "," .. y] = true
end)
t.equal(shown[1] .. " " .. shown[5], "JUDGED_KIPP_AWAY JUDGED_CINDY_AWAY", "five are seen")
for i, row in ipairs(ContestLineUp.LIST) do
  t.equal(row[1], ContestScore.RIVALS[i][1], "the same rivals in both lists")
  t.equal(Johto.story.flags[ContestLineUp.flag(row[1])] ~= nil, true, "with a flag")
end

-- The others wait, and come back in their order.
local function names(party) return table.concat(party, " ") end
local function backTo(party, place, came, hasRoom)
  local boxes = {}
  local waiting = ContestTeam.setAside(party, place)
  t.equal(#party, 1, "only one takes part")
  for _, name in ipairs(came) do party[#party + 1] = name end
  ContestTeam.giveBack(party, waiting, function(name)
    if hasRoom then boxes[#boxes + 1] = name end
    return hasRoom
  end)
  return names(party) .. "|" .. names(boxes)
end
t.equal(backTo({ "a", "b", "c" }, 1, {}, true), "a b c|", "the first took part")
t.equal(backTo({ "a", "b", "c" }, 3, {}, true), "a b c|", "the last did")
t.equal(backTo({ "a" }, 1, { "x" }, true), "a x|", "who came later goes last")
t.equal(backTo({ "a", "b", "c", "d", "e", "f" }, 2, { "x" }, true), "a b c d e f|x", "or to a BOX")
t.equal(backTo({ "a", "b", "c", "d", "e", "f" }, 2, { "x" }, false), "a b c d e f x|", "and nobody is lost")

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
local boxed, healed = {}, 0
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
  Party = { healAll = function() healed = healed + 1 end },
  Storage = { depositCaught = function(_, mon) boxed[#boxed + 1] = mon return true end },
  FieldMoves = { TEXT = { CANT_USE_HERE = "not here" }, normalizeMoveId = function(name) return name end,
    fromMenu = function() return { ok = true } end },
  Natives = { ensureBound = function() end, ALLOW = { ["special:202"] = function(ctx)
    ctx.nativePoll = function() return ctx.isRead end
    vars[0x800D] = 1
    return true
  end } },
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

-- What the tag in the park shows.
local function tag()
  local seen = contest:seen()
  return seen and ("%s %d %d"):format(seen.mon and seen.mon.species or "none", seen.balls, seen.minutes) or nil
end

t.equal(poll(), nil, "nothing happens on another day")
t.equal(tag(), nil, "and there is no tag")
t.equal(engine.FieldMoves.fromMenu("FLY").ok, true, "and one may fly")
special("contestStart")
t.equal(balls(), "5x20", "only PARK BALLS")
t.equal(tag(), "none 20 20", "nothing caught yet")
engine.Map.current = "JO_NATIONAL_PARK_GATE"
t.equal(tag(), nil, "the tag is only in the park")
engine.Map.current = BugContest.PARK
t.equal(#session.party .. ":" .. session.party[1].personality, "1:11", "and only the first POKéMON")
t.equal(engine.ItemsData.displayName(5), "PARK BALL", "under their name")
t.equal(engine.FieldMoves.fromMenu("FLY").text, "not here", "nobody flies away")
t.equal(engine.FieldMoves.fromMenu("TELEPORT").text, "not here", "nor by TELEPORT")
t.equal(engine.FieldMoves.fromMenu("CUT").ok, true, "the rest is as always")
t.equal(vars[Johto.vars + Johto.story.vars.CONTEST], 1, "it runs")
local seen = 0
for _, on in pairs(flags) do seen = seen + (on and 0 or 1) end
t.equal(seen, ContestScore.FIELD, "five contestants are seen")

engine.BattleBridge.startWild(nil, nil, {}, {})
t.equal(wildOpts.playerPartyIndices[1], 1, "the one that was first takes part")
engine.Catching.storeCaught(session, bug(30, 20, 0))
t.equal(#session.party, 1, "what is caught waits")
t.equal(poll(), "caught", "and is told")
t.equal(special("contestCaught"), 0, "the first one is kept")
engine.Catching.storeCaught(session, bug(40, 30, 31))
local answer, words = special("contestCaught")
t.equal(answer .. words[1] .. words[2], "1N123, Lv. 14N123, Lv. 14", "the second asks for its place")
special("contestKeep")
t.equal(kept.bug_contest.kept.maxHp, 40, "and gets it")
t.equal(poll(), nil, "then all is quiet")
t.equal(tag(), "123 20 20", "the tag tells who was kept")

-- Each way it ends.
session.playTime.minutes = 24
t.equal(select(2, special("contestLeft"))[1], "1", "a minute left")
session.playTime.minutes = 25
t.equal(poll(), "late", "time is up")
session.playTime.minutes = 10
wildOpts.done("lose")
t.equal(poll(), "fainted", "the POKéMON fainted")
contest.lost = nil
local walk = { isRead = false }
engine.Natives.ALLOW["special:202"](walk)
t.equal(walk.nativePoll(), false, "its poison is told first")
walk.isRead = true
t.equal(walk.nativePoll(), true, "until it is read")
t.equal(vars[0x800D] .. healed, "01", "nobody wakes up in a CENTER")
t.equal(poll(), "fainted", "the contest ends")
t.equal(special("contestJudge"), 1, "the others were waiting")
t.equal(session.party[1].personality .. " " .. session.party[2].personality, "11 22", "and are back in their places")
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
t.equal(#session.party, 3, "and their team")

-- Away without the judges, with a bug and a whole team: a save of an earlier
-- version of the mod has everybody there.
for i = 4, 6 do session.party[i] = { personality = i, hp = 1 } end
engine.Map.current = BugContest.PARK
special("contestStart")
ContestTeam.giveBack(session.party, kept.bug_contest.others)
kept.bug_contest.others = nil
poll()
t.equal(#session.party, 1, "the others go to wait")
engine.Catching.storeCaught(session, bug(30, 20, 0))
special("contestCaught")
engine.Map.current = "EM_OLDALE_TOWN"
poll()
t.equal(#session.party .. " " .. #boxed, "6 1", "the bug is in a BOX")
engine.Natives.ALLOW["special:202"](walk)
t.equal(walk.nativePoll() and vars[0x800D], 1, "elsewhere poison does what it did")
t.finish()
