-- A trainer who comes up to the player stays there once beaten: nobody ends in
-- the middle of a passage one cell wide, with the player on the wrong side.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local RoomBlocks = Kit.module("RoomBlocks")

local WAYS = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local CORNER = 1 -- a cell with nothing in it may be lost

local function isBall(person) return person[1] == "OBJ_EVENT_GFX_ITEM_BALL" end

local function peopleBut(place, trainer)
  local out = {}
  for _, person in ipairs(place.people) do
    if person ~= trainer and not person.hidden and not isBall(person) then out[person[2] .. "," .. person[3]] = true end
  end
  return out
end

-- How many cells are reached from one, with the trainer standing at `at`.
local function left(step, people, x, y, at)
  people[at] = true
  local _, count = Reach.among(step, people, x, y)
  people[at] = nil
  return count
end

local function checkSeenFrom(place, trainer, step, people, x, y, way)
  local before = left(step, people, x, y, trainer[2] .. "," .. trainer[3])
  local after = left(step, people, x, y, (x - way[1]) .. "," .. (y - way[2]))
  t.check(before - after <= CORNER + 1, ("%s: %s sees the player at %d,%d and closes the way: %d cells of %d left")
    :format(place.id, trainer.name or trainer.trainer, x, y, after, before))
end

local checked = 0
local function checkTrainer(place, trainer, step)
  local way, people = WAYS[trainer[4]], peopleBut(place, trainer)
  local x, y = trainer[2], trainer[3]
  for steps = 1, trainer.sight do
    local nx, ny = step(x, y, way)
    if not nx or people[nx .. "," .. ny] then return end
    x, y = nx, ny
    if steps > 1 then checkSeenFrom(place, trainer, step, people, x, y, way) end
    checked = checked + 1
  end
end

for _, place in ipairs(Kit.module("Johto").places) do
  local step = Reach.floorOf(place, RoomBlocks)
  for _, person in ipairs(step and place.people or {}) do
    if person.sight and WAYS[person[4]] then checkTrainer(place, person, step) end
  end
end
t.check(checked > 100, "the trainers of Johto who look for a battle")

t.finish()
