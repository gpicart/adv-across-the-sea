-- RAIKOU and ENTEI on Johto's roads: they wake up, run, are met in the tall
-- grass, leave, are caught, and TODAY and the TIN TOWER know of it.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/beasts.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag = J.Kit, J.flag
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal
local ROAD, TOWER = "JO_ROUTE_37", "JO_TIN_TOWER_1F"
local RAIKOU, ENTEI, LATIAS = 243, 244, 407
local GRASS = { 11, 3 }
local STILL = 30 -- frames for a picture to settle
local Roamer

local function setUp()
  J.begin("JO_BURNED_TOWER_B1F", 14, 11)
  Roamer = require("src.core.game3.roamer")
end

local function walker() return Kit.session().roamer end

-- The other one, whom the engine does not know of.
local function waiting() return Kit.session().modData.adv_across_the_sea.roamingPack[1] end

local function wake()
  equal(walker(), nil, "nobody runs in Johto yet")
  Kit.step("up")
  Kit.finish("a")
  Kit.waitFor(function() return flag("BEASTS_GONE") end, 1200)
  Kit.finish("a")
  J.setVar("BEASTS", 2)
  Kit.go("JO_ECRUTEAK_CITY", 20, 20)
  local one, other = walker(), waiting()
  check(one and other, "both are loose")
  equal(one.species + other.species, RAIKOU + ENTEI, "RAIKOU and ENTEI")
  equal(one.level .. " " .. other.level, "40 40", "at Lv 40")
end

local function run()
  local seen, count, wrong = {}, 0, 0
  for i = 1, 400 do
    Roamer.move(Kit.session(), i % 5 == 0 and "warp" or "connection", "JO_ROUTE_" .. 29 + i % 18)
    for _, one in ipairs({ walker(), waiting() }) do
      if not Kit.game.data.maps[one.map] or not one.map:find("^JO_ROUTE_") then wrong = wrong + 1 end
      if not seen[one.map] then seen[one.map], count = true, count + 1 end
    end
  end
  check(wrong == 0 and count >= 14, ("400 moves over %d roads, %d elsewhere"):format(count, wrong))
end

-- They run until the one is on the road where the player is.
local function comes(species)
  for _ = 1, 5000 do
    if walker().map == ROAD and walker().species == species then return true end
    Roamer.move(Kit.session(), "warp", ROAD)
  end
end

local function meet(species, shot)
  Kit.finish()
  check(comes(species), "it runs into the player's road")
  local Encounters, found = require("src.core.game3.encounters"), nil
  for _ = 1, 400 do
    local one = Encounters.rollSweetScent(ROAD, "land")
    if one and one.roamer then found = one break end
  end
  check(found and found.species == species, "it is met there")
  M.Bridge.startWild(M.Runtime._mod, Kit.game, found, {})
  Kit.waitFor(M.Battle.isActive)
  U.wait(700)
  Kit.shot(shot)
end

local function over(result)
  M.Bridge.finishPending(result)
  Kit.waitFor(function() return not M.Battle.isActive() end)
  U.wait(120)
  Kit.finish()
end

local function today(name)
  local menu = require("src.ui.game3.start_menu")
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu.ENTRIES) do
    if entry.id == "today" then menu.cursor = index end
  end
  U.wait(4)
  Kit.tap("a", 20)
  Kit.tap("down", 10) -- after the FRUIT TREES
  Kit.shot(name)
  Kit.tap("a", 20)
  Kit.shot(name .. "-each")
  for _ = 1, 4 do Kit.tap("b", 20) end
end

local function met()
  Kit.go(ROAD, GRASS[1], GRASS[2], "down")
  meet(RAIKOU, "raikou")
  M.Battle.getState().enemy.mon.hp = 7
  over("run")
  local raikou = walker().species == RAIKOU and walker() or waiting()
  check(raikou.active and raikou.hp == 7 and raikou.met, "RAIKOU leaves with the HP it had")
  check(raikou.map ~= ROAD, "for another road: " .. raikou.map)
  Kit.saveAndContinue()
  equal(walker().species + waiting().species, RAIKOU + ENTEI, "a save has both")
  today("today-met")
end

local function gone()
  Kit.go(ROAD, GRASS[1], GRASS[2], "down")
  meet(ENTEI, "entei")
  over("caught")
  check(flag("ENTEI_OFF_TIN") and not flag("RAIKOU_OFF_TIN"), "ENTEI does not run anymore")
  equal(walker().species, RAIKOU, "and RAIKOU does")
  Kit.go(ROAD, GRASS[1], GRASS[2], "down")
  U.wait(60)
  today("today-one")
end

local function others()
  Kit.go("EM_ROUTE101", 10, 10)
  equal(walker(), nil, "they stay in Johto")
  check(Roamer.initRse(Kit.session(), false), "LATIAS starts to roam in Hoenn")
  equal(walker().species, LATIAS, "on its own")
  Kit.go("JO_ECRUTEAK_CITY", 20, 20)
  equal(walker().species, RAIKOU, "RAIKOU waits in Johto")
end

local function tower()
  Kit.go(TOWER, 7, 16, "up")
  U.wait(STILL)
  Kit.shot("tower")
end

return Kit.run("beasts", { setUp, wake, run, met, gone, others, tower })
