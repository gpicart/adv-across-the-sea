-- The MAGNET TRAIN: Saffron City's station among the city's own blocks, its
-- door, and the way of the train on the screen.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local AddedBlocks, Picture = Kit.module("AddedBlocks"), Kit.module("Picture")
local SaffronStation, TrainRide = Kit.module("SaffronStation"), Kit.module("TrainRide")
local Johto, OwnScripts = Kit.module("Johto"), Kit.module("OwnScripts")

local function u16(value) return string.char(value % 256, math.floor(value / 256)) end
local function read16(blob, at) return blob:byte(at) + blob:byte(at + 1) * 256 end
local function sheetOf(numbers)
  local out = { "SVMI", string.char(1, 2), u16(#numbers), u16(16), u16(1) }
  for _, number in ipairs(numbers) do out[#out + 1] = u16(number) end
  for i = 1, #numbers do out[#out + 1] = string.char(i):rep(256) end
  return table.concat(out)
end

-- More blocks for a set of tiles.
local RED = { 255, 0, 0 }
local picture = Picture.draw(16, 32, function(c) c:box(RED, 0, 0, 1, 32) end)
local added = AddedBlocks.new(picture, 7, 0x400, 1)
local sheet = added:sheet("mids.idx", sheetOf({ 5, 7 }))
t.equal(read16(sheet, 7) .. " " .. read16(sheet, 11), "4 1", "two more blocks, in the same row")
t.equal(read16(sheet, 17) .. " " .. read16(sheet, 19), "1024 1025", "with their numbers after the others")
t.equal(sheet:byte(21), 1, "the first of its own is as it was")
local first, second = 21 + 2 * 256, 21 + 3 * 256
t.equal(sheet:byte(first) .. " " .. sheet:byte(first + 1), "2 2", "under the roof there is only the ground")
t.equal(sheet:byte(second) .. " " .. sheet:byte(second + 1), 13 * 16 + 1 .. " 2", "a wall is over the ground")
local over = added:sheet("mids_over.idx", sheetOf({ 5, 7 }))
t.equal(over:byte(first) .. " " .. over:byte(first + 1) .. " " .. over:byte(second), 13 * 16 + 1 .. " 0 0",
  "the roof is over the people")
local colors = added:palettes(("\0"):rep(8 + 512))
t.equal(#colors .. " " .. read16(colors, 9 + (13 * 16 + 1) * 2), "520 31", "its red is among the free colours")

local cache = { read = function(_, rel) return rel:find("mids") and sheetOf({ 7 }) or rel end }
added:install(cache, "/native/fr.town/")
t.equal(read16(cache:read("x/native/fr.town/mids.idx"), 7), 3, "the set is read with them")
t.equal(read16(cache:read("x/native/fr.other/mids.idx"), 7), 1, "and another one is not touched")
t.equal(cache:read("x/native/fr.town/tilesets.txt"), "x/native/fr.town/tilesets.txt", "nor its other files")

-- The city with the station.
local WIDTH, HEIGHT = 66, 55
local function cityOf()
  local cells = {}
  for i = 1, WIDTH * HEIGHT do cells[i] = { mid = 1, coll = 0, elev = 3 } end
  return { width = WIDTH, height = HEIGHT, cells = cells }
end
local city = { midLayout = cityOf(), warps = { {}, {} }, regionMapSectionId = 9 }
local before = city.midLayout.cells
local maps = { FR_SAFFRON_CITY = city, FR_SAFFRON_STATION = { warps = { {} } } }
local does = { behaviors = { ["fr." .. SaffronStation.PAIR] = {} } }
SaffronStation.build(maps, does, "fr.")
local cells, door = city.midLayout.cells, SaffronStation.DOOR
local function at(x, y) return cells[y * WIDTH + x + 1] end
t.check(cells ~= before and before[door.y * WIDTH + door.x + 1].mid == 1, "the city's own cells are kept")
t.equal(at(door.x, door.y).coll .. " " .. at(door.x, door.y + 1).coll, "0 0", "its door is walked into from the street")
t.check(at(door.x - 1, door.y).coll > 0 and at(door.x + 1, door.y).coll > 0, "and not the walls beside it")
t.equal(does.behaviors["fr." .. SaffronStation.PAIR][at(door.x, door.y).mid], 0x69, "it is a door")
t.equal(city.warps[3].destMap .. " " .. city.warps[3].destWarp, "FR_SAFFRON_STATION 1", "that leads to the station")
t.equal(maps.FR_SAFFRON_STATION.warps[1].destWarp, 3, "and back")
t.check(at(SaffronStation.SIGN.x, SaffronStation.SIGN.y).coll > 0, "its sign is read, not walked")

-- It opens as Goldenrod City's.
local place, theirs = nil, nil
for _, one in ipairs(Johto.places) do
  for _, row in ipairs(one.doors) do
    if row.to == SaffronStation.TWIN and row[3] == "door" then place, theirs = one, row end
  end
end
local town = { numbers = {}, key = function(_, x, y) return y * 100 + x end }
town.numbers[theirs[2] * 100 + theirs[1] + 1] = 77
local doors = { import = { blocks = { [place.id] = town } },
  list = function() return { doors = { theirs = "frames" }, by_mid = { [77] = { tile = "theirs" } } } end }
local list = { doors = {}, by_mid = {} }
SaffronStation.addDoor(list, doors, Johto.places)
t.equal(list.doors.theirs .. " " .. list.by_mid[at(door.x, door.y).mid].tile, "frames theirs", "the same door")

-- Both stations: who walks in the scenes does it over free cells, and one gets
-- to the officer from the door, but not past him.
local TrainStation, RoomBlocks = Kit.module("TrainStation"), Kit.module("RoomBlocks")
local WAYS = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local function walk(room, from, steps)
  local x, y = from[1], from[2]
  for i = 3, #steps do
    local way = WAYS[steps[i]]
    if way then
      x, y = x + way[1], y + way[2]
      if room:cell(x, y).coll ~= 0 then return "a wall" end
    end
  end
  return x .. "," .. y
end
for _, one in ipairs(Johto.places) do
  if one.id == SaffronStation.TWIN or one.id == SaffronStation.INSIDE then
    local room, who, way = RoomBlocks.new(one), one.people[1], one.doors[1]
    local steps, platform = one.scenes[1].steps, TrainStation.PLATFORM
    t.equal(walk(room, { who[2], who[3] }, steps[1]), "6,6", one.id .. ": the officer lets one by")
    t.equal(walk(room, { platform.x, platform.y }, steps[2]), "7,8", "who comes out goes past the gates")
    t.equal(walk(room, { 6, 6 }, steps[3]), who[2] .. "," .. who[3], "and the officer is back")
    t.check(room:cell(6, 7).coll > 0 and room:cell(8, 7).coll > 0, "nobody goes round him")
    for y = 8, way[2] do t.equal(room:cell(way[1], y).coll, 0, "free from the door, row " .. y) end
  end
end

-- The ride.
t.equal(TrainRide.ahead(0) .. " " .. TrainRide.ahead(200) .. " " .. TrainRide.ahead(450), "-260 0 260",
  "it comes in, stays and goes away")
t.equal(OwnScripts.RIDES.kanto .. OwnScripts.RIDES.johto, "12", "a ride has a number")
t.finish()
