-- The ways from one part of a cave into another: each is in a wall that goes
-- on around it, and is walked into from the floor before it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local MapGrid, MapBlocks, MapThings = Kit.module("MapGrid"), Kit.module("MapBlocks"), Kit.module("MapThings")
local Johto, OPENING = Kit.module("Johto"), 0x60
local ROCK = { wall = true, edge = true }

local function check(place, x, y)
  local grid = MapGrid.new(place)
  local cell, name = MapBlocks.new(grid, MapThings):cell(x, y), ("%s %d,%d"):format(place.id, x, y)
  t.check(cell.coll == 0 and cell.behavior == OPENING, name .. " is a way")
  for dx = -1, 1 do t.check(ROCK[grid:ground(x + dx, y)], name .. ": rock at " .. dx) end
  t.equal(grid:ground(x, y), grid:ground(x - 1, y), name .. ": of the same kind")
  t.check(grid:isOpen(x, y + 1), name .. ": and a floor before it")
  t.equal(cell.elev, MapGrid.heightAt(place, x, y + 1), name .. ": as high as it")
end

local count = 0
for _, place in ipairs(Johto.places) do
  for _, row in ipairs(place.grid and place.things or {}) do
    if row[1] == "caveWay" then
      count = count + 1
      check(place, row[2], row[3])
    end
  end
end
t.check(count >= 11, count .. " of them")
t.finish()
