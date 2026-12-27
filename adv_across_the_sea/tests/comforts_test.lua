-- The small helps of COMFORT: LOW HP BEEP, REPEL AGAIN and QUICK HEAL.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local LowHpBeep, RepelAgain, QuickHeal = Kit.module("LowHpBeep"), Kit.module("RepelAgain"), Kit.module("QuickHeal")
local REPEL, SUPER, MAX = 86, 83, 84

-- LOW HP BEEP.
local length, now, mon, other = "short", 0, {}, {}
local beep, hooked = LowHpBeep.new(function() return length end, function() return now end), nil
t.check(not beep:sounds(false, mon), "no alarm out of the red")
t.check(beep:sounds(true, mon), "it begins in the red")
now = 2.9
t.check(beep:sounds(true, mon), "for three seconds")
now = 3
t.check(not beep:sounds(true, mon), "and no more")
t.check(beep:sounds(true, other), "another POKéMON begins again")
now = 10
beep:sounds(false, other)
t.check(beep:sounds(true, other), "and so does the red after leaving it")
now, length = 60, "always"
t.check(beep:sounds(true, other), "ALWAYS goes on")
length = "off"
t.check(not beep:sounds(true, mon), "OFF never sounds")
beep:install({ wrap = function(_, _, call) hooked = call end })
t.equal(hooked(function(context) return context.on end, { on = true, battle = { player = { mon = mon } } }), false,
  "the engine hears it")

-- REPEL AGAIN.
local bag, saved, isOn, isOver, queue, shown, answered = {}, {}, true, true, {}, nil, nil
local session = { bag = bag }
local engine = {
  Bag = { has = function(held, item) return held[item] == true end },
  Runtime = { getSession = function() return session end },
  ItemsData = { displayName = function(item) return item == SUPER and "SUPER REPEL" or "REPEL" end,
    toNumericId = tonumber },
  ItemUse = { useField = function(_, held, item)
    held[item] = nil
    return true, "repel", "used"
  end },
  Message = { isWaiting = function() return true end, closeStay = function() shown = nil end,
    showStay = function(words) shown = words end,
    show = function(words, options)
      shown = words
      options.done()
    end },
  Choice = { yesNo = function(answer) answered = answer end },
  StepEvents = { onRepelStep = function() return isOver end,
    queueEvent = function(event) queue[#queue + 1] = event end },
}
local save = { get = function(_, key) return saved[key] end, set = function(_, key, value) saved[key] = value end }
local again = RepelAgain.new(engine, save, function() return isOn end)
again:install()

t.check(engine.StepEvents.onRepelStep(session) and #queue == 0, "nothing to ask without one in the bag")
bag[MAX], bag[SUPER] = true, true
t.equal(again:kind(bag), SUPER, "the weakest first")
bag[REPEL] = true
engine.ItemUse.useField(session, bag, REPEL)
bag[REPEL], saved.repelKind = nil, MAX
t.equal(again:kind(bag), MAX, "but the one used last before any")
bag[MAX] = nil
isOver = false
engine.StepEvents.onRepelStep(session)
isOver, isOn = true, false
engine.StepEvents.onRepelStep(session)
t.equal(#queue, 0, "not before it ends, nor on OFF")
isOn = true
engine.StepEvents.onRepelStep(session)

t.equal(#queue, 1, "one question when it does")

local isDone = false
local function play(answer)
  isDone, answered = false, nil
  local event = again:question(SUPER)
  event.run(function() isDone = true end)
  t.equal(shown, "Use another SUPER REPEL?", "it says which one")
  event.tick()
  answered(answer)
  t.check(isDone, "and the player walks on")
end
play(true)
t.check(shown == "used" and not bag[SUPER] and saved.repelKind == SUPER, "YES uses it")
bag[SUPER] = true
play(false)
t.check(shown == nil and bag[SUPER], "NO keeps it")

-- QUICK HEAL.
local bundle, ran, isQuick = { scripts = {}, text = {} }, nil, true
local nurses = { Ops = { dispatch = function(_, row) ran = row.target end },
  TextIR = { fromAscii = function(words) return words end } }
local quick = QuickHeal.new(nurses, function() return isQuick end)
quick:add(bundle)
quick:install()
for theirs, ours in pairs(QuickHeal.INSTEAD) do
  nurses.Ops.dispatch({}, { op = "call", target = theirs })
  t.equal(ran, ours, "a nurse's script gives way to ours")
  local heals = 0
  for _, row in ipairs(bundle.scripts[ours]) do
    if row.op == "special" then heals = heals + 1 end
    if row.op == "message" then t.check(bundle.text[row.ptr], "she says something") end
    if row.target then t.check(bundle.scripts[row.target] or row.target:find("^g3:"), "it goes on somewhere") end
  end
  t.equal(heals, 1, "it heals")
  isQuick = false
  nurses.Ops.dispatch({}, { op = "call", target = theirs })
  t.equal(ran, theirs, "with OFF it is the game's")
  isQuick = true
end
nurses.Ops.dispatch({}, { op = "call", target = "other" })
t.equal(ran, "other", "other scripts stay")

-- DOUBLE MONEY.
local isDouble, prize = false, { rewardRse = function(id) return id * 10 end, calc = function() return 7 end }
Kit.module("DoubleMoney").install(prize, function() return isDouble end)
t.equal(prize.rewardRse(5) + prize.calc(), 57, "the game's sums")
isDouble = true
t.equal(prize.rewardRse(5) + prize.calc(), 114, "twice as much")

-- HALF PRICES.
local isHalf, seen = true, nil
local shops = { ItemsData = { info = function(id) return id and { price = id, name = "A" } end },
  DecorBox = { info = function(id) return { price = id } end } }
shops.ShopSkin = { draw = function() seen = shops.ItemsData.info(301) end,
  handleInput = function(_, input)
    if input == "break" then error("broken") end
    seen = shops.DecorBox.info(1000)
  end }
local half = Kit.module("HalfPrices").new(shops, function() return isHalf end)
half:install()
shops.ShopSkin.draw({ state = "list" })
t.check(seen.price == 150 and seen.name == "A", "half, rounded down, and the rest as it was")
shops.ShopSkin.handleInput({ state = "confirm" })
t.equal(seen.price, 500, "decorations too")
shops.ShopSkin.draw({ state = "sell" })
t.equal(seen.price, 301, "selling pays the same")
t.equal(shops.ItemsData.info(301).price, 301, "and nobody else sees it")
t.equal(half:price(1) .. " " .. half:price(0), "1 0", "never for nothing, and nothing stays nothing")
t.check(not pcall(shops.ShopSkin.handleInput, { state = "list" }, "break"), "what breaks is told")
t.equal(shops.ItemsData.info(301).price, 301, "and leaves the prices alone")
isHalf = false
shops.ShopSkin.draw({ state = "list" })
t.equal(seen.price, 301, "OFF")

t.finish()
