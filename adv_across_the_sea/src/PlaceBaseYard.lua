-- The yard that all of Hoenn's SECRET BASES share (docs/dev/house-plan.md): a
-- clearing among the trees, reached by the YARD DOOR of whichever is the
-- player's (src/BaseDoor.lua).
local folder = (...):gsub("[^.]+$", "")
local BaseArt = require(folder .. "BaseArt")
local HoennBases = require(folder .. "HoennBases")
local HomePen = require(folder .. "HomePen")
local HomeYard = require(folder .. "HomeYard")

local MAT, TREE = { x = 13, y = 23 }, { x = 5, y = 9 }
local YARD = {
  key = "BASE_YARD", home = HoennBases.HOME, first = 114, gardener = { 17, 10, "right" }, pail = { 17, 7 },
  beds = { { 19, 7 }, { 20, 7 }, { 21, 7 }, { 22, 7 }, { 19, 10 }, { 20, 10 }, { 21, 10 }, { 22, 10 },
    { 19, 13 }, { 20, 13 }, { 21, 13 }, { 22, 13 } },
  pen = { list = "hoenn", spots = { { 7, 9 }, { 6, 12 }, { 9, 12 } }, honey = {}, sign = { 11, 13 } },
}

-- Those of every yard, and what in the others is part of the ground.
local function people()
  local out = HomePen.addPeople(HomeYard.people(YARD), YARD)
  out[#out + 1] = { BaseArt.HONEY_TREE, TREE.x, TREE.y, "down", talk = HomePen.honey() }
  for i, half in ipairs(BaseArt.MAT) do
    out[#out + 1] = { half, MAT.x + i - 1, MAT.y, "down", name = half, isFlat = true }
  end
  return out
end

return {
  id = HoennBases.YARD, like = "EM_ROUTE119", painted = require(folder .. "PaintedBaseYard"), unnamed = true,
  yard = YARD, mat = MAT,
  people = people(),
  arrives = HomeYard.arrives(YARD),
  signs = HomePen.addSigns({}, YARD),
}
