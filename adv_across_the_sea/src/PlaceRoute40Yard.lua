-- The yard behind the house of Route 40 (docs/dev/house-plan.md), painted in
-- Porymap by gpicart.  The house is in front, and the beach behind it: its
-- back door is under the roof, at the mat.
local folder = (...):gsub("[^.]+$", "")
local HomePen = require(folder .. "HomePen")
local HomeYard = require(folder .. "HomeYard")
local painted = require(folder .. "PaintedRoute40Yard")

local HOME, BACK_DOOR = "JO_ROUTE_40_HOME", 2
local YARD = {
  key = "ROUTE_40_YARD", home = HOME, first = 102, gardener = { 9, 5, "left" }, pail = { 9, 11 },
  beds = { { 3, 4 }, { 5, 4 }, { 7, 4 }, { 3, 6 }, { 5, 6 }, { 7, 6 }, { 3, 8 }, { 5, 8 }, { 7, 8 }, { 3, 10 },
    { 5, 10 }, { 7, 10 } },
  pen = { list = "johto", spots = { { 17, 8 }, { 19, 5 }, { 16, 10 } }, honey = { { 17, 6 }, { 18, 6 } },
    sign = { 13, 6 } },
}

return {
  id = HOME .. "_YARD", mapType = 3, unnamed = true, song = "MUS_RG_ROUTE24", border = "w", connections = {},
  woods = { rows = 19, odd = true },
  painted = painted, things = painted.things, yard = YARD,
  -- The mat, and where who comes out is: before it, as on it the roof hides their feet.
  doors = { { 11, 14, "down", to = HOME, at = BACK_DOOR }, { 12, 14, "down", to = HOME, at = BACK_DOOR },
    { 11, 13, "landing", to = HOME, at = BACK_DOOR } },
  people = HomePen.addPeople(HomeYard.people(YARD), YARD),
  arrives = HomeYard.arrives(YARD),
  signs = HomePen.addSigns({}, YARD),
}
