-- Johto's stairs between floors: what one presses against is their solid
-- column, their door's cell is free, and nobody stands on them.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, Furniture = Kit.module("Johto"), Kit.module("Furniture")
local RoomBlocks, SideStairs = Kit.module("RoomBlocks"), Kit.module("SideStairs")

local SIDE = { stairsUp = 1, stairsRight = 1, stairsLeft = -1, stairsDown = -1 }
local OWN = {} -- the pieces of src/SideStairs.lua
for dye in pairs(SideStairs.DYES) do OWN[#OWN + 1] = dye end

local places = {}
for _, place in ipairs(Johto.places) do places[place.id] = place end

local function isOwn(name)
  for _, dye in ipairs(OWN) do
    if name:find("^" .. dye .. "Up") or name:find("^" .. dye .. "Down") then return true end
  end
  return false
end

-- Whether the solid part of these stairs is on a cell.
local function covers(thing, x, y)
  local line = Furniture.pieces[thing[1]].solid[y - thing[3] + 1] or ""
  return x >= thing[2] and line:sub(x - thing[2] + 1, x - thing[2] + 1) == "#"
end

local function checkPeople(place, thing)
  for _, who in ipairs(place.people or {}) do
    t.check(not covers(thing, who[2], who[3]), ("%s: %s is not on the stairs"):format(place.id, who.name or who[1]))
  end
end

-- In the RADIO TOWER, those that go up end against a wall, never in the open.
local function checkWall(place, room, thing)
  local side = thing[1]:match("^studioUp(%a+)$")
  if not side then return end
  local x = side == "Left" and thing[2] - 1 or thing[2] + 2
  t.check(side == "Left" or side == "Right", place.id .. ": its stairs need no post")
  t.check(room:cell(x, thing[3]).coll ~= 0, ("%s: a wall at %d,%d"):format(place.id, x, thing[3]))
end

local count = 0
local function checkDoor(place, room, door)
  local side, what = SIDE[door[3]], ("%s %d,%d"):format(place.id, door[1], door[2])
  count = count + 1
  t.equal(room:cell(door[1], door[2]).coll, 0, what .. ": one stands before them")
  t.check(room:cell(door[1] + side, door[2]).coll ~= 0, what .. ": and presses against them")
  t.equal(places[door.to].doors[door.at].to, place.id, what .. ": and back")
end

for _, place in ipairs(Johto.places) do
  local has = false
  for _, thing in ipairs(place.room and place.things or {}) do
    if isOwn(thing[1]) then
      has = true
      checkPeople(place, thing)
    end
  end
  if has then
    local room = RoomBlocks.new(place)
    for _, thing in ipairs(place.things) do checkWall(place, room, thing) end
    for _, door in ipairs(place.doors) do if SIDE[door[3]] then checkDoor(place, room, door) end end
  end
end
t.equal(count, 58, "those of the towers, the hideout and what is under Goldenrod")

local row, kind = SideStairs.at("tin", "UpLeftPost", 5, 10)
t.equal(table.concat(row, " ") .. " " .. kind, "tinUpLeftPost 4 9 stairsLeft", "a cell up and to the left")
t.finish()
