-- Cape Brink's tutor inside Emerald: each of the three moves is taught to the
-- first POKéMON of the team.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/tutors.lua
local S = require("tests.drivers.em_story_util")
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local check = Kit.check

local HOUSE, TUTOR = "FR_TWO_ISLAND_CAPE_BRINK_HOUSE", { x = 4, y = 4 }
local TAUGHT = 0x22DE -- FireRed's 0x2DE, 0x2DF and 0x2E0, moved
local FULL = 255
local ROWS = {
  { "SPECIES_VENUSAUR", "MOVE_FRENZY_PLANT" },
  { "SPECIES_CHARIZARD", "MOVE_BLAST_BURN" },
  { "SPECIES_BLASTOISE", "MOVE_HYDRO_CANNON" },
}

local function knows(mon, name)
  for _, id in ipairs(mon.moves) do
    if id == S.move(name) then return true end
  end
  return false
end

local function tutor()
  for _, person in pairs(require("src.core.game3.objects").list or {}) do
    if person.cellX == TUTOR.x and person.cellY == TUTOR.y then return person end
  end
end

-- He teaches once a visit.
local function teach(i)
  Kit.go("FR_TWO_ISLAND_CAPE_BRINK", 11, 13)
  Kit.go(HOUSE, 4, 6)
  local session, row = Kit.session(), ROWS[i]
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  local mon = S.giveMon(row[1], 60, { "MOVE_TACKLE" })
  mon.friendship, mon.happiness = FULL, FULL
  S.talkTo(Kit.game, S.object(1) or tutor())
  S.settle(Kit.game, { limit = 6000, until_ = function() return knows(mon, row[2]) end })
  check(Kit.finish("b"), "the tutor is done")
  Kit.shot("tutors-" .. i)
  check(knows(mon, row[2]), row[1] .. " learns " .. row[2])
  local flags = require("src.core.game3.scripting.space").store.flags
  check(flags[TAUGHT + i - 1] == true, "and it is written down in Kanto's flags")
end

local function lessons()
  for i = 1, #ROWS do teach(i) end
end

return Kit.run("tutors", { lessons })
