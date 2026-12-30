-- The houses that the player can buy (docs/dev/house-plan.md), as a region
-- read from no game (src/Johto.lua says what each value is): their maps are
-- added to those of the region they are in, by the letters their names begin
-- with, and are open whether Johto is or not.
local folder = (...):gsub("[^.]+$", "")
local CeladonHouse = require(folder .. "CeladonHouse")
local DecorCounter = require(folder .. "DecorCounter")
local HoennBases = require(folder .. "HoennBases")
local HomeClerks = require(folder .. "HomeClerks")
local HomePen = require(folder .. "HomePen")
local HomeYard = require(folder .. "HomeYard")
local CeladonYard = require(folder .. "PlaceCeladonYard")
local PlaceBaseYard = require(folder .. "PlaceBaseYard")

-- The first number of what the clerks are hidden with, of its things
-- (src/HomeThings.lua), of the yard's, and of those that hide the visitors of
-- its pen.  From 48 to 79 they are left for other mods.
local CLERKS, THINGS, CELADON_YARD, CELADON_PEN = 16, 100, 8, 92
local flags = HomeClerks.addFlags({ [CeladonHouse.SOLD] = 1 }, CeladonHouse.INSIDE, CLERKS, THINGS)
HomeYard.addFlags(flags, CeladonYard.yard, CELADON_YARD)
HomePen.addFlags(flags, CeladonYard.yard, CELADON_PEN)
-- Hoenn's SECRET BASES, that share theirs.
local BASES = { clerks = 38, works = 80, pen = 87, things = 104 }
HomeClerks.addFlags(flags, HoennBases.HOME, BASES.clerks, BASES.things)
HomeYard.addFlags(flags, PlaceBaseYard.yard, BASES.works)
HomePen.addFlags(flags, PlaceBaseYard.yard, BASES.pen)
local visits = { CeladonHouse.visit, DecorCounter.visit }
for _, visit in ipairs(HoennBases.visits()) do visits[#visits + 1] = visit end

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
  specials = 50000,
  sprites = 50000,
  trainers = 16000,
  files = {},
  places = { require(folder .. "PlaceCeladonHome"), CeladonYard, PlaceBaseYard },
  visits = visits,
  story = { flags = flags, vars = { CELADON_HOME_PRESENT = 1 } },
}
