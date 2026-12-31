-- The houses that the player can buy (docs/dev/house-plan.md), as a region
-- read from no game (src/Johto.lua says what each value is): their maps are
-- added to those of the region they are in, by the letters their names begin
-- with.  Celadon City's is open whether Johto is or not.
local folder = (...):gsub("[^.]+$", "")
local CeladonHouse = require(folder .. "CeladonHouse")
local DecorCounter = require(folder .. "DecorCounter")
local HoennBases = require(folder .. "HoennBases")
local HomeClerks = require(folder .. "HomeClerks")
local HomePen = require(folder .. "HomePen")
local HomeYard = require(folder .. "HomeYard")
local Johto = require(folder .. "Johto")
local PlaceBaseYard = require(folder .. "PlaceBaseYard")
local Route40House = require(folder .. "Route40House")

-- `yard` and `home` are files of places; and the first number of what each
-- house keeps in the save: `sold`, what its clerks are hidden with and its
-- `things` (src/HomeThings.lua), its yard's, and those that hide the visitors
-- of its pen.  A new house goes last.
-- From 48 to 79 they are left for other mods.
local HOUSES = {
  { house = CeladonHouse, home = require(folder .. "PlaceCeladonHome"), yard = require(folder .. "PlaceCeladonYard"),
    present = "CELADON_HOME_PRESENT", sold = 1, clerks = 16, works = 8, pen = 92, things = 100, isOpen = true },
  { house = Route40House, home = require(folder .. "PlaceRoute40Home"), yard = require(folder .. "PlaceRoute40Yard"),
    present = "ROUTE_40_HOME_PRESENT", sold = 2, clerks = 32, works = 24, pen = 95, things = 102, isOpen = Johto.open },
}

-- The numbers are the same with Johto closed; its maps are not there.
local flags, vars, places, houses = {}, {}, {}, {}
local visits = { DecorCounter.visit(DecorCounter.CELADON) }
for number, row in ipairs(HOUSES) do
  flags[row.house.SOLD], vars[row.present] = row.sold, number
  HomeClerks.addFlags(flags, row.house.INSIDE, row.clerks, row.things)
  HomeYard.addFlags(flags, row.yard.yard, row.works)
  HomePen.addFlags(flags, row.yard.yard, row.pen)
  if row.isOpen then
    houses[#houses + 1] = row.house
    places[#places + 1] = row.home
    places[#places + 1] = row.yard
    visits[#visits + 1] = row.house.visit
  end
end
-- Hoenn's SECRET BASES, that share theirs.
local BASES = { clerks = 38, works = 80, pen = 87, things = 104 }
HomeClerks.addFlags(flags, HoennBases.HOME, BASES.clerks, BASES.things)
HomeYard.addFlags(flags, PlaceBaseYard.yard, BASES.works)
HomePen.addFlags(flags, PlaceBaseYard.yard, BASES.pen)
places[#places + 1] = PlaceBaseYard
for _, visit in ipairs(HoennBases.visits()) do visits[#visits + 1] = visit end
if Johto.open then visits[#visits + 1] = DecorCounter.visit(DecorCounter.GOLDENROD) end

return {
  id = "homes",
  tag = "homes.",
  mapPrefixes = { "FR_CELADON_HOME", "JO_ROUTE_40_HOME" },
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
  houses = houses, -- src/HouseSale.lua
  places = places,
  visits = visits,
  story = { flags = flags, vars = vars },
}
