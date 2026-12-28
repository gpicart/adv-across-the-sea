-- BURNED TOWER's ladder: it is there only once the three beasts have gone, and
-- until then whoever fell gets to them, and nobody is shut in.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local MapBlocks, MapGrid, MapThings = Kit.module("MapBlocks"), Kit.module("MapGrid"), Kit.module("MapThings")
local RoomBlocks, RoomGates = Kit.module("RoomBlocks"), Kit.module("RoomGates")

local LADDER = 0x61
local places = {}
for _, place in ipairs(Kit.module("Johto").places) do places[place.id] = place end
local TOWER, CELLAR = places.JO_BURNED_TOWER_1F, places.JO_BURNED_TOWER_B1F

-- What each cell of the ladder is with the flag and without it.
local function check(blocks, name, x, y)
  local steps = RoomGates.steps(blocks)
  t.equal(#steps, 1, name .. ": one gate")
  t.equal(steps[1][2], "BEASTS_GONE", name .. ": it waits for the three")
  local does, found = blocks:behaviors(), false
  for i, step in ipairs(steps[1].no) do
    t.check(not step[5], name .. ": its place is walked before")
    t.equal(does[step[4]], 0, name .. ": and leads nowhere")
    if step[2] == x and step[3] == y then found = does[steps[1].yes[i][4]] == LADDER end
  end
  t.check(found, name .. ": and later it is a ladder")
end
check(RoomBlocks.new(TOWER), "1F", 5, 16)
check(MapBlocks.new(MapGrid.new(CELLAR), MapThings), "B1F", 11, 19)

local seen = Reach.among(Reach.stepper(CELLAR), {}, 14, 13)
t.check(Reach.near(seen, 14, 10), "who falls gets to the three")

local opens = false
for _, step in ipairs(CELLAR.scenes[1].steps) do opens = opens or step[1] == "gates" end
t.check(opens, "which puts the ladder there")

t.finish("burned_tower_test")
