-- KURT's BALLS by the buttons: the trees of APRICORNS, his day of work, the
-- bag, each ball thrown in a battle, and what is caught with them.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/kurt.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, has = J.Kit, J.has
local U, M = Kit.U, Kit.M
local SOURCE = "mods.adv_across_the_sea.src."
local KURTS, FIELDS = "JO_KURTS_HOUSE", "JO_ROUTE_29"
local STILL, POOCHYENA, FRIENDLY = 30, 286, 200
local LAST_BALL = 12 -- of those of the games
local balls, apricorns = require(SOURCE .. "KurtBalls").LIST, require(SOURCE .. "Apricorns").LIST

local function setUp() J.begin("JO_AZALEA_TOWN", 12, 8) end

local function give(number, count) M.Bag.add(M.Session.bag, number, count) end

local function takeAll(number)
  local count = M.Bag.get(M.Session.bag, number)
  if count > 0 then M.Bag.remove(M.Session.bag, number, count) end
end

-- No ball and no APRICORN is left from the part before.
local function empty()
  for number = 1, LAST_BALL do takeAll(number) end
  for _, list in ipairs({ balls, apricorns }) do
    for _, item in ipairs(list) do takeAll(item.number) end
  end
end

local function pick(place, x, y, item, name)
  Kit.go(place, x, y, "up")
  U.wait(STILL)
  Kit.shot(name)
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.equal(has(item), 1, item)
  U.wait(STILL)
  Kit.shot(name .. "-picked")
end

local function trees()
  pick("JO_AZALEA_TOWN", 12, 7, "ITEM_WHITE_APRICORN", "azalea")
  pick("JO_ROUTE_37", 19, 8, "ITEM_BLACK_APRICORN", "route-37")
  pick("JO_ROUTE_42", 36, 21, "ITEM_GREEN_APRICORN", "route-42")
end

-- Another day, as long as `work` takes.
local function tomorrow(work)
  local date = os.date
  rawset(os, "date", function(format, at) return date(format, (at or os.time()) + 86400) end)
  work()
  rawset(os, "date", date)
end

local function toKurt(name)
  Kit.go(KURTS, 4, 4, "up")
  Kit.tap("a", 60)
  Kit.shot(name)
end

local function kurt()
  empty()
  J.setVar("WELL", 3)
  toKurt("kurt-idle")
  Kit.finish("a")
  give(apricorns[1].number, 3)
  give(apricorns[4].number, 1)
  toKurt("kurt-asks")
  Kit.press("a", M.Boxes.isOpen, 40)
  U.wait(STILL)
  Kit.shot("kurt-list")
  Kit.finish("a")
  Kit.equal(has("ITEM_RED_APRICORN"), 0, "KURT takes the red ones")
  Kit.equal(has("ITEM_GREEN_APRICORN"), 1, "and leaves the green one")
  toKurt("kurt-works")
  Kit.finish("a")
  Kit.equal(has("ITEM_LEVEL_BALL"), 0, "not today")
  Kit.saveAndContinue()
  M.Session = Kit.session()
  tomorrow(function()
    toKurt("kurt-gives")
    Kit.tap("a", 90)
    Kit.shot("kurt-given")
    Kit.finish("a")
  end)
  Kit.equal(has("ITEM_LEVEL_BALL"), 3, "three LEVEL BALLS the day after")
  Kit.equal(J.var("KURT_JOB"), 0, "and he is free")
end

local function bag()
  empty()
  for _, list in ipairs({ balls, apricorns }) do
    for _, item in ipairs(list) do give(item.number, 2) end
  end
  local BagMenu = require("src.ui.game3.bag_menu")
  BagMenu.show(M.Session, {})
  U.wait(60)
  Kit.shot("bag-apricorns")
  Kit.tap("right", 60)
  for i, ball in ipairs(balls) do
    Kit.shot("bag-" .. i)
    Kit.check(true, ball.id)
    Kit.tap("down", 30)
  end
  for _ = 1, #balls do Kit.tap("up", 10) end -- the bag opens again where it was
  Kit.tap("left", 60)
  Kit.press("b", function() return not BagMenu.isOpen() end, 20)
end

-- Throws the only kind of ball there is in the bag, and takes pictures of it.
local function throw(ball, species, sure)
  local catching = require("src.core.game3.battle.catching")
  local try = catching.tryCatch
  function catching.tryCatch() return sure, sure and 4 or 1 end
  require("src.core.game3.battle_bridge").startWild(require("src.core.game3.runtime")._mod, Kit.game,
    { species = species, level = 5 }, {})
  Kit.press("a", function() return M.Battle.isActive() and M.Battle._phase == "command" end, 400)
  U.wait(60)
  Kit.tap("right", 10)
  Kit.tap("a", 90)
  if ball.first then Kit.tap("right", 60) end
  Kit.press("a", function() return M.Battle._phase ~= "command" end, 60)
  for frame = 1, 9 do
    U.wait(12)
    Kit.shot(("%s-%d"):format(ball.id:match("%a+"):lower(), frame))
  end
  catching.tryCatch = try
end

local function thrown()
  empty()
  Kit.go(FIELDS, 20, 10, "down")
  for i, ball in ipairs(balls) do
    give(ball.number, 1)
    throw({ id = ball.id, first = i == 1 }, POOCHYENA, true)
    Kit.press("b", function() return not M.Battle.isActive() end, 600)
    U.wait(90)
    Kit.finish("b")
    local mon = M.Session.party[#M.Session.party]
    if i <= 5 then
      Kit.equal(mon.pokeball, ball.number, "caught in a " .. ball.id)
      Kit.equal(mon.friendship == FRIENDLY, ball.id == "FRIEND BALL", "a friend?")
    end
    Kit.equal(M.Bag.get(M.Session.bag, ball.number), 0, "and it is spent")
  end
  Kit.saveAndContinue()
  Kit.equal(Kit.session().party[2].pokeball, balls[1].number, "a save remembers it")
end

local PARTS = { trees = trees, kurt = kurt, bag = bag, thrown = thrown }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("kurt", only and { setUp, only } or { setUp, trees, kurt, bag, thrown })
