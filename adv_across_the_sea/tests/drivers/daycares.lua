-- The DAY-CAREs of Kanto, Hoenn and Johto: their people give a number when they are
-- talked to, each region keeps its own POKéMON, the PHONE says how they are,
-- and an EGG makes it ring.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/daycares.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local PIKACHU, DITTO, EEVEE, BULBASAUR = 25, 132, 133, 1
local FOUR, INSIDE, ROUTE5 = "FR_FOUR_ISLAND", "FR_FOUR_ISLAND_POKEMON_DAY_CARE", "FR_ROUTE_5_POKEMON_DAY_CARE"
local ROUTE34 = "JO_ROUTE_34"
local LAB = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB"
local LONGEST = 256 * 40 -- steps, more than enough for an EGG

local calls, kanto, hoenn
local function dayCare() return require("src.core.game3.daycare") end
local function menu() return require("src.ui.game3.start_menu") end
local function layer() return (M.Stack.top() or {}).id end
local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end
local function count() return dayCare().count(dayCare().stateOf(Kit.session())) end

local function setup()
  calls = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  if calls.own.radio then calls.own.radio.give() end -- nobody calls about it
  calls.list = {}
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then kanto = row elseif row.id == "hoenn" then hoenn = row end
  end
  for _, name in ipairs({ "FLAG_SYS_POKEDEX_GET", "FLAG_SYS_POKEMON_GET", "FLAG_SYS_POKENAV_GET" }) do
    Kit.setFlag(hoenn.flag(name))
  end
  M.Space.store.vars[kanto.var(LAB)] = 6
  for _, one in ipairs({ EEVEE, PIKACHU, DITTO, BULBASAUR }) do M.Party.giveMon(Kit.session(), one, 20) end
end

-- Talks to whoever is in front, saying no to all, and tells whether the
-- number was given.
local function talk(shot)
  Kit.tap("a", 30)
  local given = Kit.press("b", function()
    return Kit.wasSaid("number is now in the") or not Kit.busy()
  end, 200) and Kit.wasSaid("number is now in the")
  if shot and given then
    U.wait(90)
    Kit.shot(shot)
  end
  U.wait(20)
  Kit.finish()
  return given
end

local function numbers()
  Kit.go(ROUTE5, 4, 5, "up")
  check(talk("daycares-1-number"), "ROUTE 5's man gives his number")
  Kit.go(ROUTE5, 4, 5, "up")
  check(not talk(), "once")
  Kit.go(INSIDE, 2, 4, "up")
  check(talk(), "and so do they on FOUR ISLAND")
  local x, y = M.Player.cellX, M.Player.cellY
  Kit.step("down")
  check(M.Player.cellX ~= x or M.Player.cellY ~= y, "the player walks on")
end

local function leave()
  local session = Kit.session()
  dayCare().depositRoute5(session, 1)
  dayCare().deposit(session, 1)
  dayCare().deposit(session, 1)
  equal(count(), 2, "two of them on FOUR ISLAND")
end

local function openPhone()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == "phone" then menu().cursor = index end
  end
  Kit.tap("a", 20)
  return check(layer() == "adv_phone", "the PHONE opens")
end

local function closePhone()
  Kit.tap("b", 12)
  Kit.tap("b", 20)
end

-- Calls who is under the cursor; a picture of every page.
local function phoneCall(shot)
  Kit.tap("a", 4)
  if not check(Kit.waitFor(function() return call() and call().phase == "talk" end, 600), "it rings") then return end
  equal(call().name, "DAY-CARE MAN", "the tab says")
  for page = 1, 6 do
    U.wait(160)
    if not call() then break end
    Kit.shot(shot .. "-" .. page)
    Kit.tap("a", 6)
  end
  check(Kit.press("a", function() return not call() end, 60), "and hangs up")
  U.wait(6)
end

local function phone()
  dayCare().route5Of(Kit.session()).steps = 2600
  dayCare().stateOf(Kit.session()).steps = { 5200, 3900 }
  Kit.go(FOUR, 18, 21)
  Kit.finish()
  openPhone()
  for _ = 1, 2 do Kit.tap("down", 10) end
  Kit.shot("daycares-2-route5")
  phoneCall("daycares-2-route5-says")
  Kit.tap("down", 10)
  phoneCall("daycares-3-four-says")
  closePhone()
end

-- Steps of the engine until an EGG comes, with the player in `where`.
local function untilEgg(flag)
  for _ = 1, LONGEST do
    dayCare().step(Kit.session())
    if Kit.flag(flag) then return true end
  end
  return false
