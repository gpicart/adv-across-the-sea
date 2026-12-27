-- The RADIO of the POKéPAD: the three questions that give it, PROF. OAK's
-- talk and the POKéDEX SHOW at their hours, TEAM ROCKET on the air, and the
-- noise where there is no station.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/onair.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check = Kit.M, Kit.U, Kit.check

local TOWN, TOWER = "JO_GOLDENROD_CITY", "JO_RADIO_TOWER_1F"
local QUESTIONS, LAYER = 4, "adv_radio"
local SPOKEN = 100 -- frames a page takes to be said
local CAUGHT = { 25, 193 } -- PIKACHU and YANMA

local function menu() return require("src.ui.game3.start_menu") end
local function layer() return (M.Stack.top() or {}).id end

-- The hour is Advance Day & Night's when it is there: a stand-in tells ours.
local hour = 15
local function setClock()
  local mods = Kit.game.mods
  local own = mods.mods.adv_across_the_sea
  mods.mods.adv_day = setmetatable({ manifest = { id = "adv_day", version = "1.0.0" } }, { __index = own })
  mods.exports.adv_day = { hour = function() return hour end, minute = function() return 5 end }
end

-- The words that are on the screen.
local function read()
  local font, out = require("src.ui.game3.frlg_font"), {}
  local own = font.draw
  function font.draw(text, ...)
    out[#out + 1] = text
    return own(text, ...)
  end
  M.Stack.top().mod.draw()
  font.draw = own
  return table.concat(out, " ")
end

local function shows(text) check(read():find(text, 1, true) ~= nil, "it reads: " .. text) end

local function hasTile()
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == "radio" then return index end
  end
end

local function pad()
  Kit.finish()
  Kit.tap("start", 30)
end

local function open()
  pad()
  menu().cursor = hasTile()
  U.wait(6)
  Kit.shot("onair-tile")
  Kit.tap("a", 4)
  check(layer() == LAYER, "the RADIO opens")
end

local function close()
  Kit.tap("b", 12)
  check(layer() == "start", "B goes back to the POKéPAD")
  Kit.tap("b", 20)
end

-- Until a page has `text`, whole.
local function hears(text, shot)
  for _ = 1, 60 do
    Kit.tap("a", 2)
    if read():find(text, 1, true) then break end
  end
  shows(text)
  U.wait(SPOKEN)
  Kit.shot(shot)
end

-- Every page of a while fits beside the studio.
local function fits(count)
  for _ = 1, count do
    Kit.tap("a", 2)
    U.wait(1)
  end
  check(layer() == LAYER, "it goes on and on")
end

local function questions()
  setClock()
  J.begin(TOWN, 14, 20)
  pad()
  check(not hasTile(), "no RADIO yet")
  Kit.tap("b", 20)
  Kit.go(TOWER, 13, 8, "up")
  Kit.tap("a", 10)
  for number = 1, QUESTIONS do
    check(Kit.press("a", M.Boxes.isOpen, 40), "question " .. number)
    Kit.shot("onair-question-" .. number)
    Kit.tap(number == 3 and "b" or "a", 20)
  end
  Kit.press("a", function() return J.flag("RADIO_GIVEN") end, 60)
  Kit.shot("onair-given")
  Kit.finish()
  check(J.flag("RADIO_GIVEN"), "the RADIO is given")
end

local function talk()
  Kit.go(TOWN, 14, 20)
  open()
  shows("OAK's POKéMON TALK")
  Kit.shot("onair-talk-1")
  hears("has been", "onair-talk-2")
  hears("MARY: Don't", "onair-talk-3")
  fits(60)
  close()
end

local function show()
  hour = 8
  open()
  shows("POKéDEX SHOW")
  close()
  M.Session.dex.caught = {}
  for _, species in ipairs(CAUGHT) do require("src.core.game3.dex").setCaught(M.Session.dex, species) end
  open()
  hears("Today's", "onair-show-1")
  Kit.tap("a", SPOKEN)
  Kit.shot("onair-show-2")
  fits(60)
  close()
end

local function takeover()
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"), false)
  open()
  shows("On every station")
  hears("boss", "onair-rocket")
  close()
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"))
end

local function noise()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  open()
  shows("NO STATION")
  U.wait(20)
  Kit.shot("onair-noise")
  close()
end

local function saved()
  Kit.saveAndContinue()
  pad()
  check(hasTile(), "the RADIO is still there after CONTINUE")
end

return Kit.run("onair", { questions, talk, show, takeover, noise, saved })
