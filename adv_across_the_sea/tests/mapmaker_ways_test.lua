-- The mapmaker in Johto (src/MapmakerJohto.lua): he stands and walks where
-- there is ground, nobody gets by without meeting him, and he shuts no way.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local RoomBlocks = Kit.module("RoomBlocks")
local Story = Kit.module("MapmakerJohto").join(Kit.module("Mapmaker"))

local STEP = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
-- Two cells of a road, one at each side of the meeting.
local ENDS = {
  route30 = { { 8, 50 }, { 8, 0 } }, route34 = { { 21, 36 }, { 17, 0 } },
  route39 = { { 12, 30 }, { 12, 37 } }, route26 = { { 14, 25 }, { 12, 10 } },
}
local function key(x, y) return x .. "," .. y end

local places = {}
for _, place in ipairs(Kit.module("Johto").places) do places[place.id] = place end

local function standing(place)
  local out = {}
  for _, person in ipairs(place.people) do
    if not person.hidden then out[key(person[2], person[3])] = true end
  end
  return out
end

-- `ground` is what is reached from `from` on foot, past nobody.
local function groundOf(place, from)
  local step = Reach.floorOf(place, RoomBlocks)
  return Reach.among(step, {}, from[1], from[2]), step
end

local function checkWalk(row, ground, people, x, y, way, name)
  for _, side in ipairs(way) do
    x, y = x + STEP[side][1], y + STEP[side][2]
    t.check(ground[key(x, y)] and not people[key(x, y)], ("%s: %s over %d,%d"):format(row.id or row.map, name, x, y))
  end
  return x, y
end

-- What it takes an HM to cross: he is met before.
local function shutOf(place)
  local out, y = {}, 0
  for line in place.grid:gmatch("%S+") do
    for x in line:gmatch("()[~W]") do out[key(x - 1, y)] = true end
    y = y + 1
  end
  for _, person in ipairs(place.people) do
    if person[1] == "OBJ_EVENT_GFX_CUT_TREE" then out[key(person[2], person[3])] = true end
  end
  return out
end

local function checkMeeting(row)
  local ends, place = ENDS[row.id], places[row.map]
  local ground, step = groundOf(place, ends[1])
  local people, cells = standing(place), shutOf(place)
  t.check(ground[key(ends[2][1], ends[2][2])], row.id .. ": a road from one end to the other")
  t.check(ground[key(row.at.x, row.at.y)] and not people[key(row.at.x, row.at.y)], row.id .. ": he stands on it")
  for _, spot in ipairs(row.spots) do
    cells[key(spot.x, spot.y)] = true
    local x, y = checkWalk(row, ground, people, row.at.x, row.at.y, spot.walk, "he comes")
    checkWalk(row, ground, people, x, y, row.leaves, "he leaves")
  end
  local past = Reach.among(step, cells, ends[1][1], ends[1][2])
  t.check(not past[key(ends[2][1], ends[2][2])], row.id .. ": and nobody goes around him")
end

local met = 0
for _, list in ipairs({ Story.meetings, Story.road }) do
  for _, row in ipairs(list) do
    if row.region == "johto" then
      checkMeeting(row)
      met = met + 1
    end
  end
end
t.equal(met, 4, "his meetings in Johto")

local shore
for _, one in ipairs(Kit.module("Shores")) do shore = one.region == "johto" and one or shore end
local landing = Story.landings[#Story.landings]
local town = places[landing.map]
local ground = groundOf(town, { shore.landing.lands.x, shore.landing.lands.y })
local people = standing(town)
local x, y = checkWalk(landing, ground, people, landing.at.x, landing.at.y, landing.walk, "he comes")
local look = STEP[landing.turn]
t.check(x == shore.landing.lands.x + look[1] and y == shore.landing.lands.y + look[2],
  "beside who gets off the boat")
checkWalk(landing, ground, people, x, y, landing.leaves, "he leaves")

local pier = Story.finale.piers[3]
local city = places[pier.map]
local free, step = groundOf(city, { shore.harbour.lands.x, shore.harbour.lands.y })
local captain = shore.harbour.captain
local shut = { [key(pier.at.x, pier.at.y)] = true, [key(captain.x, captain.y)] = true }
t.check(free[key(pier.at.x, pier.at.y)] and (pier.at.x ~= captain.x or pier.at.y ~= captain.y), "a cell of the pier")
local after = Reach.among(step, shut, shore.harbour.lands.x, shore.harbour.lands.y)
for cell in pairs(free) do t.check(after[cell] or shut[cell], "with him on the pier one still gets to " .. cell) end

t.finish()
