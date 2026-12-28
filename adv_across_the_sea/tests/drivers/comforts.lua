-- The small helps of COMFORT by the buttons: a REPEL that ends with others in
-- the bag and with none, the nurses of each region, the alarm of a battle, what
-- trainers pay, and what shops charge.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/comforts.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local REPEL, SUPER = 86, 83
local RATTATA, HURT = 19, 1
local BALL, POTION, MONEY, ONE_BLOCK_DOLL = 4, 13, 50000, 83
local CALVIN, BEN = 318, 89 -- of Route 102 and, in FireRed, of Route 3
local options, Sem, Story, Trainers

local function setOption(key, value)
  for _, row in ipairs(options.ROWS) do
    while row.key == key and options:get(key) ~= value do options:step(row, 1) end
  end
end

-- The mod's own RegionOptions, which its rows of OPTIONS belong to.
local function findOptions()
  local class = require("mods.adv_across_the_sea.src.RegionOptions")
  local pair, start = class.pair, require("src.ui.game3.start_menu")
  function class.pair(self, row)
    options = self
    return pair(self, row)
  end
  start.show({ session = Kit.session(), game = Kit.game })
  start.close(true)
  class.pair = pair
end

local function begin()
  Sem = require("src.core.game3.field_semantics")
  Kit.go("EM_PETALBURG_CITY", 15, 16)
  Kit.finish()
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  M.Party.giveMon(session, RATTATA, 30, nil)
  for _, region in pairs(require("mods.adv_across_the_sea.src.NurseCousins").REGIONS) do
    Kit.setFlag(region.healed) -- with nothing to say of each other
  end
  findOptions()
  equal(options:get("repelAgain") .. " " .. options:get("quickHeal") .. " " .. options:get("lowHpBeep"),
    "on off short", "a new game starts with")
end

local function repelSteps() return tonumber(Sem.getVar(Kit.session(), "repelSteps")) or 0 end

-- The last step of a REPEL.
local function lastStep()
  Kit.go("EM_PETALBURG_CITY", 15, 16)
  Kit.finish()
  Kit.session().repelSteps = 1
  Sem.setVar(Kit.session(), "repelSteps", 1)
  Kit.said = {}
  Kit.step("down")
  check(Kit.waitFor(M.Message.isOpen, 120), "the REPEL ends")
end

local function asks()
  return Kit.press("a", M.Boxes.isOpen, 120)
end

local function repel()
  local bag = Kit.session().bag
  lastStep()
  Kit.finish("a")
  check(not Kit.wasSaid("Use another"), "with none in the bag it asks nothing")
  M.Bag.add(bag, REPEL, 1)
  M.Bag.add(bag, SUPER, 1)
  lastStep()
  check(asks(), "it asks")
  U.wait(20)
  Kit.shot("repel-asks")
  check(Kit.wasSaid("Use another REPEL?"), "for the weakest")
  Kit.tap("b", 40)
  Kit.finish("b")
  check(repelSteps() == 0 and M.Bag.has(bag, REPEL, 1), "B keeps it")
  lastStep()
  asks()
  Kit.tap("a", 60)
  Kit.shot("repel-used")
  Kit.finish("a")
  check(repelSteps() == 100 and not M.Bag.has(bag, REPEL, 1), "A uses it: " .. repelSteps())
  Kit.step("up")
  check(repelSteps() < 100, "and the player walks on: " .. repelSteps())
  setOption("repelAgain", "off")
  lastStep()
  Kit.finish("a")
  check(not Kit.wasSaid("Use another"), "with OFF it asks nothing")
  setOption("repelAgain", "on")
end

local function hurt()
  local mon = Kit.session().party[1]
  mon.hp = HURT
  return mon
end

-- Before the first person of a CENTER, who is its nurse.
local function nurse(map)
  local one = M.Space.ensureBundle().events[map].objects[1]
  Kit.go(map, one.x, one.y + 2, "up")
  Kit.finish()
end

local function heals(name, map)
  nurse(map)
  local mon = hurt()
  setOption("quickHeal", "on")
  Kit.press("a", M.Message.isOpen, 5)
  U.wait(140)
  check(mon.hp == mon.maxHp, name .. ": healed at once, " .. mon.hp)
  check(Kit.wasSaid("There! Your"), name .. ": with one line")
  check(not M.Boxes.isOpen(), name .. ": and no question")
  Kit.shot("nurse-" .. name)
  Kit.finish("a")
  check(not Kit.busy(), name .. ": the player walks on")
  hurt()
  setOption("quickHeal", "off")
  Kit.said = {}
  check(asks() and not Kit.wasSaid("There! Your"), name .. ": with OFF she asks")
  Kit.tap("down", 10) -- Kanto's does not take B for NO
  Kit.tap("a", 60)
  Kit.finish("b")
  check(not M.Boxes.isOpen(), name .. ": the question goes away")
  equal(mon.hp, HURT, name .. ": and NO is NO")
end

