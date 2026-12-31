-- BURNED TOWER's ladder: it is there only once the three beasts have gone, and
-- until then whoever fell gets to them, and nobody is shut in.  Its floor is
-- whole until Silver has lost, and breaks under the player.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local MapBlocks, MapGrid, MapThings = Kit.module("MapBlocks"), Kit.module("MapGrid"), Kit.module("MapThings")
local RoomBlocks, RoomGates = Kit.module("RoomBlocks"), Kit.module("RoomGates")

local LADDER = 0x61
local places = {}
for _, place in ipairs(Kit.module("Johto").places) do places[place.id] = place end
local TOWER, CELLAR = places.JO_BURNED_TOWER_1F, places.JO_BURNED_TOWER_B1F

local function gateOf(blocks, flag)
  for _, step in ipairs(RoomGates.steps(blocks)) do
    if step[2] == flag then return step end
  end
end

-- What each cell of the ladder is with the flag and without it.
local function check(blocks, name, x, y)
  local gate = gateOf(blocks, "BEASTS_GONE")
  t.check(gate, name .. ": it waits for the three")
  local does, found = blocks:behaviors(), false
  for i, step in ipairs(gate.no) do
    t.check(not step[5], name .. ": its place is walked before")
    t.equal(does[step[4]], 0, name .. ": and leads nowhere")
    if step[2] == x and step[3] == y then found = does[gate.yes[i][4]] == LADDER end
  end
  t.check(found, name .. ": and later it is a ladder")
end
check(RoomBlocks.new(TOWER), "1F", 5, 16)
check(MapBlocks.new(MapGrid.new(CELLAR), MapThings), "B1F", 11, 18)

local seen = Reach.among(Reach.stepper(CELLAR), {}, 14, 13)
t.check(Reach.near(seen, 14, 10), "who falls gets to the three")

local opens = false
for _, step in ipairs(CELLAR.scenes[1].steps) do opens = opens or step[1] == "gates" end
t.check(opens, "which puts the ladder there")

-- The boards that Silver's battle breaks: the same are walked before.
local tower = RoomBlocks.new(TOWER)
local boards = gateOf(tower, "SILVER_LEFT_BURNED")
t.check(boards, "the hole waits for Silver")
for i, step in ipairs(boards.no) do
  t.equal(step[5], boards.yes[i][5], ("%d,%d is as walked with the hole"):format(step[2], step[3]))
end

local function has(steps, name)
  for _, step in ipairs(steps) do
    if step[1] == name or has(step.no or {}, name) then return true end
  end
  return false
end
for i = 2, 3 do
  local steps = TOWER.scenes[i].steps
  t.check(has(steps, "gates"), "scene " .. i .. " opens the hole")
  local last = steps[#steps]
  t.equal(last[1], "drop", "and ends below")
  t.equal(last[2], TOWER.scenes[2].steps[#TOWER.scenes[2].steps][2], "in the same cellar")
end

t.finish("burned_tower_test")
