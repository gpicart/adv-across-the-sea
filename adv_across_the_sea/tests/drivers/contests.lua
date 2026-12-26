-- CONTESTS with its ribbons, the POKéBLOCK CASE with a POKéMON that eats one,
-- and the sign with the name of a place, on the POKéPAD.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/contests.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local STAGE = { "FR_PALLET_TOWN", 8, 12 }
local PLACES = { { "FR_PALLET_TOWN", 8, 12, "town" }, { "FR_ROUTE_1", 8, 8, "route" },
  { "EM_SLATEPORT_CITY", 20, 20, "city" },
  { "FR_VIRIDIAN_FOREST", 28, 50, "forest" },
  { "EM_GRANITE_CAVE_1F", 30, 12, "cave" }, { "EM_ROUTE105", 10, 10, "sea" } }
local PIKACHU, MARILL, MILOTIC, WIGGLYTUFF = 25, 183, 329, 40
local POKENAV = 0x862
-- Four of each kind of CONTEST, and one of the others.
local ALL_RIBBONS = 2 ^ 27 - 2 ^ 15 + 4 * 4681
local MODEST, ADAMANT = 15, 3 -- one likes DRY, and the other does not
local BLOCKS = { { 1, 24, 0, 0, 0, 0, 20 }, { 2, 0, 31, 0, 0, 0, 21 }, { 9, 0, 18, 0, 0, 0, 25 },
  { 14, 60, 40, 0, 0, 0, 18 },
  { 5, 0, 0, 0, 0, 12, 30 }, { 4, 0, 0, 0, 14, 0, 22 },
  { 6, 0, 20, 0, 0, 20, 19 }, { 12, 2, 2, 2, 0, 0, 80 } }

local function ui(name) return require("src.ui.game3." .. name) end
local function engine(name) return require("src.core.game3." .. name) end
local function onTop() return (ui("stack").top() or {}).id end

local function setup()
  local session = Kit.session()
  Kit.go(unpack(STAGE))
  for _, row in ipairs({ { MILOTIC, 60 }, { PIKACHU, 40 }, { MARILL, 12 } }) do
    M.Party.giveMon(session, row[1], row[2])
  end
  session.party[1].contest = { cool = 40, beauty = 255, cute = 90, smart = 60, tough = 20, sheen = 200 }
  session.party[2].contest = { cool = 120, beauty = 30, cute = 180, smart = 10, tough = 75, sheen = 90 }
  session.party[1].ribbons = ALL_RIBBONS
  session.party[2].ribbons = 2 ^ 15 + 3
  session.party[2].markings = 5
  session.party[1].personality = 25 * 1000 + MODEST
  session.party[3].personality = 25 * 1000 + ADAMANT
  local own = engine("rse.pokeblock")
  own.clearAll(session)
  for _, block in ipairs(BLOCKS) do own.add(session, own.new(block)) end
end

-- One in a box, better than the team at CUTE.
local function boxed()
  local session = Kit.session()
  M.Party.giveMon(session, WIGGLYTUFF, 30)
  local mon = table.remove(session.party)
  mon.contest = { cool = 0, beauty = 0, cute = 250, smart = 0, tough = 0, sheen = 255 }
  session.storage.boxes[3].mons = session.storage.boxes[3].mons or {}
  session.storage.boxes[3].mons[4] = mon
end

local function openContests()
  Kit.setFlag(POKENAV)
  Kit.tap("start", 30)
  local menu = ui("start_menu")
  for _, row in ipairs(menu.ENTRIES) do
    if row.id == "contests" then
      row.onSelect()
      U.wait(40)
      return true
    end
  end
  return false
end

local function contests()
  check(openContests(), "with the POKéNAV there is CONTESTS")
  equal(onTop(), "adv_contests", "which is a page of the POKéPAD")
  Kit.shot("contests-1-team")
  Kit.tap("down", 30)
  Kit.shot("contests-2-second")
  Kit.tap("right", 30)
  Kit.shot("contests-3-cool")
  Kit.tap("r", 30)
  Kit.tap("right", 30)
  Kit.shot("contests-4-cute")
  Kit.tap("a", 10)
  Kit.tap("right", 6)
  Kit.tap("a", 6)
  Kit.shot("contests-5-marks")
  equal(Kit.session().storage.boxes[3].mons[4].markings, 2, "A marks the best at CUTE")
  Kit.tap("b", 6)
end

local function ribbons()
  Kit.tap("left", 6)
  Kit.tap("left", 6)
  Kit.tap("left", 6)
  Kit.tap("left", 30)
  Kit.shot("ribbons-1-all")
  Kit.tap("down", 30)
  Kit.shot("ribbons-2-few")
  Kit.tap("up", 6)
  Kit.tap("a", 10)
  Kit.shot("ribbons-3-first")
  Kit.tap("down", 6)
  Kit.tap("down", 6)
  for _ = 1, 7 do Kit.tap("right", 6) end
  Kit.shot("ribbons-4-other")
  Kit.tap("b", 6)
  equal(onTop(), "adv_contests", "B leaves the ribbons")
  Kit.tap("b", 20)
  check(onTop() ~= "adv_contests", "and again the page")
  Kit.tap("b", 30)
end

