-- Whoever moves in a scene of Johto goes round the walls, the player and those
-- who are always there: each scene is walked from every cell where it begins,
-- and each talk from every side of who is talked to.  And nobody comes out of
-- nowhere, or is gone, where the player sees it: they walk in and out of the
-- screen, or by a door, or it happens in the dark.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local RoomBlocks, TrainStation = Kit.module("RoomBlocks"), Kit.module("TrainStation")

local WAYS = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local SIDES = { up = { 0, 1 }, down = { 0, -1 }, left = { 1, 0 }, right = { -1, 0 } } -- of who the player faces
local BRANCHES = { "yes", "no", "won", "lost" }
local SPEEDS = { run = 1, leap = 2 }
local SEEN = { x = 7, y = 5 } -- cells of the screen to each side of the player
-- What is not people, or was in a battle, or in a disguise, or leaps away, or
-- goes back into its BALL.
local SUDDEN = {}
for name in ("tree red lapras hoOh lugia suicune grass fire water falseDirector petrel dragonite"):gmatch("%S+") do
  SUDDEN[name] = true
end
local THINGS = { "^electrode", "^hatch", "^whirlpool", "^cabinet" }

local function key(x, y) return x .. "," .. y end

local function isWalked(step, x, y)
  for _, way in pairs(WAYS) do
    local nx, ny = step(x - way[1], y - way[2], way)
    if nx == x and ny == y then return true end
  end
  return false
end

