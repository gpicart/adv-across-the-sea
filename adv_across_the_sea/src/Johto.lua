-- Johto, the region that is read from no game: its maps, people and words are
-- written here (docs/dev/johto-plan.md).  The fields are those of a row of
-- src/Regions.lua; what only makes sense for an import is not here.
--
--   places   its maps, a file each (src/MapGrid.lua says how one is written)
--
-- The numbers are never moved: flags, variables and trainers go into the
-- save.  A trainer's stays under 0x4000, where an operand of a script begins
-- to name a variable.
local folder = (...):gsub("[^.]+$", "")

return {
  id = "johto",
  name = "Johto",
  mapPrefixes = { "JO_" },
  tag = "johto.",
  flags = 0x3000,
  vars = 0x30000,
  trainers = 12000,
  heals = 2000,
  mapGroups = 500,
  layouts = 12000,
  lists = 2000,
  specials = 40000,
  classes = 2000,
  sprites = 30000,
  files = {},
  places = { require(folder .. "PlaceNewBark") },
}
