-- CHUCK's boulder (src/BoulderShow.lua): its way over his head and across the
-- room, what the script waits for, and what is left as it was.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BoulderShow, Gym, Johto = Kit.module("BoulderShow"), Kit.module("PlaceCianwoodGym"), Kit.module("Johto")

local SIDE, LIFTING, OWN = 16, 77, 5
local chuck, boulder = { cellX = 12, cellY = 9, graphicsId = OWN }, { cellX = 13, cellY = 9, graphicsId = 6 }
local tasks, waits, sways, heard = {}, nil, 0, {}
local pan = 0
local show = BoulderShow.new({
  Audio = { playSe = function(sound) heard[#heard + 1] = sound end },
  FieldView = { setCameraPanning = function(_, y)
    pan = y
    if y ~= 0 then sways = sways + 1 end
  end },
  Flags = { getVar = function(_, _, id) return id - 0x8003 end },
  Natives = { awaitState = function(_, isOver) waits = isOver end },
  Objects = { find = function(id) return ({ chuck, boulder })[id] end },
  Space = {}, Task = { spawn = function(task) tasks[#tasks + 1] = task end },
}, LIFTING, { lift = "lift", throw = "throw", breaks = "breaks" })
local handlers = show:handlers()
for _, name in ipairs(BoulderShow.NAMES) do t.check(handlers[name], name .. " is a special") end

-- Everything that goes on, until the script does.
local function play(name)
  handlers[name]({})
  local frames = 0
  repeat
    frames = frames + 1
    for i = #tasks, 1, -1 do
      if tasks[i]() then table.remove(tasks, i) end
    end
  until waits() or frames > 500
  return frames
end

t.equal(play("boulderLifted"), BoulderShow.LIFTED, "it is over his head")
t.equal(chuck.graphicsId, LIFTING, "with his arms up")
t.check(boulder.invisible, "and not on the ground")
t.equal(#tasks, 1, "it trembles while he shouts")
t.equal(play("boulderThrown"), BoulderShow.THROWN, "it is in pieces")
t.equal(chuck.graphicsId, OWN, "and his arms are down")
t.equal(#tasks, 0, "nothing goes on")
t.check(sways > 0 and pan == 0, "the ground shook, and is still")
t.equal(table.concat(heard, " "), "lift throw breaks", "each with its sound")

-- No jump from one half to the other.
local x, y = BoulderShow.lift(0, SIDE)
t.check(x == SIDE and y == 0, "it begins where it lay")
local _, over = BoulderShow.lift(BoulderShow.LIFTED, SIDE)
local _, start = BoulderShow.throw(0, SIDE)
t.equal(start, over, "it is thrown from where he holds it")
local far, down = BoulderShow.throw(BoulderShow.CRASH, SIDE)
t.check(math.abs(down) < 0.01, "and falls to the ground")

-- What is left of it stays on the floor, on this side of the wall.
local wall = (17 - 12) * 16 - 8
for at = 0, 15 do
  local across, high = BoulderShow.flight(at % 4, math.floor(at / 4), BoulderShow.THROWN - BoulderShow.CRASH)
  t.check(high < 1 and far + across < wall and far + across > 8, "piece " .. at .. " lies on the floor")
end

-- In the GYM: the boulder is at his side, he does it before the battle, and it
-- is there again for the next one who comes in.
local people = {}
for _, row in ipairs(Gym.people) do people[row.name or row[1]] = row end
t.check(people.boulder1[2] == people.chuck[2] + 1 and people.boulder1[3] == people.chuck[3], "it is at his side")
t.check(not people.boulder1.hidden, "it comes back")
t.check(people.chuck.before and not people.chuck.sight, "he waits to be talked to")
t.check(Johto.drawn.cast.chuckLifts, "his arms are drawn")

t.finish("boulder_show_test")
