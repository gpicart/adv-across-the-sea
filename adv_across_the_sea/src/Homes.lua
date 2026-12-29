-- The houses that the player can buy (docs/dev/house-plan.md), as a region
-- read from no game (src/Johto.lua says what each value is): their maps are
-- added to those of the region they are in, by the letters their names begin
-- with, and are open whether Johto is or not.
local folder = (...):gsub("[^.]+$", "")
local CeladonHouse = require(folder .. "CeladonHouse")
local DecorCounter = require(folder .. "DecorCounter")
local HomeClerks = require(folder .. "HomeClerks")

local CLERKS = 16 -- the first number of what they are hidden with

return {
  id = "homes",
  tag = "homes.",
  mapPrefixes = { "FR_CELADON_HOME" },
  -- Few of each, among numbers that no game uses.
  flags = 0x2F50,
  vars = 0x2FF50,
  mapGroups = 600,
  layouts = 14000,
  lists = 3000,
  sprites = 50000,
  trainers = 16000,
  files = {},
  places = { require(folder .. "PlaceCeladonHome") },
  visits = { CeladonHouse.visit, DecorCounter.visit },
  story = { flags = HomeClerks.addFlags({ [CeladonHouse.SOLD] = 1 }, CeladonHouse.INSIDE, CLERKS),
    vars = { CELADON_HOME_PRESENT = 1 } },
}
