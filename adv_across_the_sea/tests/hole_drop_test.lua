-- What src/HoleDrop.lua makes the scripts wait for, and where it lands.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local HoleDrop = Kit.module("HoleDrop")

local GOES = { [0x8004] = 40, [0x8005] = 2, [0x8006] = 14, [0x8007] = 13 }
local tasks, waits, pan, fallen = {}, nil, nil, nil
local isBusy, starts = true, true
local player = { visible = true, setVisible = function(value) t.player = value end }
local engine = {
  FieldView = { setCameraPanning = function(_, y) pan = y end },
  Flags = { getVar = function(_, _, id) return GOES[id] end },
  MapCatalog = { mapIdFor = function(group, number) return group == 40 and number == 2 and "BELOW" or nil end },
  Natives = { awaitState = function(_, isOver) waits = isOver end },
  Player = player, Runtime = {}, Space = {},
  Task = { spawn = function(task) tasks[#tasks + 1] = task end },
  Warp = { isBusy = function() return isBusy end,
    startFall = function(_, _, map, x, y) fallen = ("%s %d,%d"):format(map, x, y) return starts end },
}
local handlers = HoleDrop.new(engine):handlers()
for _, name in ipairs(HoleDrop.NAMES) do t.check(handlers[name], name .. " is a special") end

local function run()
  local task, frames, moved = table.remove(tasks), 0, false
  repeat
    frames = frames + 1
    t.check(not waits(), "the script waits")
    local isOver = task()
    moved = moved or (pan or 0) ~= 0
  until isOver or frames > 500
  t.check(waits(), "until it is over")
  return moved
end

handlers.floorShakes({})
t.check(run(), "the ground shakes")
t.equal(pan, 0, "and is left as it was")
handlers.boardsBreak({})
run()
handlers.playerSinks({})
t.equal(t.player, false, "only what sinks is drawn")
run()

local ctx = {}
handlers.playerDrops(ctx)
t.equal(fallen, "BELOW 14,13", "to the floor that the script says")
local task = table.remove(tasks)
t.check(not task() and ctx.warpPending, "the script waits for the fall")
isBusy = false
t.check(task() and not ctx.warpPending, "and goes on below")
starts = false
handlers.playerDrops({})
t.equal(t.player, true, "who cannot fall is seen again")

t.finish("hole_drop_test")
