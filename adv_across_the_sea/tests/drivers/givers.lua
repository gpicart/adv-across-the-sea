-- Who gives the RADIO in Kanto and Hoenn: PROF. OAK with the POKéDEX, MR.
-- STONE with the POKéNAV, what each one says to who has it, the call to a save
-- that was past them, and the other prize of Goldenrod's questions.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/givers.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local LAB, STONES, TOWN = "FR_OAKS_LAB", "EM_RUSTBORO_CITY_DEVON_CORP_3F", "FR_PALLET_TOWN"
local SCENE, PARCEL = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB", "VAR_MAP_SCENE_VIRIDIAN_CITY_MART"
local POKEDEX, POKENAV, OAK = 0x861, 0x862, 4
local READ, LONG, TAPS = 320, 400, 2500

local function given(value)
  if value ~= nil then Kit.setFlag(J.flagId("RADIO_GIVEN"), value) end
  return J.flag("RADIO_GIVEN")
end

local function kanto(name, value)
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "kanto" then M.Space.store.vars[row.var(name)] = value end
  end
end

-- Presses A until `text` is said, and leaves it to be read.
local function hears(text, shot)
  check(Kit.press("a", function() return Kit.wasSaid(text) end, TAPS), "it is said: " .. text)
  U.wait(READ)
  if shot then Kit.shot(shot) end
end

local function toOak()
  Kit.finish()
  kanto(SCENE, 5)
  kanto(PARCEL, 1)
  local oak = Kit.game.data.maps[LAB].objects[OAK]
  Kit.setFlag(oak.flag, false)
  Kit.go(LAB, oak.x, oak.y + 1, "up")
  Kit.said = {}
end

local function oak()
  J.begin("JO_GOLDENROD_CITY", 14, 20)
  Kit.setFlag(POKEDEX, false)
  toOak()
  hears("one more thing", "givers-1-oak")
  hears("received the RADIO", "givers-1-oak-gives")
  hears("stations of its")
  check(given() and Kit.flag(POKEDEX), "PROF. OAK gives the RADIO with the POKéDEX")
  check(Kit.finish("a"), "and his scene goes on to its end")
end

local function oakAgain()
  Kit.setFlag(POKEDEX, false)
  toOak()
  hears("RADIO already", "givers-2-oak-has")
  check(not Kit.wasSaid("received the RADIO"), "not a second one")
  check(Kit.finish("a"), "and he goes on, too")
end

local function stone()
  given(false)
  Kit.said = {}
  Kit.go(STONES, 4, 5, "left") -- where the lift leaves whoever comes
  hears("newest", "givers-3-stone")
  hears("received the RADIO", "givers-3-stone-gives")
  check(Kit.finish("a"), "MR. STONE's scene goes on to its end")
  check(given() and Kit.flag(POKENAV), "he gives it with the POKéNAV")
end

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

local function called()
  local calls = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  given(false)
  kanto(SCENE, 6)
  Kit.go(TOWN, 8, 12)
  calls.own.save:set("calls", { ["kanto.oak.boat"] = 1, ["kanto.atlas.boat"] = 1 })
  calls:open()
  for number = 1, 40 do
    if call() then break end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  if not check(call(), "it rings") then return end
  equal(call().name, "PROF. OAK", "it is him")
  U.wait(LONG)
  Kit.shot("givers-4-call")
  Kit.press("a", function() return not call() end, 120)
  check(given(), "and there is a RADIO")
end

local function questions()
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"))
  J.meet("JO_RADIO_TOWER_1F", "quiz")
  Kit.tap("a", 10)
  for number = 1, 4 do
    check(Kit.press("a", M.Boxes.isOpen, 40), "question " .. number)
    Kit.tap(number == 3 and "b" or "a", 20)
  end
  Kit.said = {}
  hears("have a RADIO already", "givers-5-quiz")
  Kit.finish("a")
  equal(J.has("ITEM_NUGGET"), 1, "a NUGGET for who had one")
  check(J.flag("QUIZ_WON"), "once")
end

return Kit.run("givers", { oak, oakAgain, stone, called, questions })
