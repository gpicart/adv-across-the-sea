-- The ways of the ICE PATH and of Blackthorn City's GYM: the boulders reach
-- the holes, one after the other, and with them on the ice below there is a
-- way to the last ladder, and one back from wherever the player stops.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local Boulders, Johto = Kit.module("Boulders"), Kit.module("Johto")
local MapGrid, RoomBlocks = Kit.module("MapGrid"), Kit.module("RoomBlocks")
local Cave, Gym = Kit.module("PlaceIcePath"), Kit.module("PlaceBlackthornGym")

local STEPS = { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }
local function at(x, y) return y * 100 + x end
local function cellOf(key) return key % 100, math.floor(key / 100) end

-- The cells of a place that are walked, and what is on them; those who battle
-- stay where they are.
local function read(place, isOpen)
  local out = { open = {}, holes = {}, boulders = {}, ladders = {} }
  for _, person in ipairs(place.people) do
    if person[1]:find("BOULDER") then out.boulders[#out.boulders + 1] = at(person[2], person[3]) end
  end
  for i, door in ipairs(place.doors) do
    out.ladders[i] = at(door[1], door[2])
    if door[3] == "hole" then out.holes[at(door[1], door[2])] = true end
  end
  for y = 0, 40 do
    for x = 0, 40 do out.open[at(x, y)] = isOpen(x, y) or nil end
  end
  for _, person in ipairs(place.people) do
    if person.trainer then out.open[at(person[2], person[3])] = nil end
  end
  return out
end

-- Whether the player gets a boulder to a cell, a hole or not, and from which
-- one the last push is given.  `rocks`: those still there.
local function push(place, rocks, boulder, goal, start)
  local seen, todo = {}, { { start, boulder } }
  while #todo > 0 do
    local player, rock = unpack(table.remove(todo, 1))
    for _, step in ipairs(STEPS) do
      local by = at(step[1], step[2])
      local to, moved = player + by, rock
      if to == rock then moved = rock + by end
      if moved == goal and to == rock then return to end
      local free = place.open[to] and not place.holes[to] and (to == boulder or not rocks[to])
        and place.open[moved] and not place.holes[moved] and (moved == boulder or not rocks[moved])
      local key = to * 10000 + moved
      if free and not seen[key] then seen[key], todo[#todo + 1] = true, { to, moved } end
    end
  end
end

-- Each of `order` = { boulder, <the door that is a hole> } in turn, from a door;
-- or out of the way, with `x` and `y`.
local function solve(name, place, start, order)
  local rocks, player = {}, place.ladders[start]
  for _, key in ipairs(place.boulders) do rocks[key] = true end
  for i, row in ipairs(order) do
    local boulder = place.boulders[row[1]]
    local goal = row.x and at(row.x, row.y) or place.ladders[row[2]]
    player = player and push(place, rocks, boulder, goal, player)
    t.check(player, name .. ": push " .. i)
    rocks[boulder] = nil
    if row.x then rocks[goal] = true end
  end
end

local function isPlain(place)
  local grid = MapGrid.new(place)
  return function(x, y) return grid:letter(x, y) == "c" and x < grid.width and y < grid.height end
end

solve("the ICE PATH", read(Cave[2], isPlain(Cave[2])), 1, { { 3, 5 }, { 2, 4 }, { 1, 3 }, { 4, 6 } })
local room = RoomBlocks.new(Gym[2])
solve("the GYM", read(Gym[2], function(x, y)
  return x < room.grid.width and y < room.grid.height and room:cell(x, y).coll == 0
end), 1, { { 4, x = 11, y = 3 }, { 2, 3 } })

-- On the ice one goes on until something is in the way.
local function slide(grid, stones, x, y, step)
  local function letter(cx, cy)
    if cx < 0 or cy < 0 or cx >= grid.width or cy >= grid.height or stones[at(cx, cy)] then return "#" end
    return grid:letter(cx, cy)
  end
  local function goesOn()
    local to = letter(x + step[1], y + step[2])
    return to:find("[cIKun]") and not Reach.apart(letter(x, y), to)
  end
  while goesOn() do
    x, y = x + step[1], y + step[2]
    if letter(x, y) == "K" then
      if step[2] ~= 1 then return x - step[1], y - step[2] end
      y = y + 1
    end
    if letter(x, y) ~= "I" then break end
  end
  return x, y
end

local function reached(place, stones, from)
  local grid, seen, todo = MapGrid.new(place), { [from] = true }, { from }
  while #todo > 0 do
    local x, y = cellOf(table.remove(todo))
    for _, step in ipairs(STEPS) do
      local key = at(slide(grid, stones, x, y, step))
      if not seen[key] then seen[key], todo[#todo + 1] = true, key end
    end
  end
  return seen
end

local function door(place, number) return at(place.doors[number][1], place.doors[number][2]) end
local function leads(number, from, to, stones)
  local place = Cave[number]
  t.check(reached(place, stones or {}, door(place, from))[door(place, to)],
    ("%s: from door %d to door %d"):format(place.id, from, to))
end

local stones, west = {}, Cave[3]
for _, person in ipairs(west.people) do
  if person[1] == "iceStone" then stones[at(person[2], person[3])] = true end
end
leads(1, 1, 3)
leads(1, 4, 2)
leads(1, 2, 4)
leads(2, 7, 8)
leads(4, 1, 2)
leads(4, 2, 1)
leads(5, 1, 2)
leads(5, 2, 1)
for landing = 3, 6 do
  leads(3, landing, 2, stones)
  leads(3, landing, 1, {})
end
t.check(not reached(west, {}, door(west, 1))[door(west, 2)], "without the boulders nobody gets across")

-- As in Crystal one gets on a ladder up from behind too: over the ice above the
-- one that leads out, two slides down are enough.
local Ladders = dofile("adv_across_the_sea/tests/ladders.lua")
for _, place in ipairs(Cave) do
  local walk = Reach.floorOf(place, RoomBlocks)
  Ladders.each(place, function(x, y)
    t.check(walk(x, y - 1, { 0, 1 }), ("%s: behind the ladder at %d,%d"):format(place.id, x, y))
  end)
end
local out = Cave[4]
local x, y = slide(MapGrid.new(out), {}, 5, 13, { 0, 1 })
t.equal(at(x, y), at(5, 16), "one stops behind the ladder")
t.equal(at(slide(MapGrid.new(out), {}, x, y, { 0, 1 })), door(out, 1), "and goes on to it")

-- Any boulder shows the one that waits below its hole.
local fell = {}
local field = { onBoulderMoved = function(_, boulder) fell[#fell + 1] = boulder.trainerType or 0 end }
Boulders.install(Johto, field, { ICE_STONE_1 = 71, GYM_STEP_2 = 72 }, function() return "JO_ICE_PATH_B1F" end)
field.onBoulderMoved(nil, { cellX = 13, cellY = 4 })
field.onBoulderMoved(nil, { cellX = 13, cellY = 5 })
t.equal(fell[1], 71, "its flag")
t.equal(fell[2], 0, "and nothing on the way")
t.finish()
