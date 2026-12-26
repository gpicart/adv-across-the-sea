-- KURT's BALLS: whom each is good for, how they are drawn, and the days that
-- KURT takes to make them out of the APRICORNS of Johto's trees.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Apricorns, Art, Johto = Kit.module("Apricorns"), Kit.module("KurtBallArt"), Kit.module("Johto")
local KurtBalls, KurtsWork, OwnScripts = Kit.module("KurtBalls"), Kit.module("KurtsWork"), Kit.module("OwnScripts")
local FruitTrees, JohtoItems = Kit.module("FruitTrees"), Kit.module("JohtoItems")
local LEVEL, LURE, MOON, FRIEND, LOVE, FAST, HEAVY = 960, 961, 962, 963, 964, 965, 966

-- 1 evolves into 2, and 2 into 3 by a MOON STONE; 4 has nothing to do with it.
local EVOLUTIONS = { [1] = { { method = 4, param = 16, target = 2 } },
  [2] = { { method = 7, param = 94, target = 3 } } }
local SPEED, RATE, WEIGHT = { 40, 60, 100, 99 }, { 45, 3, 45, 45 }, { 60, 1000, 4600, 2500 }
local BALLS = {}
local engine = {
  Pokemon = {
    evolutions = function(species) return EVOLUTIONS[species] or {} end,
    stats = function(species) return { spe = SPEED[species] } end,
    speciesMeta = function(species) return { catchRate = RATE[species] } end,
    gender = function(_, personality) return personality end,
    setFriendship = function(mon, value) mon.friendship = value end,
  },
  PokedexData = { getEntry = function(species) return { weightHg = WEIGHT[species] } end },
  ItemsData = { toNumericId = tonumber },
  Encounters = { rollFishing = function(bites) return bites and {} or nil end },
  Catching = { ballMultiplier = function() return "the engine's" end,
    storeCaught = function(_, wild) BALLS[#BALLS + 1] = wild.mon.friendship return "stored" end },
}
local heard = {}
local events = { on = function(_, name, run) heard[name] = run end }
KurtBalls.new(engine):install(events)

local function one(species, level, gender)
  return { species = species, mon = { level = level or 10, personality = gender } }
end
local function times(ball, wild, own)
  return engine.Catching.ballMultiplier(ball, wild, { player = own or one(4, 10, "M") }) / 10
end

t.equal(engine.Catching.ballMultiplier(4, one(1), {}), "the engine's", "a POKé BALL is the engine's")
t.equal(times(LEVEL, one(1, 10)), 1, "LEVEL BALL: the same level")
t.equal(times(LEVEL, one(1, 9)), 2, "a higher one")
t.equal(times(LEVEL, one(1, 4)), 4, "more than twice as high")
t.equal(times(LEVEL, one(1, 2)), 8, "more than four times")
t.equal(times(MOON, one(1)) .. times(MOON, one(2)) .. times(MOON, one(3)) .. times(MOON, one(4)), "4441",
  "MOON BALL: the whole family")
t.equal(times(LOVE, one(4, 10, "F")), 8, "LOVE BALL: the other gender")
t.equal(times(LOVE, one(4, 10, "M")) .. times(LOVE, one(1, 10, "F")) .. times(LOVE, one(4, 10, "U")), "111",
  "and nobody else")
t.equal(times(FAST, one(3)) .. times(FAST, one(4)), "41", "FAST BALL: from 100 on")
t.equal(times(HEAVY, one(1)), 25 / 45, "HEAVY BALL: worse for a light one")
t.equal(("%.4f"):format(times(HEAVY, one(2))), "0.3333", "but never impossible")
t.equal(times(HEAVY, one(3)), 85 / 45, "and better for a heavy one")

t.equal(times(LURE, one(1)), 1, "LURE BALL: in the grass")
engine.Encounters.rollFishing(true)
heard["battle.started"]()
t.equal(times(LURE, one(1)), 3, "and at the end of a ROD")
engine.Encounters.rollFishing(false)
heard["battle.started"]()
t.equal(times(LURE, one(1)), 1, "only that time")

t.equal(engine.Catching.storeCaught({}, one(1), FRIEND), "stored", "FRIEND BALL: it is caught as ever")
engine.Catching.storeCaught({}, one(1), FAST)
t.equal(#BALLS .. ":" .. tostring(BALLS[1]), "1:200", "and is a friend at once, the only one")

-- Every ball has its APRICORN, its picture and a number of its own.
local numbers, made = {}, {}
for _, list in ipairs({ JohtoItems.LIST, KurtBalls.LIST, Apricorns.LIST }) do
  for _, item in ipairs(list) do
    t.check(not numbers[item.number], item.id .. " has a number of its own")
    numbers[item.number] = item.id
  end
end
local function drawn(id, mark, size)
  for _, row in ipairs(mark.rows) do
    if mark.x + #row > size then return id .. " is too wide" end
    for letter in row:gmatch("[^.]") do
      if not Art[id].colors[letter] then return id .. " has no colour " .. letter end
    end
  end
  return mark.y + #mark.rows <= size and "drawn" or id .. " is too tall"
end
for _, ball in ipairs(KurtBalls.LIST) do
  t.check(Apricorns.tree("ITEM_" .. ball.made:gsub(" ", "_")), ball.id .. " is made of something that grows")
  t.check(not made[ball.made], "and only it is")
  made[ball.made] = true
  t.equal(drawn(ball.id, Art[ball.id].bag, 24), "drawn", ball.id .. " in the bag")
  t.equal(drawn(ball.id, Art[ball.id].thrown, 16), "drawn", ball.id .. " in a battle")
end

-- Each APRICORN grows somewhere in Johto.
local grows, count = {}, 0
for _, place in ipairs(Johto.places) do
  for _, row in ipairs(place.people or {}) do
    if row[1] == FruitTrees.WHO then
      local _, item = FruitTrees.of(row)
      if Apricorns.tree(item) then grows[item], count = place.id, count + 1 end
    end
  end
end
t.equal(count, 7, "seven trees")
for _, row in ipairs(Apricorns.LIST) do
  t.check(grows["ITEM_" .. row.id:gsub(" ", "_")], row.id .. " grows somewhere")
end

-- A tree and its fruit are painted inside their frames.
local cells, outside = {}, 0
Apricorns.paint(Apricorns.LIST[1], Kit.module("Pixels").new(16, 128, function(x, y) cells[y * 16 + x] = true end))
for at in pairs(cells) do
  if at < 0 or at >= 16 * 128 then outside = outside + 1 end
end
t.equal(outside, 0, "a tree fits")

-- KURT's days.
local bag, store, today = { [967] = 3, [970] = 1 }, {}, { year = 2026, month = 5, day = 1, hour = 12 }
engine.Flags = { getVar = function(_, _, id) return store[id] or 0 end,
  setVar = function(_, _, id, value) store[id] = value end }
engine.Space, engine.Multichoice = { store = {} }, { LISTS = {} }
engine.Runtime = { getSession = function() return { bag = bag } end }
engine.Bag = { get = function(_, id) return bag[id] or 0 end, remove = function(_, id, n) bag[id] = bag[id] - n end }
local work = KurtsWork.new(Johto, engine, function() return os.time(today) end)
local own, ctx, RESULT = work:handlers(), { stringVars = {} }, 0x800D
local function answer(name) own[name](ctx) return store[RESULT] end
t.equal(answer("kurtWork"), KurtsWork.ASKED, "there are APRICORNS")
own.kurtKinds(ctx)
t.equal(table.concat(engine.Multichoice.LISTS[Johto.lists + OwnScripts.MENU].labels, ","),
  "RED APRICORN,GREEN APRICORN,CANCEL", "he lists them")
store[RESULT] = 2
t.equal(answer("kurtChosen"), 0, "none of them")
store[RESULT] = 0
t.equal(answer("kurtChosen") .. ctx.stringVars[2], "13 LEVEL BALLS", "the red ones")
own.kurtBegins(ctx)
t.equal(bag[967] .. "," .. bag[970], "0,1", "he takes them, and leaves the others")
t.equal(answer("kurtWork"), KurtsWork.WORKS, "not today")
today.day = 2
t.equal(answer("kurtWork"), KurtsWork.READY, "a day later")
t.equal(store[OwnScripts.GIFT] .. " x" .. store[OwnScripts.GIFTS], "960 x3", "as many LEVEL BALLS")
own.kurtDone(ctx)
t.equal(answer("kurtWork"), KurtsWork.ASKED, "and he can begin again")
bag[970] = 0
t.equal(answer("kurtWork"), KurtsWork.IDLE, "until there is nothing left")

t.finish()
