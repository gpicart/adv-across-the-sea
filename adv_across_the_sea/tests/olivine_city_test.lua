-- Olivine City and its lighthouse: the ground of stone is under everything
-- and leaves the sea as it was, its buildings keep the player's own blocks,
-- and the great lamp is dark until AMPHY is well.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapBlocks, MapGrid = Kit.module("MapBlocks"), Kit.module("MapGrid")
local NightLights, RoomBlocks = Kit.module("NightLights"), Kit.module("RoomBlocks")
local Furniture, TowerFloor = Kit.module("Furniture"), Kit.module("TowerFloor")
local things, quay = Kit.module("MapThings"), Kit.module("OlivineQuay")
local city, tower = Kit.module("PlaceOlivine"), Kit.module("PlaceLighthouse")

local grid = MapGrid.new(city, {})
local blocks, solids = MapBlocks.new(grid, things), grid:solids(things)
t.equal(quay.WIDE .. "x" .. quay.HIGH, grid.width .. "x" .. grid.height, "the ground is as large as the city")
t.check(quay.seen(20, 13), "the town is of stone")
t.check(grid:letter(10, 14) == "." and grid:letter(23, 16) == "." and grid:letter(24, 16) == "~",
  "from house to house and as far as the sea, as in Crystal")
for y = 8, 19 do t.equal(grid:cell(22, y, solids).coll, 7, "the fence goes down beside the MART: row " .. y) end
t.check(not quay.seen(8, 26), "the beach is not")

local swum = 0
for y = 0, grid.height - 1 do
  for x = 0, grid.width - 1 do
    local isSea = grid:letter(x, y) == "~"
    if isSea and quay.seen(x, y) then swum = swum + (grid:cell(x, y, solids).coll ~= 7 and 1 or 0) end
  end
end
t.check(swum > 20, "one still swims along the walls of the harbour")

local sides = 0
for number, block in ipairs(blocks.list) do
  if block.side and block.cell then
    sides = sides + 1
    local like = NightLights.of(blocks, function() return { width = 0, height = 0, pixels = {} } end)[number].like
    t.check(#like >= 2, "a building on the stones is known at night by its own block")
  end
end
t.check(sides > 0, "the Mart stands on the stones")

-- Inside.
for number, floor in ipairs(tower) do
  local rows, room = TowerFloor.ROWS["lighthouse" .. number], RoomBlocks.new(floor)
  for _, hole in ipairs(TowerFloor.holes("lighthouse" .. number)) do
    t.equal(room:cell(hole[1], hole[2]).coll, 0, floor.id .. ": one can step on a hole")
  end
  for _, door in ipairs(floor.doors) do
    t.equal(room:cell(door[1], door[2]).coll, 0, floor.id .. ": and on the stairs")
  end
  t.equal(#floor.room.plan, #rows + 3, floor.id .. ": two rows of wall, and one below")
end

for _, name in ipairs({ "lighthouseUpLeft", "lighthouseDownRight", "ruinLadder" }) do
  t.check(Furniture.pieces[name].flat, name .. " covers no head: it is under who stands on it")
end

local lamp, dark = Furniture.pieces.greatLamp, Furniture.pieces.darkLamp
t.equal(table.concat(lamp.solid, "/"), table.concat(dark.solid, "/"), "lit or not, the lamp takes the same cells")
local top = RoomBlocks.new(tower[6])
t.equal(#top.gates, 2, "the lamp and its light on the floor")
for _, gate in ipairs(top.gates) do t.equal(gate[1], "JASMINE_OFF_TOWER", "both wait for AMPHY") end

-- What shuts something stands still, although what is below it moves.
local painter = setmetatable({ width = 16, swept = { under = { [0] = true }, over = {} } },
  { __index = Kit.module("RoomPainter") })
t.check(painter:sways({ cell = { x = 0, y = 0 } }, "under"), "the lit lamp turns")
t.check(not painter:sways({ cell = { x = 0, y = 0 }, shut = true }, "under"), "the dark one does not")

t.finish()
