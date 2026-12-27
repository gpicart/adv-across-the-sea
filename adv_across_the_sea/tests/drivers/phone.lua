-- The POKéPAD's PHONE: nobody in a new game, the contacts of each region
-- with their pictures, calling them, and where there is no signal.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/phone.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local POKEDEX, POKEMON, POKENAV = 0x861, 0x860, 0x862
local LAB = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB"
local ATLAS, ELM = 0x2FF20, 0x30020 -- his story's and Elm's variables
local FIRST_TRAINER, YOUNGSTER = 0, 34 -- of Emerald's list of rematches

local function menu() return require("src.ui.game3.start_menu") end
local function layer() return (M.Stack.top() or {}).id end
local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end
local function setVar(id, value) M.Space.store.vars[id] = value end

local function rowOf(id)
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == id then return index end
  end
end

local function openPhone()
  Kit.finish()
  Kit.tap("start", 30)
  local row = rowOf("phone")
  if not check(row, "the POKéPAD has a PHONE") then return end
  menu().cursor = row
  Kit.tap("a", 20)
  return check(layer() == "adv_phone", "and it opens")
end

local function closePhone()
  Kit.tap("b", 12)
  equal(layer(), "start", "B goes back to the POKéPAD")
  Kit.tap("b", 20)
end

-- A calls who is under the cursor, until they hang up.
local function talk(name, shot)
  Kit.tap("a", 4)
  if not check(call(), "it rings") then return end
  equal(call().name, name, "the box says")
  Kit.waitFor(function() return call().phase == "talk" end, 600)
  U.wait(200)
  if shot then Kit.shot(shot) end
  check(Kit.press("a", function() return not call() end, 200), "and they hang up")
  equal(layer(), "adv_phone", "back on the list")
  U.wait(6)
end

local function newGame()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  Kit.tap("start", 30)
  check(not rowOf("phone"), "a new game has nobody to call")
  Kit.tap("b", 20)
end

local function begin()
  local session = Kit.session()
  for _, flag in ipairs({ POKEDEX, POKEMON }) do Kit.setFlag(flag) end
  for species = 1, 90 do session.dex.seen[species], session.dex.caught[species] = true, species < 41 end
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then
      setVar(row.var(LAB), 6)
      row.setBadge(1)
    end
  end
  setVar(ATLAS, 1)
end

local function kanto()
  openPhone()
  Kit.shot("phone-1-kanto-mom")
  talk("MOM", "phone-1-kanto-mom-talks")
  Kit.shot("phone-1-kanto-mom-heard")
  Kit.tap("down", 10)
  Kit.shot("phone-2-kanto-oak")
  talk("PROF. OAK", "phone-2-kanto-oak-talks")
  Kit.tap("down", 10)
  Kit.shot("phone-3-kanto-atlas")
  talk("ATLAS", "phone-3-kanto-atlas-talks")
  Kit.tap("r", 10)
  Kit.tap("right", 10)
  Kit.shot("phone-3-kanto-alone")
  Kit.tap("a", 10)
  check(not call(), "in a tab with nobody A does nothing")
  closePhone()
end

local function register()
  local session, rematch = Kit.session(), require("src.core.game3.rse.rematch")
  Kit.setFlag(POKENAV)
  for _, name in ipairs({ "FLAG_ADDED_MATCH_CALL_TO_POKENAV", "FLAG_HAS_MATCH_CALL", "FLAG_ENABLE_MOM_MATCH_CALL",
    "FLAG_ENABLE_PROF_BIRCH_MATCH_CALL", "FLAG_ENABLE_RIVAL_MATCH_CALL", "FLAG_ENABLE_NORMAN_MATCH_CALL",
    "FLAG_ENABLE_SCOTT_MATCH_CALL" }) do
    local C = require("src.core.game3.constants").of("emerald")
    local id = C:flag(name)
    if id then Kit.setFlag(id) end
  end
  for trainer = FIRST_TRAINER, YOUNGSTER do
    rematch.setFlag(session, rematch.registeredFlagId(session, trainer), true)
  end
  rematch.set(session, YOUNGSTER, 1)
end

local function hoenn()
  register()
  Kit.go("EM_PETALBURG_CITY", 10, 16)
  openPhone()
  for number = 1, 7 do
    Kit.shot(("phone-4-hoenn-%d"):format(number))
    Kit.tap("down", 10)
  end
  Kit.tap("left", 10)
  for number = 1, 6 do
    Kit.shot(("phone-5-hoenn-road-%d"):format(number))
    Kit.tap("down", 10)
  end
  U.hold(Kit.game, "down", 60)
  U.wait(6)
  Kit.shot("phone-5-hoenn-held")
  Kit.tap("a", 10)
  Kit.shot("phone-5-hoenn-open")
  Kit.tap("left", 10)
  Kit.shot("phone-6-hoenn-battle")
  talk("CALVIN", "phone-6-hoenn-calvin-talks")
  Kit.tap("left", 10)
  Kit.tap("up", 10)
  Kit.shot("phone-6-hoenn-last")
  closePhone()
end

local function johto()
  setVar(ELM, 5)
  Kit.go("JO_NEW_BARK_TOWN", 13, 12)
  openPhone()
  Kit.shot("phone-7-johto-mom")
  Kit.tap("down", 10)
  Kit.shot("phone-7-johto-elm")
  talk("PROF. ELM", "phone-7-johto-elm-talks")
  Kit.tap("right", 10)
  Kit.shot("phone-7-turned")
  closePhone()
end

local function inside()
  Kit.go("JO_PLAYERS_HOUSE_1F", 3, 6)
  openPhone()
  talk("MOM", "phone-8-inside")
  Kit.shot("phone-8-still-news")
  closePhone()
  local x = M.Player.cellX
  Kit.step("right")
  check(M.Player.cellX ~= x, "and the player walks on")
end

return Kit.run("phone", { newGame, begin, kanto, hoenn, Kit.inJohto(johto), Kit.inJohto(inside) })
