-- Johto's places on the map: every map has one, with a square of its own.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, PlaceChart, OwnTravel = Kit.module("Johto"), Kit.module("PlaceChart"), Kit.module("OwnTravel")
local OwnMapPicture, OwnMapRow = Kit.module("OwnMapPicture"), Kit.module("OwnMapRow")
local places = PlaceChart.new(Johto)

-- The numbers go in saves: they never change.
t.equal(#places.list, 50, "how many places")
t.equal(places.list[1].number .. " " .. places.list[1].name, "1238 NEW BARK TOWN", "the first")
t.equal(places.list[39].number .. " " .. places.list[39].name, "1276 OLIVINE LIGHTHOUSE", "the last of a lap")
t.equal(places.list[40].number .. " " .. places.list[40].name, "1494 UNION CAVE", "the first of the next")
t.equal(places.list[48].number .. " " .. places.list[48].name, "1502 VICTORY ROAD", "the last")
for _, place in ipairs(places.list) do
  local byte = place.number % 256
  t.check(byte > 213 and byte < 253, place.name .. "'s number is nowhere for a cartridge")
end

-- Every map.
local used = {}
for _, map in ipairs(Johto.places) do
  local place = places:of(map.id)
  if map.id:find("^JO_") then t.check(place ~= nil, map.id .. " has a place") end
  if place then used[place] = true end
end
for _, place in ipairs(places.list) do t.check(used[place], place.name .. " has a map") end
t.equal(places:of("JO_ROUTE_32_CENTER").name, "ROUTE 32", "a house of a route")
t.equal(places:of("JO_LAKE_GURUS_HOUSE").name, "LAKE OF RAGE", "one of the lake")
t.equal(places:numberOf("FR_PALLET_TOWN"), nil, "a map of another region")

-- The grid, which stops at two places on one square.
local over, under = places:grids()
t.equal(places.byNumber[over[10][20]].name, "NEW BARK TOWN", "a town's square")
t.equal(places.byNumber[under[3][10]].name, "TIN TOWER", "a tower in a city")
t.equal(over[0][0], nil, "nothing there")

-- Where the player is.
local function size(id)
  local map = places.maps[id]
  local rows, width = 0, 0
  for line in map.grid:gmatch("%S+") do rows, width = rows + 1, #line end
  return width, rows
end
local function at(id, x, y)
  local column, row = places:square(id, x, y, size)
  return column .. "," .. row
end
t.equal(at("JO_ROUTE_32", 5, 0), "12,6", "the top of a road")
t.equal(at("JO_ROUTE_32", 5, select(2, size("JO_ROUTE_32")) - 1), "12,12", "its foot")
t.equal(at("JO_ROUTE_32_CENTER", 1, 1), "12,11", "a house is where its door is")
t.equal(at("JO_ROUTE_41", 0, 60), "2,9", "a road that turns")
t.equal(at("JO_TIN_TOWER_5F", 3, 3), "10,3", "a tower")
for _, map in ipairs(Johto.places) do
  if places:of(map.id) then t.check(places:square(map.id, 3, 3, size) ~= nil, map.id .. " has a square") end
end

-- Fly: each town's Center, or the player's house, on a cell under the door.
local landings, count = places:landings(), 0
for number, landing in pairs(landings) do
  count = count + 1
  t.equal(places:of(landing.map).number, number, landing.map .. " is the town's")
end
t.equal(count, 12, "ten towns, the League and MT. SILVER")
t.equal(landings[1238].x .. "," .. landings[1238].y, "30,12", "in front of the player's house")

-- What was seen.
local saved, flags = {}, {}
local travel = OwnTravel.new(places, {
  get = function(_, key) return saved[key] end, set = function(_, key, value) saved[key] = value end,
}, function(name) return flags[name] == true end)
local violet = places:numberOf("JO_VIOLET_CITY")
t.check(not travel:seen(violet), "nobody was there")
flags.ZEPHYR_BADGE = true
t.check(travel:seen(violet), "a save of before knows it by its badge")
flags.ZEPHYR_BADGE = nil
travel:entered("JO_VIOLET_CITY")
travel:entered("JO_ROUTE_31")
travel:entered("FR_PALLET_TOWN")
t.check(travel:seen(violet) and travel:seen(places:numberOf("JO_ROUTE_31")), "and what was walked is kept")
for _, place in ipairs(places.list) do
  t.check(not place.known or Johto.story.flags[place.known], place.name .. " is known by a flag there is")
end

-- The drawing.
local heights = OwnMapPicture.heights(Johto.map.land)
for y = 0, 119 do t.check(heights[y] and heights[y][223] and not heights[y][224], "line " .. y .. " is whole") end
local pixel = OwnMapPicture.sampler(Johto.map.land, places)
t.check(pixel(0, 0)[3] > 0.9 and pixel(100, 60)[2] > pixel(100, 60)[3], "sea at the corner, and land")

-- The page, as the screen reads it.
local row = OwnMapRow.new(Johto, { Map = { current = "JO_ROUTE_32" } },
  { owns = function(id) return id:find("^JO_") ~= nil end, save = {} })
local map = row:newMap({ mapsecs = { NONE = 213 }, layers = {} })
local page = map.pages[1]
t.equal(page.name, "JOHTO", "its name")
t.equal(page.manifest.layout[11][21], 1238, "a town in Emerald's grid")
t.check(row.here() and map.landings[1238] ~= nil, "the player is there")
t.finish()