local function sizeOf(place)
  local rows = {}
  for row in (place.grid or ""):gmatch("%S+") do rows[#rows + 1] = row end
  return #(rows[1] or ""), #rows
end

-- The map beside this one where a cell is, and the cell there.
local function beside(places, place, x, y)
  local width, height = sizeOf(place)
  for _, link in ipairs(place.connections or {}) do
    local other = places[link.map]
    if other then
      local w, h = sizeOf(other)
      if link.dir == "east" and x >= width then return other, x - width, y - link.offset end
      if link.dir == "west" and x < 0 then return other, x + w, y - link.offset end
      if link.dir == "south" and y >= height then return other, x - link.offset, y - height end
      if link.dir == "north" and y < 0 then return other, x - link.offset, y + h end
    end
  end
end

-- Walls, doors and nobody: what a cell is by itself.
local function groundOf(place, places)
  local step, doors, known = Reach.floorOf(place, RoomBlocks), {}, {}
  if not step then return function() return true end end
  for _, door in ipairs(place.doors or {}) do doors[key(door[1], door[2])] = true end
  return function(x, y)
    local cell = key(x, y)
    if known[cell] == nil then
      local other, ox, oy = beside(places, place, x, y)
      local floor = other and Reach.floorOf(other, RoomBlocks) or step
      known[cell] = doors[cell] or isWalked(floor, ox or x, oy or y)
    end
    return known[cell]
  end
end

-- What a scene begins with: where everybody stands, by name.
local function standing(place)
  local at = {}
  for i, person in ipairs(place.people or {}) do
    local name = person.name or person[1]
    if at[name] then name = name .. i end
    at[name] = { person[2], person[3], isThere = not person.hidden and person[1] ~= "OBJ_EVENT_GFX_ITEM_BALL" }
  end
  return at
end

local function copy(state)
  local out = { facing = state.facing, isLost = state.isLost, at = {} }
  for name, cell in pairs(state.at) do out.at[name] = { cell[1], cell[2], isThere = cell.isThere } end
  return out
end

local function written(state)
  local out = {}
  for name, cell in pairs(state.at) do out[#out + 1] = name .. key(cell[1], cell[2]) .. tostring(cell.isThere) end
  table.sort(out)
  return table.concat(out, ";")
end

local Walk = {}
Walk.__index = Walk

function Walk:blame(who, words, x, y)
  self.faults[("%s %s at %d,%d"):format(who, words, x, y)] = true
end

function Walk:enters(state, who, x, y, partner)
  if not self.ground(x, y) then self:blame(who, "walks into a wall", x, y) end
  for name, cell in pairs(state.at) do
    if name ~= who and name ~= partner and cell.isThere and cell[1] == x and cell[2] == y then
      self:blame(who, "walks over " .. name, x, y)
    end
  end
end

function Walk:move(state, who, words, partner)
  local cell = assert(state.at[who], who)
  cell.isThere = true
  for _, word in ipairs(words) do
    local speed, way = word:match("^(%a+) (%a+)$")
    local by = WAYS[way or word]
    for _ = 1, way and SPEEDS[speed] or (by and not way) and 1 or 0 do
      cell[1], cell[2] = cell[1] + by[1], cell[2] + by[2]
      if speed ~= "leap" then self:enters(state, who, cell[1], cell[2], partner) end
    end
  end
end

local function isSudden(name)
  for _, pattern in ipairs(THINGS) do if name:match(pattern) then return true end end
  return SUDDEN[name]
end

function Walk:sees(state, who, words)
  local cell, player = state.at[who], state.at.player
  local isSeen = math.abs(cell[1] - player[1]) <= SEEN.x and math.abs(cell[2] - player[2]) <= SEEN.y
  if isSeen and not self.isDark and not isSudden(who) and not self.doors[key(cell[1], cell[2])] then
    self:blame(who, words .. " in sight", cell[1], cell[2])
  end
end

local ACTS = {}
function ACTS.walk(walk, state, step) walk:move(state, step[2], { unpack(step, 3) }) end
function ACTS.together(walk, state, step)
  walk:move(state, step[2], { unpack(step, 4) }, step[3])
  walk:move(state, step[3], { unpack(step, 4) }, step[2])
end
function ACTS.follow(walk, state, step)
  local ahead = { unpack(step, 4) }
  local behind = { unpack(step, 3, #step - 1) }
  local first, who = state.at.player, state.at[step[2]]
  local way = WAYS[step[3]]
  if first[1] + way[1] ~= who[1] or first[2] + way[2] ~= who[2] then
    walk:blame("player", "is not beside " .. step[2], first[1], first[2])
  end
  walk:move(state, step[2], ahead, "player")
  walk:move(state, "player", behind, step[2])
end
function ACTS.place(_, state, step)
  local cell = state.at[step[2]]
  cell[1], cell[2] = step[3], step[4]
end
function ACTS.appear(walk, state, step)
  local cell = state.at[step[2]]
  walk:enters(state, step[2], cell[1], cell[2])
  walk:sees(state, step[2], "appears")
  cell.isThere = true
end
function ACTS.leave(walk, state, step)
  walk:sees(state, step[2], "vanishes")
  state.at[step[2]].isThere = false
end

-- The one who runs through the trees of ILEX has a suite of his own
-- (farfetchd_test.lua): where he stands is in a variable.
local ELSEWHERE = { duck = true }
local ENDS = { go = true, drop = true, stop = true, ride = true, theirs = true }

local function branchesOf(step, state)
  if step[1] == "ifFacing" and state.facing then return { (state.facing == step[2] and step.yes or step.no) or {} } end
  if step[1] == "ifAt" then
    local cell = state.at[step[2]]
    return { (cell[1] == step[3] and cell[2] == step[4] and step.yes or step.no) or {} }
  end
  local out = {}
  for _, name in ipairs(BRANCHES) do out[#out + 1] = step[name] end
  for _, case in ipairs(step.cases or {}) do out[#out + 1] = case end
  if #out == 1 and step[1] ~= "fight" then out[#out + 1] = {} end
  if step[1] == "dark" or step[1] == "purse" then out[1] = { unpack(step, 2) } end
  return out
end

-- Every way a scene can go, from a list of states to those it ends with.
function Walk:steps(steps, states)
  for _, step in ipairs(steps) do
    if ENDS[step[1]] then return {} end
    local after, seen = {}, {}
    local function keep(state)
      local id = written(state)
      if not seen[id] then seen[id] = true after[#after + 1] = state end
    end
    for _, state in ipairs(states) do
      if ACTS[step[1]] then ACTS[step[1]](self, state, step) end
      local branches, wasDark = branchesOf(step, state), self.isDark
      self.isDark = wasDark or step[1] == "dark"
      for _, branch in ipairs(branches) do
        for _, one in ipairs(self:steps(branch, { copy(state) })) do keep(one) end
      end
      self.isDark = wasDark
      if #branches == 0 then keep(state) end
    end
    states = after
  end
  return states
end

local function begin(place, x, y, facing)
  local state = { at = standing(place), facing = facing }
  state.at.player = { x, y, isThere = true }
  return state
end

local function faultsOf(place, ground, steps, x, y, facing)
  local walk = setmetatable({ ground = ground, faults = {}, doors = {} }, Walk)
  for _, door in ipairs(place.doors or {}) do walk.doors[key(door[1], door[2])] = true end
  walk:steps(steps, { begin(place, x, y, facing) })
  local out = {}
  for fault in pairs(walk.faults) do out[#out + 1] = fault end
  table.sort(out)
  return table.concat(out, "; ")
end

local walked = 0
local function check(place, what, x, y, faults)
  walked = walked + 1
  t.check(faults == "", ("%s: %s with the player at %d,%d: %s"):format(place.id, what, x, y, faults))
end

local function checkCells(place, ground, scene)
  for _, cell in ipairs(scene.cells) do
    check(place, "scene", cell[1], cell[2], faultsOf(place, ground, scene.steps, cell[1], cell[2]))
  end
end

-- The cells where one comes into a map: its doors, and where a scene or the
-- train of another one leaves the player.
local arrivals = {}
local function arrives(id, x, y)
  arrivals[id] = arrivals[id] or {}
  table.insert(arrivals[id], { x, y })
end

local function findArrivals(steps)
  if type(steps) ~= "table" then return end
  if steps[1] == "go" or steps[1] == "drop" then arrives(steps[2], steps[3], steps[4]) end
  for _, inner in pairs(steps) do findArrivals(inner) end
end

local function listArrivals(places)
  for _, place in ipairs(places) do
    for _, door in ipairs(place.doors or {}) do arrives(place.id, Reach.standsBefore(door)) end
    local isStation = place.room and place.room.walls == "station"
    if isStation then arrives(place.id, TrainStation.PLATFORM.x, TrainStation.PLATFORM.y) end
    findArrivals(place.scenes)
    for _, person in ipairs(place.people or {}) do findArrivals(person.talk) findArrivals(person.won) end
  end
end

-- A scene of whoever comes in: by one of the ways, at least, it goes well.
local function checkArrival(place, ground, scene)
  local worst, x, y
  for _, cell in ipairs(arrivals[place.id] or {}) do
    x, y = cell[1], cell[2]
    worst = faultsOf(place, ground, scene.steps, x, y)
    if worst == "" then break end
  end
  if worst then check(place, "arrival", x, y, worst) end
end

local function isDoor(place, x, y)
  for _, door in ipairs(place.doors or {}) do
    if door[1] == x and door[2] == y then return true end
  end
  return false
end

local function checkTalk(place, ground, person, steps)
  for facing, side in pairs(SIDES) do
    local x, y = person[2] + side[1], person[3] + side[2]
    local isTaken = false
    for _, cell in pairs(standing(place)) do
      isTaken = isTaken or cell.isThere and cell[1] == x and cell[2] == y
    end
    if ground(x, y) and not isTaken and not isDoor(place, x, y) then
      check(place, "talk with " .. (person.name or person[1]), x, y, faultsOf(place, ground, steps, x, y, facing))
    end
  end
end

local places = Kit.module("Johto").places
listArrivals(places)
local byId = {}
for _, place in ipairs(places) do byId[place.id] = place end
for _, place in ipairs(places) do
  local ground = groundOf(place, byId)
  for _, scene in ipairs(place.scenes or {}) do
    (scene.cells and checkCells or checkArrival)(place, ground, scene)
  end
  for _, person in ipairs(place.people or {}) do
    for _, steps in ipairs(ELSEWHERE[person.name] and {} or { person.talk or {}, person.won or {} }) do
      checkTalk(place, ground, person, steps)
    end
  end
end
t.check(walked > 200, "the scenes of Johto that are walked")

t.finish()
