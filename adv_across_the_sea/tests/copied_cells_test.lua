-- Cells of an inside of another region's seen again elsewhere in it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local CopiedCells = Kit.module("CopiedCells")

local host = { width = 3, height = 2, borderWidth = 2, borderHeight = 2, borderMids = { 9 }, pair = "store",
  cells = { "a", "b", "c", "d", "e", "f" } }
local made, id, pair
CopiedCells.layout(host, { { 0, 1, 2, 1 }, { 1, 0, 0, 0 } }, "JO_TEST", function(...) made, id, pair = ... end)
t.equal(table.concat(made.cells), "bbcded", "each one where it is asked for")
t.equal(table.concat(host.cells), "abcdef", "and the other region's map as it was")
t.equal(made.width .. "x" .. made.height .. " " .. id .. " " .. pair, "3x2 JO_TEST store", "the rest is the same")
t.finish()
