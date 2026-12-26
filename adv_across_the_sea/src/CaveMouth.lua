-- The way from one part of a cave into another, in a wall of a single row of
-- rock: as FireRed's, whose own is a row taller and needs another one above.
-- The rock goes on around it (src/MapGrid.lua).
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local CaveMouth = {}

local COLORS = { ["#"] = { 0, 0, 0 }, D = { 82, 49, 66 }, d = { 115, 66, 74 }, s = { 90, 90, 99 } }
local ROWS = {
  "................",
  "................",
  ".......DDDDD....",
  "...DDDD####DD...",
  "..DD########DD..",
  "..D##########D..",
  ".DD##########D..",
  ".D###########DD.",
  ".D############D.",
  ".D############D.",
  ".D############D.",
  ".D############D.",
  ".D#D#D#D#D##D#D.",
  ".DD#D#D#D#D#D#D.",
  ".DsDsDsDsDsDsDs.",
  ".ssssssssssssss.",
}

function CaveMouth.draw()
  return Picture.draw(#ROWS[1], #ROWS, function(canvas) canvas:stamp(ROWS, COLORS, 0, 0) end)
end

return CaveMouth
