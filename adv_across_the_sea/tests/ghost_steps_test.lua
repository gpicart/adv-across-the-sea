-- The tiles of Ecruteak City's GYM that light up under who steps on the way
-- that is not seen (src/GhostSteps.lua).
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local GhostSteps = Kit.module("GhostSteps")

local function seen(trail, time)
  local out, count = {}, 0
  trail:lit(time, function(step, stage) out[step.x .. "," .. step.y], count = stage, count + 1 end)
  return out, count
end

local trail = GhostSteps.trail()
trail:look(12, 17, 0)
trail:look(9, 9, 0)
t.equal(select(2, seen(trail, 0)), 0, "neither the floor nor a stone lights up")

trail:look(14, 15, 1)
t.check(seen(trail, 1)["14,15"].isBright, "the tile is bright when it is stepped on")
trail:look(14, 15, 9)
local still = seen(trail, 9)["14,15"]
t.check(still and not still.isBright and still[2] == 1, "it stays lit while the player is on it")

trail:look(13, 15, 9.5)
t.equal(select(2, seen(trail, 9.5)), 2, "the one behind is still seen")
local last = 1
for i = 0, 30 do
  local stage = seen(trail, 9 + i / 10)["14,15"]
  local much = stage and stage[2] or 0
  t.check(much <= last, "it only goes out")
  last = much
end
t.equal(last, 0, "it goes out")
t.equal(next(trail.steps), nil, "and is forgotten")

-- The sparks tell the way: following them one gets from the door to MORTY,
-- none leads to a dead end, and each of them shines and goes out.
local FLOOR, Gym = Kit.module("GhostFloor").FLOOR, Kit.module("PlaceEcruteakGym")
local taken, sparks = {}, {}
for _, person in ipairs(Gym.people) do -- the old woman has left when MORTY is there
  if person.name ~= "granny" then taken[person[2] .. "," .. person[3]] = true end
end
for _, cell in ipairs(GhostSteps.way()) do sparks[cell.key] = true end

local function isOpen(x, y)
  local letter = FLOOR:letter(x, y)
  return sparks[x .. "," .. y] or letter ~= "" and ("Ixs"):find(letter, 1, true) and not taken[x .. "," .. y]
end

local STEPS = { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }
local reached, todo = { ["12,17"] = true }, { { 12, 17 } }
while #todo > 0 do
  local x, y = unpack(table.remove(todo))
  for _, step in ipairs(STEPS) do
    local toX, toY = x + step[1], y + step[2]
    local key = toX .. "," .. toY
    if isOpen(toX, toY) and not reached[key] then
      reached[key] = true
      todo[#todo + 1] = { toX, toY }
    end
  end
end
t.check(reached[Gym.people[1][2] .. "," .. Gym.people[1][3] + 1], "the sparks lead to MORTY")

for i, cell in ipairs(GhostSteps.way()) do
  local ways, shown = 0, 0
  for _, step in ipairs(STEPS) do
    if isOpen(cell.x + step[1], cell.y + step[2]) then ways = ways + 1 end
  end
  for tenth = 0, 31 do shown = shown + (GhostSteps.spark(i, tenth / 10) and 1 or 0) end
  t.check(reached[cell.key] and ways > 1, "the spark at " .. cell.key .. " is on the way")
  t.check(shown > 5 and shown < 16, "the spark at " .. cell.key .. " shines now and then")
end

t.finish()
