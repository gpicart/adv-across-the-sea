-- LATIAS in Hoenn and RAIKOU in Kanto, in the same game: whose routes each
-- one walks, meeting it, the Pokedex, closing the game.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/roamers.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal

local RAIKOU, LATIAS = 243, 407
local INIT_ROAMER, KANTO_STARTER, SQUIRTLE = 20000 + 0x129, 0x24031, 1
local VISITED_LITTLEROOT = 0x86F
local Roamer

local function walker() return Kit.session().roamer end
local function species() return walker() and walker().species end

local function begin()
  Roamer = require("src.core.game3.roamer")
  M.Party.giveMon(Kit.session(), 25, 60)
  check(Roamer.initRse(Kit.session(), false), "LATIAS starts to roam")
  check(walker().map:find("^EM_"), "in Hoenn: " .. walker().map)
end

-- As Celio's script does it.
local function letLoose()
  Kit.go("FR_VIRIDIAN_CITY", 20, 20)
  equal(species(), nil, "nobody roams in Kanto yet")
  M.Flags.setVar(M.Space.store, nil, KANTO_STARTER, SQUIRTLE)
  local ctx = { pc = { listKey = "kanto:g3:driver" } }
  require("src.core.game3.scripting.natives").ALLOW["special:" .. INIT_ROAMER](ctx, {})
  equal(species(), RAIKOU, "SQUIRTLE's is RAIKOU")
  equal(walker().level, 50, "at FireRed's level")
end

local function walks()
  local seen, wrong = {}, 0
  for i = 1, 400 do
    Roamer.move(Kit.session(), i % 5 == 0 and "warp" or "connection", "FR_ROUTE_" .. i % 9 + 1)
    seen[walker().map] = true
    if not Kit.game.data.maps[walker().map] or not walker().map:find("^FR_ROUTE_") then wrong = wrong + 1 end
  end
  local count = 0
  for _ in pairs(seen) do count = count + 1 end
  check(wrong == 0 and count >= 20, ("400 moves over %d routes of Kanto, %d elsewhere"):format(count, wrong))
end

local function meet()
  Kit.go("FR_ROUTE_1", 12, 20)
  local Encounters, found = require("src.core.game3.encounters"), nil
  walker().map = "FR_ROUTE_1"
  for _ = 1, 200 do
    local one = Encounters.rollSweetScent("FR_ROUTE_1", "land")
    if one and one.roamer then found = one break end
  end
  check(found and found.species == RAIKOU, "it is met on its route")
  M.Bridge.startWild(M.Runtime._mod, Kit.game, found, {})
  Kit.waitFor(M.Battle.isActive)
  Kit.U.wait(700)
  Kit.shot("roamers-battle")
  M.Battle.getState().enemy.mon.hp = 7
  M.Bridge.finishPending("run")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish()
  check(walker().active and walker().hp == 7, "it leaves with the HP it had: " .. tostring(walker().hp))
  check(walker().map ~= "FR_ROUTE_1" and walker().map:find("^FR_"), "for another route: " .. walker().map)
end

-- The Pokedex's page AREA, for the one with that national number; its first
-- map, where it is marked.
local function areaOf(number, name)
  local screen, session = require("src.ui.game3.rse.pokedex"), Kit.session()
  screen.show(session.dex, { session = session, game = Kit.game })
  Kit.waitFor(function() return screen.active().fn == "mainInput" end)
  local state = screen.active()
  local at = 0 -- the list begins at the first one that was seen
  while state.list.items[at].dexNum ~= number do at = at + 1 end
  while state.selected < at do Kit.tap("down", 12) end
  Kit.tap("a", 120)
  Kit.waitFor(function() return state.fn == "infoInput" end)
  Kit.tap("a", 60)
  Kit.waitFor(function() return state.fn == "areaInput" and state.area and state.area.inputState == 1 end)
  Kit.waitFor(function() return not state.area.glowState.markersInvisible end, 300)
  Kit.shot(name)
  local page = not state.area.unknown and state.area.page.name
  for _ = 1, 6 do if screen.active() then Kit.tap("b", 80) end end
  return page
end

local function closed()
  local raikou = walker().personality
  Kit.saveAndContinue()
  equal(walker().personality, raikou, "the same RAIKOU after closing the game")
  check(walker().map:find("^FR_"), "in Kanto: " .. walker().map)
end

local function home()
  Kit.go("EM_ROUTE101", 10, 10)
  equal(species(), LATIAS, "back in Hoenn, LATIAS")
  check(walker().map:find("^EM_"), "on its routes: " .. walker().map)
  Kit.saveAndContinue()
  equal(species(), LATIAS, "and after closing the game")
  Kit.go("FR_ROUTE_1", 12, 20)
  equal(species(), RAIKOU, "RAIKOU waits in Kanto")
  equal(walker().hp, 7, "as it was left")
end

local function dex()
  require("src.core.game3.scripting.natives").BY_NAME.EnableNationalPokedex()
  Kit.setFlag(VISITED_LITTLEROOT)
  for _, kind in ipairs({ RAIKOU, LATIAS }) do require("src.core.game3.dex").setCaught(Kit.session().dex, kind) end
  equal(areaOf(243, "roamers-area-raikou"), "KANTO", "AREA has RAIKOU in")
  equal(areaOf(380, "roamers-area-latias"), "HOENN", "and LATIAS, from Kanto, in")
end

return Kit.run("roamers", { begin, letLoose, walks, meet, closed, home, dex })
