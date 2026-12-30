-- The yard behind the house of Celadon City (docs/dev/house-plan.md), painted
-- in Porymap by gpicart.  The house is in front: its back door is under the
-- roof, at the mat.
local folder = (...):gsub("[^.]+$", "")
local HomePen = require(folder .. "HomePen")
local HomeYard = require(folder .. "HomeYard")
local painted = require(folder .. "PaintedCeladonYard")

local HOME, BACK_DOOR = "FR_CELADON_HOME", 2
local YARD = {
  key = "CELADON_YARD", home = HOME, first = 90, gardener = { 14, 5, "right" }, pail = { 14, 11 },
  beds = { { 16, 4 }, { 18, 4 }, { 20, 4 }, { 16, 6 }, { 18, 6 }, { 20, 6 }, { 16, 8 }, { 18, 8 }, { 20, 8 },
    { 16, 10 }, { 18, 10 }, { 20, 10 } },
  pen = { list = "kanto", spots = { { 7, 5 }, { 4, 8 }, { 6, 10 } }, honey = { { 4, 6 }, { 5, 6 } }, sign = { 10, 6 } },
}

return {
  id = "FR_CELADON_HOME_YARD", mapType = 3, unnamed = true, song = "MUS_RG_CELADON", border = "x", connections = {},
  woods = { rows = 24 },
  painted = painted, things = painted.things, yard = YARD,
  -- The mat, and where who comes out is: before it, as on it the roof hides their feet.
  doors = { { 11, 14, "down", to = HOME, at = BACK_DOOR }, { 12, 14, "down", to = HOME, at = BACK_DOOR },
    { 11, 13, "landing", to = HOME, at = BACK_DOOR } },
  people = HomePen.addPeople(HomeYard.people(YARD), YARD),
  arrives = HomeYard.arrives(YARD),
  signs = HomePen.addSigns({}, YARD),
}