end

local function ring(shot)
  calls.steps = calls.GAP - 2
  for number = 1, 8 do
    if call() then break end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  if not check(call(), "the DAY-CARE calls") then return end
  Kit.waitFor(function() return call().phase == "talk" end, 900)
  U.wait(160)
  Kit.shot(shot)
  Kit.press("a", function() return not call() end, 120)
  Kit.finish()
end

local function apart()
  local session = Kit.session()
  Kit.setFlag(hoenn.flag("FLAG_ADDED_MATCH_CALL_TO_POKENAV"))
  Kit.setFlag(hoenn.flag("FLAG_HAS_MATCH_CALL"))
  Kit.go("EM_ROUTE117", 47, 6, "up")
  equal(count(), 0, "nobody in Hoenn's")
  Kit.go("EM_ROUTE117_POKEMON_DAY_CARE", 2, 4, "up")
  check(talk(), "ROUTE 117's give their number")
  check(untilEgg(kanto.flag("FLAG_PENDING_DAYCARE_EGG")), "an EGG in Kanto, from Hoenn")
  check(not Kit.flag(hoenn.flag("FLAG_PENDING_DAYCARE_EGG")), "and not in Hoenn")
  equal(#session.party, 1, "the party is as it was")
  Kit.go("EM_ROUTE117", 47, 8)
  calls.steps = calls.GAP - 2
  for _, way in ipairs({ "left", "right", "left", "right" }) do Kit.step(way) end
  check(not call(), "Kanto's does not ring here")
end

local function egg()
  Kit.saveAndContinue()
  Kit.go(FOUR, 18, 21)
  Kit.finish()
  equal(count(), 2, "they are there after CONTINUE")
  openPhone()
  for _ = 1, 3 do Kit.tap("down", 10) end
  Kit.shot("daycares-4-news")
  closePhone()
  ring("daycares-5-egg")
  calls.steps = calls.GAP - 2
  for _, way in ipairs({ "left", "right", "left", "right" }) do Kit.step(way) end
  check(not call(), "once")
  Kit.go(FOUR, 16, 15, "up") -- he comes out to meet the player
  Kit.shot("daycares-6-man")
  Kit.tap("a", 20)
  local party = Kit.session().party
  check(Kit.press("a", function() return #party == 2 end, 120), "the man gives the EGG")
  check(party[2] and party[2].isEgg, "which is one")
  Kit.finish()
  Kit.step("down")
  check(not Kit.flag(kanto.flag("FLAG_PENDING_DAYCARE_EGG")), "and no other waits")
end

local function hoennPhone()
  Kit.go("EM_ROUTE117", 47, 8)
  Kit.finish()
  openPhone()
  Kit.shot("daycares-7-hoenn")
  closePhone()
end

-- ROUTE 34's man has FOUR ISLAND's words, but his own POKéMON.
local function johto()
  local session, story = Kit.session(), require("mods.adv_across_the_sea.src.Johto")
  M.Flags.setVar(M.Space.store, nil, story.vars + story.story.vars.ELM, 5) -- the errand is done
  require("src.core.game3.field_semantics").setVar(session, "repelSteps", 60000)
  Kit.go("JO_DAY_CARE", 2, 4, "up")
  check(talk(), "ROUTE 34's give their number")
  equal(count(), 0, "nobody in Johto's")
  for _, one in ipairs({ PIKACHU, DITTO }) do M.Party.giveMon(session, one, 20) end
  for _ = 1, 2 do dayCare().deposit(session, #session.party) end
  check(untilEgg(kanto.flag("FLAG_PENDING_DAYCARE_EGG")), "an EGG in Johto")
  Kit.go(ROUTE34, 24, 17)
  Kit.finish()
  openPhone()
  for _ = 1, 2 do Kit.tap("down", 10) end
  Kit.shot("daycares-8-johto")
  closePhone()
  ring("daycares-9-johto-egg")
  Kit.setFlag(story.flags + story.story.flags.ODD_EGG_GIVEN)
  Kit.go(ROUTE34, 23, 17, "up")
  Kit.shot("daycares-9-johto-man")
  Kit.tap("a", 20)
  local before = #session.party
  check(Kit.press("a", function() return #session.party > before end, 120), "ROUTE 34's man gives the EGG")
  Kit.finish()
  Kit.shot("daycares-9-johto-after")
end

return Kit.run("daycares", { setup, numbers, leave, phone, apart, egg, hoennPhone, Kit.inJohto(johto) })
