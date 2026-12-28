-- The lift of Goldenrod's DEPT. STORE: its floors, its list and where it goes.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local StoreLift, Johto, Doorways = Kit.module("StoreLift"), Kit.module("Johto"), Kit.module("Doorways")

local LIFT, RESULT, ARGUMENT, DYNAMIC = "JO_GOLDENROD_STORE_LIFT", 0x800D, 0x8004, 0x7F
local byId = {}
for _, place in ipairs(Johto.places) do byId[place.id] = place end

for _, floor in ipairs(StoreLift.FLOORS) do
  local door = byId[floor[2]].doors[floor[3]]
  t.equal(door.to, LIFT, floor[1] .. "'s door is the lift's")
  for _, sign in ipairs(byId[floor[2]].signs) do
    t.check(sign[1] ~= door[1] or sign[2] ~= door[2], floor[1] .. ": nothing is read on it")
  end
end
for _, way in ipairs(Doorways.warps(byId[LIFT])) do
  t.equal(way.mapNum, DYNAMIC, "its door opens where it was called from")
end
t.check(not Doorways.warps(byId.JO_GOLDENROD_STORE_1F)[1].mapNum, "and the others where they always do")

local vars, session, trips, window = {}, {}, {}, nil
local engine = {
  Space = { store = {} }, Multichoice = { LISTS = {} },
  Flags = { getVar = function(_, _, id) return vars[id] or 0 end, setVar = function(_, _, id, to) vars[id] = to end },
  Runtime = { getSession = function() return session end },
  Natives = { awaitState = function(_, task) trips[#trips + 1] = task end },
  Elevator = { animationTask = function(from, to) return from .. ">" .. to end },
}
local adapters = { elevatorWindow = function(name) window = name end,
  elevatorWindowClose = function() window = nil end }
local lift = StoreLift.new(Johto, engine):handlers()

local function at()
  lift.liftFloor({}, adapters)
  return vars[RESULT]
end
local function ride(to)
  vars[ARGUMENT] = to
  lift.rideLift({}, adapters)
end

t.equal(at(), 5, "in a save that never used one, the ground floor")
t.equal(window, "1F", "and a window says so")
session.dynamicWarp = { map = "JO_GOLDENROD_CELLAR", warpId = 0xFF, x = 9, y = 5 }
t.equal(at(), 6, "called from the cellar")
ride(1)
t.equal(window, nil, "the window goes")
t.equal(trips[1], "0>5", "it goes up")
t.equal(session.dynamicWarp.map, "JO_GOLDENROD_STORE_5F", "to the fifth floor")
t.equal(session.dynamicWarp.warpId, 2, "to the lift's door there")
ride(1)
t.equal(#trips, 1, "it does not move to where it is")

lift.liftFloors()
local labels = engine.Multichoice.LISTS[Johto.lists + 1].labels
t.equal(table.concat(labels, " "), "5F 4F 3F 2F 1F B1F EXIT", "the list")
t.finish()
