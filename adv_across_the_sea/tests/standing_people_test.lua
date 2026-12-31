-- Nobody who is always there stands in the only way: with the people in their
-- places, one still gets from every door of a map to all the others and to
-- everybody, and the cell before each door is free.  Trees, rocks and boulders
-- are there to be moved.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local RoomBlocks = Kit.module("RoomBlocks")

local MOVED = { OBJ_EVENT_GFX_CUT_TREE = true, OBJ_EVENT_GFX_PUSHABLE_BOULDER = true,
  OBJ_EVENT_GFX_ROCK_SMASH_ROCK = true, OBJ_EVENT_GFX_ITEM_BALL = true, iceStone = true }

local function standing(place)
  local out, moved = {}, {}
  for _, person in ipairs(place.people) do
    if MOVED[person[1]] then moved[person[2] .. "," .. person[3]] = true
    elseif not person.hidden then out[person[2] .. "," .. person[3]] = true end
  end
  return out, moved
end

local function name(row) return row.to and "the way to " .. row.to or row.name or row[1] end
local function cell(row)
  if row.to then return row[1], row[2] end
  return row[2], row[3]
end

local function check(place, step, x, y, from)
  local people, moved = standing(place)
  local before, after = Reach.among(step, {}, x, y), Reach.among(step, people, x, y)
  for _, list in ipairs({ place.doors, place.people }) do
    for _, row in ipairs(list) do
      local rx, ry = cell(row)
      if Reach.near(before, rx, ry) and not moved[rx .. "," .. ry] then
        t.check(Reach.near(after, rx, ry), ("%s: %s from the way to %s"):format(place.id, name(row), from))
      end
    end
  end
end

-- Where one stands to go in by a door.
local BEFORE = { door = { 0, 1 }, opening = { 0, 1 }, down = { 0, -1 }, left = { 1, 0 }, right = { -1, 0 } }

local function isWalked(step, x, y)
  for _, way in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
    local nx, ny = step(x - way[1], y - way[2], way)
    if nx == x and ny == y then return true end
  end
  return false
end

local function checkDoor(place, step, door)
  local to = BEFORE[door[3]]
  if not to or door.aside then return end
  local x, y = door[1] + to[1], door[2] + to[2]
  t.check(isWalked(step, x, y), ("%s: before the way to %s"):format(place.id, door.to))
end

-- Who falls through the BURNED TOWER's floor gets back up.
local function checkFall(place)
  if place.id == "JO_BURNED_TOWER_B1F" then Reach.all(t, place, 14, 13, "the fall") end
end

-- What is buried is got to from some door, too.  The TIN TOWER and the ICE
-- PATH are not only walked: one falls and slides in them.
local function checkBuried(place, step)
  if place.id:find("TIN_TOWER") or place.id:find("ICE_PATH") then return end
  for _, thing in ipairs(place.buried or {}) do
    local isReached = false
    for _, door in ipairs(place.doors) do
      isReached = isReached or Reach.near(Reach.among(step, {}, Reach.standsBefore(door)), thing[1], thing[2])
    end
    t.check(isReached or #place.doors == 0, ("%s: what is buried at %d,%d"):format(place.id, thing[1], thing[2]))
  end
end

local maps = 0
for _, place in ipairs(Kit.module("Johto").places) do
  local step = place.people and place.doors and Reach.floorOf(place, RoomBlocks)
  for _, door in ipairs(step and place.doors or {}) do
    local x, y = Reach.standsBefore(door)
    check(place, step, x, y, door.to)
    checkDoor(place, step, door)
  end
  checkFall(place)
  if step then checkBuried(place, step) end
  maps = maps + (step and 1 or 0)
end
t.check(maps > 100, "the maps of Johto")

t.finish()
