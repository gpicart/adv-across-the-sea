-- The old man of Viridian, Teachy TV and the Fame Checker inside Emerald: every
-- lesson to its end, the balls taken from their pocket, and the Fame Checker's
-- people.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/lessons.lua
--
-- DRIVER_SHARDS=2 plays half of the lessons in each run.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check = Kit.U, Kit.M, Kit.check

local KANTO = require("mods.adv_across_the_sea.src.Regions")[1]
local TEACHY_TV, FAME_CHECKER, LESSONS, PEOPLE, FACTS, KNOWN = 366, 363, 4, 16, 6, 2

local OLD_MAN_VAR, HIS_BATTLE, CATCHING = 0x4051, 1, 3
local POTION, POKE_BALL = 13, 4

local function closed() return not M.Stack.top() end

local function use(item, frames)
  local session = Kit.session()
  M.Bag.add(session.bag, item, 1)
  require("src.core.game3.item_use").useField(session, session.bag, item)
  U.wait(frames)
end

local function people()
  local checker = require("src.core.game3.fame_checker")
  for person = 0, PEOPLE - 1 do
    for fact = 0, FACTS - 1 do checker.setFlavorText(person, fact) end
    checker.updatePickState(person, KNOWN)
  end
  use(FAME_CHECKER, 90)
  Kit.shot("lessons-fame-list")
  for _, button in ipairs({ "a", "start", "a" }) do Kit.tap(button, 60) end
  Kit.shot("lessons-fame-person")
  check(Kit.press("b", closed, 30), "the Fame Checker closes")
end

-- What the bag has under its cursor when the lesson takes an item.
local function listenBag()
  local bag, taken = require("src.ui.game3.bag_menu"), {}
  local show = bag.showPokedude
  function bag.showPokedude(own, options)
    local onItem = options.onItem
    options.onItem = function(item)
      taken[#taken + 1] = taken.pocket
      return onItem(item)
    end
    return show(own, options)
  end
  local handle = bag.handleInput
  function bag.handleInput(...)
    if bag._pokedude and not bag._exit then taken.pocket = bag.currentPocket() end
    return handle(...)
  end
  return taken
end

-- One step up in front of the old man, his battle, and what he says after it.
local function lessonOfHis()
  Kit.go("FR_VIRIDIAN_CITY", 22, 9, "up")
  Kit.step("up")
  check(Kit.press("a", M.Battle.isActive, 300), "the old man's battle starts")
  check(Kit.press("a", function() return M.BattleUi._mode == "bag" end, 150), "he opens the bag by himself")
  U.wait(160)
  Kit.shot("lessons-old-man")
  check(Kit.press("a", function() return not M.Battle.isActive() end, 400), "and the battle ends")
  Kit.finish("a")
end

-- The player's things are theirs again after the lesson, with his gift.
local function checkBag(bag)
  Kit.equal(M.Bag.get(bag, POTION), 3, "the player's POTIONS")
  Kit.equal(M.Bag.get(bag, POKE_BALL), 5, "and BALLS")
  Kit.equal(M.Bag.get(bag, TEACHY_TV), 1, "and the TEACHY TV")
end

-- The old man, with the POKeDEX just given; then without his gift, as the
-- version that lost it left the player.
local function oldMan(taken)
  local session = Kit.session()
  M.Party.giveMon(session, 1, 8, "")
  M.Bag.set(session.bag, POTION, 3)
  M.Bag.set(session.bag, POKE_BALL, 5)
  local hp = session.party[1].hp
  M.Space.store.vars[KANTO.vars + OLD_MAN_VAR] = HIS_BATTLE
  lessonOfHis()
  Kit.equal(table.remove(taken), "POKE_BALLS", "he takes the ball from the BALLS")
  check(Kit.wasSaid("WEEDLE was caught") and not Kit.wasSaid("BULBASAUR"), "alone: nobody else fights")
  check(session.party[1].hp == hp and #session.party == 1, "and the player's team is as it was")
  checkBag(session.bag)
  M.Bag.remove(session.bag, TEACHY_TV, 1)
  Kit.go("FR_ROUTE_2", 8, 20)
  lessonOfHis()
  checkBag(session.bag)
end

-- One lesson, with its battle; it ends on the list again.
local function lesson(row)
  local tv = require("src.ui.game3.teachy_tv")
  for _ = 1, LESSONS do Kit.tap("up", 15) end
  for _ = 1, row do Kit.tap("down", 15) end
  Kit.tap("a", 60)
  local pictured, done = false, false
  for _ = 1, 1500 do
    Kit.tap("a", 10)
    if M.Battle._st and tv.suspended and not pictured then
      pictured = true
      U.wait(200)
      Kit.shot("lessons-" .. row)
    end
    done = tv.state == "list" and tv.open and not tv.suspended
    if done then break end
  end
  check(done, "lesson " .. row .. " ends")
end

local function lessons(taken)
  local shard, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
  use(TEACHY_TV, 150)
  for row = 0, LESSONS - 1 do
    if row % of == tonumber(shard) then lesson(row) end
    if row == CATCHING and row % of == tonumber(shard) then
      Kit.equal(taken[#taken], "POKE_BALLS", "the POKe DUDE takes his from the BALLS too")
    end
  end
  check(Kit.press("b", closed, 30), "Teachy TV closes")
end

local taken
return Kit.run("lessons", { function()
  Kit.go("FR_VIRIDIAN_CITY", 26, 27)
  taken = listenBag()
end, function() oldMan(taken) end, people, function() lessons(taken) end })
