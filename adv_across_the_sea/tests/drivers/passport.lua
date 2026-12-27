-- The passport: both sides, the page that turns between them, the longest
-- name, and a new game's, with nothing in it.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/passport.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local check, equal = Kit.check, Kit.equal

local KANTO_BADGE, HOENN_BADGE, POKEDEX = 0x2820, 0x867, 0x861
local TEAM = { 3, 25, 130, 277, 280, 143 }

local function card() return require("src.ui.game3.trainer_card") end

local function open()
  card().show({ session = Kit.session() })
  Kit.waitFor(function() return card().open end)
end

local function turn(button, half)
  Kit.tap(button, half and 6 or 40)
end

local function empty()
  Kit.session().name = "MWMWMWM"
  open()
  Kit.shot("passport-1-new")
  turn("a")
  equal(card().side, "back", "A turns the page")
  Kit.shot("passport-2-new-back")
  card().close()
end

local function playedFor(hours, minutes)
  local time = Kit.session().playTime
  time.hours, time.minutes = hours, minutes
  Kit.tap("up", 5)
end

local function fill()
  local session, Party = Kit.session(), require("src.core.game3.party")
  session.name, session.money = "BRENDAN", 948250
  Kit.setFlag(POKEDEX)
  playedFor(24, 10)
  for number = 0, 7 do Kit.setFlag(KANTO_BADGE + number) end
  for number = 0, 3 do Kit.setFlag(HOENN_BADGE + number) end
  if Kit.hasJohto() then
    local johto = require("mods.adv_across_the_sea.src.Johto")
    for _, name in ipairs({ "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM" }) do
      Kit.setFlag(johto.flags + johto.story.flags[name .. "_BADGE"])
    end
  end
  session.party = {}
  for _, species in ipairs(TEAM) do Party.giveMon(session, species, 50) end
  for species = 1, 150 do session.dex.caught[species] = true end
end

local function full()
  fill()
  Kit.go("FR_VIRIDIAN_CITY", 26, 27)
  local Hall = require("src.ui.game3.hall_of_fame")
  Hall.start({ session = Kit.session(), dontSave = false, warp = false })
  Hall.close()
  playedFor(131, 7)
  open()
  Kit.shot("passport-3-full")
  turn("a", true)
  Kit.shot("passport-4-turning")
  turn("a", true)
  Kit.shot("passport-5-turning")
  Kit.waitFor(function() return not card()._flip end)
  Kit.shot("passport-6-back")
  Kit.tap("a", 20)
  check(not card().open, "A on the back closes it")
end

-- With everything won.
local function whole()
  if not Kit.hasJohto() then return end
  local johto, session = require("mods.adv_across_the_sea.src.Johto"), Kit.session()
  for _, name in ipairs({ "MINERAL", "GLACIER", "RISING" }) do
    Kit.setFlag(johto.flags + johto.story.flags[name .. "_BADGE"])
  end
  for number = 4, 7 do Kit.setFlag(HOENN_BADGE + number) end
  for species = 1, 251 do session.dex.caught[species] = true end
  session.modData.adv_across_the_sea.leagues = { kanto = "24:10", hoenn = "58:42", johto = "131:07" }
  open()
  Kit.shot("passport-7-whole")
  turn("a")
  Kit.shot("passport-8-whole-back")
  card().close()
end

return Kit.run("passport", { empty, full, whole })
