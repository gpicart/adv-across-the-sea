-- The odd signals of Johto's RADIO: MAHOGANY's, until the hideout is empty,
-- and the one of the RUINS OF ALPH, which goes on through the ruins and brings
-- out the UNOWN that are missing.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/oddsignals.lua
local RadioKit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "radio_kit.lua")
local J, Kit = RadioKit.J, RadioKit.Kit
Kit.onlyJohto()
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local open, close, read = RadioKit.open, RadioKit.close, RadioKit.read

local HALL, UNOWN, TRIES = "JO_RUINS_INNER_CHAMBER", 201, 400
local SPUN = 70 -- frames
local FIRST = 10 -- the letters of the first picture that the player gets here, of eleven

local function heard() return require("src.core.game3.audio").currentMapMusic() end
local crystal = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "lib/crystal_songs.lua")
local function signal()
  return crystal and crystal.RuinsOfAlphRadio or M.Constants.of("emerald").songs.byName.MUS_SEALED_CHAMBER
end

local function setUp()
  J.begin("JO_MAHOGANY_TOWN", 15, 12)
  Kit.setFlag(J.flagId("RADIO_GIVEN"))
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"))
end

local function mahogany()
  open("radio")
  RadioKit.hears("Kreee", "oddsignals", "1-mahogany")
  RadioKit.hears("BALLS", "oddsignals", "1-restless")
  RadioKit.hears("very strong")
  RadioKit.whole(20)
  close()
  Kit.setFlag(J.flagId("HIDEOUT_GONE"))
  open("radio")
  check(not read():find("?????", 1, true), "it ends with the hideout")
  close()
end

local function ruins()
  Kit.go("JO_RUINS_OF_ALPH", 14, 17)
  local own = heard()
  open("radio")
  U.wait(SPUN)
  equal(heard(), signal(), "the signal of the ruins")
  check(read():find("?????", 1, true) ~= nil, "which nobody names")
  Kit.shot("oddsignals-2-ruins")
  close()
  Kit.go(HALL, 9, 17)
  equal(heard(), signal(), "it goes on in the hall")
  Kit.shot("oddsignals-2-hall")
  return own
end

-- With ten of the eleven letters that are free, it is always the other one.
local function calls()
  Kit.setFlag(J.flagId("RUINS_SOLVED_KABUTO"))
  require("src.core.game3.field_semantics").setVar(Kit.session(), "repelSteps", 0)
  local Secrets = require("mods.adv_across_the_sea.src.RuinSecrets")
  local box = require("src.core.game3.storage").ensure(Kit.session()).boxes[1]
  box.mons = box.mons or {}
  for letter = 0, FIRST - 1 do
    box.mons[letter + 1] = { species = UNOWN, level = 5, personality = Secrets.personality(letter, math.random) }
  end
  local encounters, letters = require("src.core.game3.encounters"), {}
  for _ = 1, TRIES do
    local found = encounters.rollLand(HALL)
    found = found and require("src.mods.Runtime").call("encounter.species", function(one) return one end, found,
      { mapId = HALL })
    if found then letters[require("src.core.game3.pokemon").unownLetter(found.personality)] = true end
  end
  equal(next(letters), FIRST, "the missing one comes")
  letters[FIRST] = nil
  equal(next(letters), nil, "and no other")
end

local function away()
  Kit.go("JO_VIOLET_CITY", 20, 20)
  U.wait(SPUN)
  check(heard() ~= signal(), "outside the ruins it is gone")
  open("radio")
  check(not read():find("?????", 1, true), "and the stations are back")
  close()
end

return Kit.run("oddsignals", { setUp, mahogany, ruins, calls, away })
