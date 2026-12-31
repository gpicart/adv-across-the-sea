-- The floor of Mahogany Town's GYM (src/IceFloor.lua): from the door there is
-- a way to PRYCE, sliding, and wherever the player stops, there still is.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local IceFloor, Gym = Kit.module("IceFloor"), Kit.module("PlaceMahoganyGym")
local OddWilds = Kit.module("OddWilds")

local STEPS = { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }
local PRYCE = Gym.people[1]

local taken = {}
for _, person in ipairs(Gym.people) do taken[person[2] .. "," .. person[3]] = true end
local function open(x, y) return IceFloor.letter(x, y):find("[.i]") and not taken[x .. "," .. y] end

local function stop(x, y, step)
  while open(x + step[1], y + step[2]) do
    x, y = x + step[1], y + step[2]
    if IceFloor.letter(x, y) ~= "i" then break end
  end
  return x, y
end

-- Every cell where the player can stop, and from which ones it is reached.
local start, goal = "12,17", PRYCE[2] .. "," .. (PRYCE[3] + 1)
local moves, from, todo = { [start] = 0 }, {}, { { 12, 17 } }
while #todo > 0 do
  local x, y = unpack(table.remove(todo, 1))
  for _, step in ipairs(STEPS) do
    local toX, toY = stop(x, y, step)
    local key, last = toX .. "," .. toY, x .. "," .. y
    from[key] = from[key] or {}
    from[key][last] = true
    if not moves[key] then
      moves[key], todo[#todo + 1] = moves[last] + 1, { toX, toY }
    end
  end
end
t.check((moves[goal] or 0) > 8, "it takes some thinking: " .. tostring(moves[goal]))

local back, queue = { [goal] = true }, { goal }
while #queue > 0 do
  for key in pairs(from[table.remove(queue)] or {}) do
    if not back[key] then back[key], queue[#queue + 1] = true, key end
  end
end
for key in pairs(moves) do t.check(back[key], "nobody is left without a way at " .. key) end

-- The room in the game slides where its letters say so.
local rows = IceFloor.add({}).iceRoom.solid
IceFloor.FLOOR:cells(function(x, y, letter)
  t.equal(rows[y + 1]:sub(x + 1, x + 1) == "i", letter == "i", "ice at " .. x .. "," .. y)
end)

-- A number that is of the other colour for its trainer.
local bit = require("bit")
for i = 1, 20 do
  local trainer, secret = i * 3121 % 65536, i * 7919 % 65536
  local number = OddWilds.personality(trainer, secret, math.random)
  local value = bit.bxor(bit.bxor(trainer, secret), bit.bxor(math.floor(number / 65536), number % 65536))
  t.check(number >= 0 and number < 2 ^ 32 and value < 8, "shiny for " .. trainer)
end
t.finish()
