-- Hoenn's RADIO by the buttons, with the game's own tables: GABBY and TY's
-- news with all there can be to tell, PROF. BIRCH's FIELD NOTES and the five
-- kinds of CONTEST HOUR.  Every page fits beside the studio.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/hoennair.lua
local RadioKit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "radio_kit.lua")
local J, Kit = RadioKit.J, RadioKit.Kit
local M = Kit.M

local KINDS = { "COOL", "BEAUTY", "CUTE", "SMART", "TOUGH" }

local TOWN = "EM_OLDALE_TOWN"
local open, close, whole, tune = RadioKit.open, RadioKit.close, RadioKit.whole, RadioKit.tune
local hoenn

local function hears(text, shot) RadioKit.hears(text, "hoennair", shot) end

local function setUp()
  J.begin("JO_GOLDENROD_CITY", 14, 20)
  Kit.setFlag(J.flagId("RADIO_GIVEN"))
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "hoenn" then hoenn = row end
  end
  Kit.go(TOWN, 8, 9)
end

local function quietDay()
  Kit.session().outbreak = nil
  open("radio")
  hears("HOENN ON AIR", "1-gabby")
  RadioKit.sounds("MUS_ENCOUNTER_INTERVIEWER")
  hears("SHOAL CAVE", "1-tide")
  hears("DEWFORD", "1-trend")
  whole(40)
  close()
  RadioKit.sounds("MUS_OLDALE")
end

-- A sale today and another one to come, an outbreak, the island and BADGES.
local function fullDay()
  local tv, session = require("src.core.game3.rse.tv"), Kit.session()
  local species = M.Constants.of(require("src.core.GameVersion").get()).species.byName.SPECIES_SURSKIT
  session.outbreak = { species = species, map = "EM_ROUTE_102" }
  local news = tv.state(session).pokeNews
  news[0] = { kind = tv.POKENEWS_LILYCOVE, state = tv.POKENEWS_STATE_ACTIVE, dayCountdown = 0 }
  news[1] = { kind = tv.POKENEWS_SLATEPORT, state = tv.POKENEWS_STATE_UPCOMING, dayCountdown = 2 }
  local natives = require("src.core.game3.scripting.natives_field_rse")
  local isPresent = natives.isMirageIslandPresent
  function natives.isMirageIslandPresent() return true end
  for number = 1, 3 do hoenn.setBadge(number) end
  open("radio")
  hears("SURSKIT", "2-outbreak")
  hears("island off")
  hears("Today there's", "2-sale")
  hears("In 2 days")
  hears("3 BADGES", "2-player")
  whole(60)
  close()
  natives.isMirageIslandPresent = isPresent
end

local function birch()
  open("radio")
  tune("FIELD NOTES")
  RadioKit.sounds("MUS_BIRCH_LAB")
  hears("FIELD NOTES", "3-birch")
  hears("I can see", "3-sees")
  whole(150)
  close()
end

local function contests()
  open("radio")
  tune("CONTEST HOUR")
  RadioKit.sounds("MUS_CONTEST_LOBBY")
  for number, kind in ipairs(KINDS) do
    hears("the " .. kind, "4-" .. number)
    hears("POKéBLOCKs", "4-" .. number .. "-block")
    hears("hearts!", "4-" .. number .. "-move")
    hears("those two")
  end
  whole(100)
  close()
end

return Kit.run("hoennair", { setUp, quietDay, fullDay, birch, contests })