local function nurses()
  heals("hoenn", "EM_OLDALE_TOWN_POKEMON_CENTER_1F")
  heals("league", "EM_EVER_GRANDE_CITY_POKEMON_LEAGUE_1F")
  heals("kanto", "FR_VIRIDIAN_CITY_POKEMON_CENTER_1F")
  heals("sevii", "FR_TWO_ISLAND_POKEMON_CENTER_1F")
  if Kit.hasJohto() then heals("johto", "JO_CHERRYGROVE_CENTER") end
end

local function isBeeping() return M.Battle._lowHpSong == true end

-- One battle: the option is read at every moment.
local function beeps()
  Kit.go("EM_ROUTE101", 10, 10)
  Kit.finish()
  hurt()
  setOption("lowHpBeep", "off")
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = RATTATA, level = 2 }, {})
  check(Kit.waitFor(M.Battle.isActive, 600), "a battle")
  U.wait(900)
  check(not isBeeping(), "OFF is silent")
  Kit.shot("beep-battle")
  setOption("lowHpBeep", "always")
  check(Kit.waitFor(isBeeping, 60), "ALWAYS sounds")
  local start = love.timer.getTime()
  while love.timer.getTime() - start < 4 do coroutine.yield() end
  check(isBeeping(), "and goes on after four seconds")
  setOption("lowHpBeep", "short")
  check(Kit.waitFor(function() return not isBeeping() end, 60), "SHORT is over by then")
  U.wait(120)
  check(not isBeeping(), "and stays quiet")
end

-- What the player gets for beating a trainer, and whether the battle says it.
local function paid(number)
  local Prize, said = require("src.core.game3.battle.prize"), nil
  local say, session = Prize.moneyMessage, Kit.session()
  function Prize.moneyMessage(name, amount)
    said = amount
    return say(name, amount)
  end
  session.money = MONEY
  Story.setLevel(session.party[1], 100)
  M.Bridge.start(M.Runtime._mod, Kit.game, Trainers.foeFromId(number), { trainerId = number })
  Kit.waitFor(M.Battle.isActive, 600)
  Story.settle(Kit.game, { limit = 20000 })
  Prize.moneyMessage = say
  equal(said, session.money - MONEY, "the battle says what is paid")
  return session.money - MONEY
end

local function prizes()
  Story, Trainers = require("tests.drivers.em_story_util"), require("src.core.game3.scripting.trainers")
  local kanto = require("mods.adv_across_the_sea.src.Regions")[1].trainers
  for name, number in pairs({ hoenn = CALVIN, kanto = kanto + BEN }) do
    Kit.go("EM_ROUTE102", 10, 10)
    Kit.finish()
    setOption("doubleMoney", "off")
    local once = paid(number)
    setOption("doubleMoney", "on")
    check(once > 0, name .. " pays " .. once)
    equal(paid(number), once * 2, name .. " pays twice as much")
  end
  setOption("doubleMoney", "off")
end

local function shopMenu() return require("src.ui.game3.shop_menu") end

-- Buys the first thing of a shop, and returns what it cost.
local function buy(items, martType, name)
  local shop, session = shopMenu(), Kit.session()
  session.money = MONEY
  shop.show({ session = session, items = items, martType = martType })
  U.wait(20)
  Kit.tap("a", 30)
  Kit.shot("shop-" .. name)
  Kit.press("a", function() return session.money ~= MONEY end, 40)
  Kit.press("b", function() return not shop.open end, 40)
  U.wait(10)
  return MONEY - session.money
end

-- What the bag pays for one.
local function sell(item)
  local shop, session = shopMenu(), Kit.session()
  session.bag, session.money = M.Bag.new(), 0
  M.Bag.add(session.bag, item, 1)
  shop.show({ session = session, items = { BALL } })
  U.wait(20)
  Kit.tap("down", 5)
  Kit.press("a", function() return session.money > 0 end, 60)
  Kit.press("b", function() return not shop.open end, 60)
  U.wait(10)
  return session.money
end

local function shops()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  setOption("halfPrices", "off")
  local ball, sold = buy({ BALL, POTION }, nil, "full"), sell(POTION)
  local doll = buy({ ONE_BLOCK_DOLL }, "DECOR", "doll-full")
  setOption("halfPrices", "on")
  equal(buy({ BALL, POTION }, nil, "half"), ball / 2, "a BALL costs half of " .. ball)
  equal(buy({ ONE_BLOCK_DOLL }, "DECOR", "doll-half"), doll / 2, "and a doll half of " .. doll)
  equal(sell(POTION), sold, "a POTION is bought from the player for the same")
  setOption("screens", "classic")
  equal(buy({ BALL, POTION }, nil, "classic"), ball / 2, "half on the game's own screen")
  setOption("screens", "pokepad")
  setOption("halfPrices", "off")
end

local PARTS = { repel = repel, nurses = nurses, beeps = beeps, prizes = prizes, shops = shops }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("comforts", only and { begin, only } or { begin, repel, nurses, prizes, shops, beeps })