local function case()
  local own, session, menu = engine("rse.pokeblock"), Kit.session(), ui("rse.pokeblock_case")
  own.openCase(session, {})
  U.wait(30)
  Kit.shot("case-1-list")
  Kit.tap("up", 10)
  equal(menu.saved.scroll + menu.saved.row, #BLOCKS - 1, "up goes to the last block")
  Kit.shot("case-2-last")
  Kit.tap("down", 10)
  Kit.tap("select", 10)
  Kit.tap("down", 6)
  Kit.tap("down", 6)
  Kit.shot("case-3-moving")
  Kit.tap("a", 10)
  equal(own.get(session, 2).color, BLOCKS[1][1], "the first is now the third")
  equal(menu.saved.scroll + menu.saved.row, 2, "with the cursor on it")
  Kit.tap("up", 6)
  Kit.tap("a", 10)
  Kit.shot("case-4-actions")
  Kit.tap("right", 6)
  Kit.tap("a", 20)
  Kit.waitFor(function() return menu._st.phase == "toss_yesno" end, 300)
  Kit.shot("case-5-toss")
  Kit.tap("a", 10)
  Kit.waitFor(function() return not menu._st.printer or not menu._st.printer:isActive() end, 300)
  U.wait(5)
  Kit.shot("case-6-tossed")
  Kit.press("a", function() return menu._st.phase == "list" end, 60)
  equal(own.count(session), #BLOCKS - 1, "one is thrown away")
end

local function feed()
  local own, session, use = engine("rse.pokeblock"), Kit.session(), ui("rse.use_pokeblock")
  local before = own.count(session)
  Kit.tap("up", 10)
  Kit.tap("a", 10)
  Kit.tap("a", 20)
  Kit.waitFor(function() return use.open and use._st.state == "input" end, 300)
  Kit.shot("feed-1-who")
  Kit.tap("up", 30)
  Kit.waitFor(function() return use._st.state == "input" end, 100)
  equal(use._st.sel, 2, "up from the first goes to the last")
  Kit.shot("feed-2-last")
  Kit.tap("a", 10)
  Kit.shot("feed-3-sure")
  Kit.tap("a", 20)
  Kit.press("a", function() return use.open and use._st.state == "results_wait" and use._st.fade == 0 end, 900)
  Kit.shot("feed-4-back")
  Kit.tap("a", 6)
  Kit.waitFor(function() return use._st.state == "results_text" end, 300)
  Kit.shot("feed-5-up")
  Kit.press("a", function() return not use.open end, 60)
  U.wait(30)
  check(ui("rse.pokeblock_case").open, "back to the CASE")
  equal(own.count(session), before - 1, "with one less")
  Kit.shot("feed-6-case")
  Kit.tap("b", 30)
  check(not ui("rse.pokeblock_case").open, "B leaves it")
end

local function empty()
  local own, session = engine("rse.pokeblock"), Kit.session()
  own.clearAll(session)
  own.openCase(session, {})
  U.wait(30)
  Kit.shot("case-7-empty")
  Kit.tap("down", 6)
  Kit.tap("b", 30)
  check(not ui("rse.pokeblock_case").open, "an empty one opens and closes")
end

local function signs()
  local sign = ui("map_name_popup")
  for _, place in ipairs(PLACES) do
    if check(Kit.go(place[1], place[2], place[3]), "to " .. place[1]) then
      sign.dismiss()
      sign.show(engine("map")._def)
      Kit.waitFor(function() return sign.Rse.task and sign.Rse.task.state == 1 end, 200)
      Kit.shot("sign-" .. place[4])
    end
  end
  sign.dismiss()
end

-- From the bag, over it, and back to it.
local function fromBag()
  local own, session, bag = engine("rse.pokeblock"), Kit.session(), ui("bag_menu")
  for _, block in ipairs(BLOCKS) do own.add(session, own.new(block)) end
  M.Bag.add(session.bag, 273, 1)
  bag.show(session.bag, { session = session, pocket = "KEY_ITEMS" })
  U.wait(30)
  Kit.shot("case-8-bag")
  Kit.tap("a", 20)
  Kit.shot("case-8-bag-use")
  Kit.tap("a", 20)
  U.wait(30)
  Kit.shot("case-8-from-the-bag")
  check(ui("rse.pokeblock_case").open, "the bag opens the CASE")
  Kit.tap("b", 40)
  check(not ui("rse.pokeblock_case").open, "which B leaves")
  Kit.press("b", function() return not ui("stack").busy() end, 20)
end

-- As Hoenn's Safari Zone asks for one in a battle.
local function battle()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = MARILL, level = 5 }, {})
  Kit.press("a", function() return M.Battle.isActive() and M.Battle._phase == "command" end, 400)
  local thrown
  engine("rse.pokeblock").chooseForBattle(Kit.session(), function(block) thrown = block end)
  M.Battle._phase = "safari_pokeblock"
  U.wait(20)
  Kit.shot("case-9-battle")
  Kit.tap("a", 10)
  Kit.shot("case-9-battle-use")
  Kit.tap("a", 30)
  check(thrown and thrown.color == BLOCKS[1][1], "the one chosen is thrown")
  M.Battle._phase = "command"
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end, 900)
  Kit.finish()
end

local function classic()
  local ctx, row = { game = Kit.game, options = Kit.session().options }, nil
  for _, each in ipairs(ui("option_rows").build(ctx)) do
    if each.id == "adv_across_the_sea.screens" then row = each end
  end
  row.step(ctx, 1)
  engine("rse.pokeblock").openCase(Kit.session(), {})
  U.wait(40)
  Kit.shot("classic-case")
  Kit.tap("b", 60)
  check(openContests(), "CLASSIC has CONTESTS")
  equal(onTop(), "rse_pokenav", "which is the game's own")
  Kit.press("b", function() return onTop() ~= "rse_pokenav" end, 80)
  Kit.press("b", function() return not ui("stack").busy() end, 20)
  ui("map_name_popup").show(engine("map")._def)
  U.wait(90)
  Kit.shot("classic-sign")
  row.step(ctx, 1)
end

return Kit.run("contests", { setup, boxed, contests, ribbons, case, feed, empty, fromBag, signs, classic, battle })
