-- The edges of a path: where it is narrow, by the ledges and at a gate's door.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapGrid, GroundBlocks = Kit.module("MapGrid"), Kit.module("GroundBlocks")
local MapBlocks, MapThings = Kit.module("MapBlocks"), Kit.module("MapThings")
local shore = Kit.module("HostTiles").shore

local function gridOf(rows) return MapGrid.new({ id = "P", border = ",", grid = rows, things = {} }) end

local narrow = gridOf([[
  ,,,,,,,,
  ,.,,....
  ,.,,.,,.
  ,.,,....
  ,,,,,,,,
]])
local function at(x, y) return GroundBlocks.at(narrow, x, y) end
t.equal(at(1, 2), shore(0x0DB, 0x0DD), "one cell wide, it ends on both sides")
t.equal(at(1, 1), shore(0x0D3, 0x0D5), "also where it begins")
t.equal(at(5, 1), shore(0x0D4, 0x0E4), "one cell high, above and below")
t.equal(at(4, 1), shore(0x0D3, 0x105), "where it turns, the corner within has grass")

local around = gridOf("......\n......\n..,...\n......\n......\n......")
t.equal(GroundBlocks.at(around, 1, 1), 0x105, "one corner of grass is a block of the game's")

local ledges = gridOf(",,..,,\nvvVVvv\n,,..,,")
t.equal(GroundBlocks.at(ledges, 2, 1), 0x0DB, "a path ends at the side of its ledge")
t.equal(GroundBlocks.ledgeAt(ledges, 2, 1), 0x097, "which goes over it")
t.equal(GroundBlocks.ledgeAt(ledges, 1, 1), nil, "that on the grass is a block of its own")

-- What is seen at the first cell of a gate's light, with the path above it.
local function light(row)
  local place = { id = "P", border = ",", grid = ",......,\n" .. row .. "\n,,....,,",
    things = { { "gateLightBehind", 2, 1 } } }
  local blocks = MapBlocks.new(MapGrid.new(place), MapThings)
  return blocks.list[blocks.numbers[1 * 8 + 2 + 1]]
end
t.equal(light(",,....,,").ground, 0x178, "as wide as the path, it ends it")
local open = light(",......,")
t.equal(open.side, 0x178, "where the path goes on, only the step is seen")
t.equal(open.ground, 0x104, "on the path's own ground")

t.finish()
