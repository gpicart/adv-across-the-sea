-- A ladder up that leans on nothing, one cell wide: FireRed's leans on a rock,
-- which would shut the cell behind it.  In the ICE PATH one slides down over
-- that cell, as in Crystal.  Its upper half is over whoever is there.
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local FreeLadder = {}

local COLORS = { ["#"] = { 66, 58, 74 }, e = { 255, 239, 165 }, j = { 230, 206, 90 }, s = { 148, 156, 173 } }
local ROWS = {
  "....##..........", "...#ej#.........",
  "...#ej#.........", "...#ej#.........",
  "...#ej#....##...", "...#ej#...#ej#..",
  "...#ej#ee.#ej#..", "...#ej#jje#ej#..",
  "...#ej###j#ej#..", "...#ej#..##ej#..",
  "...#ej#ee.#ej#..", "...#ej#jje#ej#..",
  "...#ej###j#ej#..", "...#ej#..##ej#..",
  "...#ej#ee.#ej#..", "...#ej#jje#ej#..",
  "...#ej###j#ej#..", "...#ej#..##ej#..",
  "...#ej#ee.#ej#..", "...#ej#jje#ej#..",
  "...#ej###j#ej#..", "...#ej#..##ej#..",
  "...#ej#ee.#ej#..", "...#ej#jje#ej#..",
  "...#ej###j#ej#..", "...#ej#..##ej#..",
  "...#ej#ee.#ej#..", ".ss.###jje#ej#..",
  ".sss...##j#ej#..", ".........##ej#..",
  ".........s#ej#..", "........ss.##...",
}

function FreeLadder.draw()
  return Picture.draw(#ROWS[1], #ROWS, function(canvas) canvas:stamp(ROWS, COLORS, 0, 0) end)
end

return FreeLadder
