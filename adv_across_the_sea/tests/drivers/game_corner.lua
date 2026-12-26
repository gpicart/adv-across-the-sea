-- Goldenrod City's GAME CORNER by the buttons: coins, a machine, prizes, and
-- the man outside who sells three moves.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/game_corner.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, has = J.Kit, J.has
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal
local CORNER, CITY = "JO_GOLDENROD_GAME_CORNER", "JO_GOLDENROD_CITY"
local COIN_CASE, STILL = 260, 30
local BETTING, SPINNING = 5, 12 -- what Emerald's machine is at
local WOBBUFFET = 202

local function coins(count)
  if count then M.Bag.Coins.set(Kit.session(), count) end
  return M.Bag.Coins.get(Kit.session())
end

local function setUp() J.begin(CITY, 25, 28) end

local function room()
  Kit.shot("door")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == CORNER end, 300)
  U.wait(60)
  Kit.shot("room")
  for i, spot in ipairs({ { 9, 4 }, { 16, 4 }, { 9, 9 }, { 16, 10 } }) do
    Kit.go(CORNER, spot[1], spot[2], "up")
    U.wait(STILL)
    Kit.shot("room-" .. i)
  end
end

-- Up to a counter, and the line of its list that is chosen.
local function choose(x, line, name, more)
  Kit.go(CORNER, x, 4, "up")
  Kit.press("a", M.Boxes.isOpen, 40)
  U.wait(STILL)
  Kit.shot(name)
  for _ = 2, line do Kit.tap("down", 10) end
  Kit.tap("a", 60)
  Kit.shot(name .. "-2")
  if more then more() end
  Kit.finish("a")
end

local function buying()
  Kit.said = {}
  Kit.go(CORNER, 3, 4, "up")
  Kit.tap("a", 60)
  Kit.finish("a")
  check(Kit.wasSaid("COIN CASE"), "nothing is sold without a COIN CASE")
  M.Bag.add(Kit.session().bag, COIN_CASE, 1)
  Kit.session().money = 12000
  choose(3, 1, "coins")
  equal(coins(), 50, "fifty coins")
  choose(3, 2, "coins-more")
  equal(coins(), 550, "five hundred more")
  equal(Kit.session().money, 1000, "for 11000 in all")
  choose(3, 2, "coins-poor")
  equal(coins(), 550, "and no more without money")
end

local function machine() return require("src.ui.game3.rse.slot_machine").active() end

local function playsAt(x, y, way)
  Kit.go(CORNER, x, y, way)
  U.wait(STILL)
  Kit.press("a", machine)
  local core = machine().core
  Kit.waitFor(function() return core.state == BETTING end, 900)
  return core
end

local function spin(core)
  Kit.tap("down", 15)
  Kit.tap("a", 10)
  for _ = 1, 3 do
    Kit.waitFor(function() return core.state == SPINNING end, 600)
    Kit.tap("a", 20)
  end
  Kit.waitFor(function() return core.state == BETTING end, 1500)
end

local function machines()
  coins(100)
  Kit.go(CORNER, 9, 8, "left")
  Kit.step("left")
  Kit.shot("seat")
  local core = playsAt(8, 8, "left")
  for _ = 1, 3 do spin(core) end
  Kit.shot("machine")
  local left = core.coins
  Kit.tap("b", 60)
  Kit.press("a", function() return not machine() end)
  check(Kit.finish("a"), "the machine lets the player go")
  equal(coins(), left, "with what is left")
  coins(0)
  Kit.said = {}
  Kit.go(CORNER, 5, 6, "right")
  Kit.tap("a", 60)
  Kit.finish("a")
  check(Kit.wasSaid("no coins"), "nobody plays without coins")
end

local function prizes()
  coins(7000)
  choose(15, 1, "prize-machines")
  equal(has("ITEM_TM25"), 1, "THUNDER")
  equal(coins(), 1500, "for 5500")
  choose(18, 3, "prize-mons")
  local party = Kit.session().party
  equal(party[#party].species, WOBBUFFET, "WOBBUFFET")
  equal(coins(), 0, "for 1500")
  choose(18, 1, "prize-poor")
  equal(#Kit.session().party, 2, "nothing comes for nothing")
end

local function onDay(weekday, work)
  local date = os.date
  rawset(os, "date", function(format, at)
    local out = date(format, at)
    if type(out) == "table" then out.wday = weekday end
    return out
  end)
  work()
  rawset(os, "date", date)
end

local function street()
  coins(4000)
  J.meet(CITY, "moves")
  Kit.tap("a", 60)
  Kit.shot("moves-before")
  Kit.finish("a")
  equal(coins(), 4000, "nothing before the LEAGUE")
  Kit.setFlag(J.flagId("CHAMPION"))
  onDay(4, function()
    J.meet(CITY, "moves")
    Kit.press("a", M.Boxes.isOpen, 40)
    U.wait(STILL)
    Kit.shot("moves-list")
    Kit.tap("a", 60)
    Kit.finish("a")
  end)
  equal(has("ITEM_TM35"), 1, "FLAMETHROWER on a WEDNESDAY")
  equal(coins(), 0, "for 4000")
end

local PARTS = { room = room, buying = buying, machines = machines, prizes = prizes, street = street }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("game corner", only and { setUp, only } or { setUp, room, buying, machines, prizes, street })
