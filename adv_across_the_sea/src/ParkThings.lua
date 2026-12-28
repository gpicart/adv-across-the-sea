-- What stands in a park, on its slabs, as src/MapThings.lua has it: the
-- benches are drawn here, in the colours of the towns (src/HouseParts.lua), and
-- the fountain in src/ParkFountain.lua.
local folder = (...):gsub("[^.]+$", "")
local HostTiles = require(folder .. "HostTiles")
local ParkFloor = require(folder .. "ParkFloor")
local ParkFountain = require(folder .. "ParkFountain")
local ParkGarden = require(folder .. "ParkGarden")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local ParkThings = {}

local INK, GRAY = Parts.INK, Parts.GRAY
local WOOD = { { 231, 181, 115 }, { 198, 140, 82 }, { 148, 99, 66 } }

-- A bench of planks, two cells wide.
local function bench()
  return Picture.draw(32, 20, function(c)
    for _, x in ipairs({ 3, 26 }) do
      c:box(INK, x, 5, 3, 14)
      c:box(GRAY, x + 1, 5, 1, 13)
    end
    for i, y in ipairs({ 0, 5 }) do
      c:box(INK, 1, y, 30, 5)
      c:box(WOOD[1], 2, y + 1, 28, 1)
      c:box(WOOD[i == 1 and 2 or 3], 2, y + 2, 28, 2)
    end
    c:box(INK, 0, 10, 32, 6)
    c:box(WOOD[1], 1, 11, 30, 2)
    c:box(WOOD[2], 1, 13, 30, 2)
  end)
end

local FIVE_STEPS = { { 1, 0, 0 }, { 2, 0, 0 }, { 3, 0, 0 }, { 4, 0, 0 }, { 5, 0, 0 } }

local THINGS = {
  fountain = { cells = { 3, 2 }, high = 4, draw = ParkFountain.draw, frames = ParkFountain.FRAMES },
  pool = { cells = { 15, 11 }, high = 11, flat = true, draw = ParkFloor.pool, frames = ParkFloor.FRAMES },
  parkEmblem = { cells = { 5, 5 }, high = 5, flat = true, draw = ParkFloor.emblem },
  flowerBed = { cells = { 8, 2 }, high = 3, draw = ParkGarden.bed, frames = ParkGarden.FRAMES },
  urn = { cells = { 1, 1 }, high = 2, draw = ParkGarden.urn, frames = ParkGarden.FRAMES },
  parkLamp = { cells = { 1, 1 }, high = 3, draw = ParkGarden.lamp },
  parkBin = { cells = { 1, 1 }, high = 2, draw = ParkGarden.bin },
  -- Its posts are in the hedges, and one walks between them.
  roseArch = { cells = { 7, 1 }, high = 4, draw = ParkGarden.arch, steps = FIVE_STEPS },
  bench = { cells = { 2, 1 }, high = 2, draw = bench },
}

-- The blocks of a thing, on slabs where they had grass or a path.
local function onSlabs(thing)
  local rows = {}
  for y, row in ipairs(thing.blocks) do
    rows[y] = {}
    for x, block in ipairs(row) do rows[y][x] = block and HostTiles.SLABS + block end
  end
  return { cells = thing.cells, blocks = rows, steps = thing.steps }
end

-- `all`: the things of the towns, some of which stand here too.
function ParkThings.add(all)
  for name, thing in pairs(THINGS) do all[name] = thing end
  all.parkSign = onSlabs({ cells = { 1, 1 }, blocks = { { 0x003 } } })
  all.parkGate, all.parkGateLight = onSlabs(all.sideGate), onSlabs(all.gateLightBehind)
  return all
end

return ParkThings
