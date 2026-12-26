-- The map in the POKéPAD's look: the land read from a game's picture, its
-- routes, its drawings and its tabs.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local MapLand, MapRoads = Kit.module("MapLand"), Kit.module("MapRoads")
local MapMarks, MapPainting = Kit.module("MapMarks"), Kit.module("MapPainting")
local RegionSheet, PadMap = Kit.module("RegionSheet"), Kit.module("PadMap")
local JohtoPlaces, OwnMapPicture = Kit.module("JohtoPlaces"), Kit.module("OwnMapPicture")

local W, H = MapLand.WIDTH, MapLand.HEIGHT
local LOW, HIGH, ROUTE, WATER, TOWN = 0x198408, 0xadf73a, 0xe6a500, 0x90b8f8, 0x123456

-- Land to the left, higher at the top; a route through its lower half, with a
-- town at the end; the sea to the right.
local function picture(x, y)
  if x >= 112 then return WATER end
  if x >= 80 and x < 88 and y >= 80 and y < 88 then return TOWN end
  if y >= 82 and y < 86 then return ROUTE end
  return y < 40 and HIGH or LOW
end
local land = MapLand.read(picture, { { 10, 10 } })
t.equal(MapLand.at(land, 20, 10), 5, "the highest ground")
t.equal(MapLand.at(land, 20, 100), 1, "the lowest")
t.equal(MapLand.at(land, 20, 83), 1, "a route is the ground under it")
t.equal(MapLand.at(land, 84, 84), 1, "and so is a town")
t.equal(MapLand.at(land, 150, 50), MapLand.SEA, "the sea")
t.equal(MapLand.at(land, -1, 500), MapLand.SEA, "and past the edges")
t.equal(MapLand.read(function() return TOWN end, {}), nil, "a picture with other colours is not read")
t.check(MapLand.isWet(picture, 20, 3) and not MapLand.isWet(picture, 3, 3), "which squares are water")

-- The ways between squares.
local function squares(list)
  local out = {}
  for _, one in ipairs(list) do out[one[2] * 28 + one[1]] = { sec = one[3], isSea = one[4] } end
  return out
end
local links = MapRoads.links(squares({ { 1, 1, 1 }, { 2, 1, 2 }, { 2, 2, 3, true }, { 27, 1, 4 }, { 0, 2, 5 } }))
t.equal(#links, 2, "only squares side by side are joined, and no row goes on in the next")
t.check(not links[1].isSea and links[2].isSea and links[2].isDown, "by land, and by sea")
t.equal(#MapRoads.links(squares({ { 1, 1, 1, true }, { 2, 1, 1, true }, { 1, 2, 1, true }, { 2, 2, 1, true } })), 0,
  "a wide sea has no line")
local road, lane = MapRoads.trace(links)
t.check(road[11 * W + 11] and road[12 * W + 20] and not road[13 * W + 11], "a route is two pixels wide")
t.check(lane[11 * W + 19] and not lane[13 * W + 19], "a line of dots over the sea")

-- The painting: every pixel has a colour, and it is the same every time.
local function painted(ground, places, rule)
  local out, again = MapPainting.paint(ground, places, rule), MapPainting.paint(ground, places, rule)
  for i = 0, W * H - 1 do
    if type(out[i]) ~= "string" or #out[i] ~= 6 or out[i] ~= again[i] then return false end
  end
  return out[-1] == nil and out[W * H] == nil
end
t.check(painted(land, squares({ { 1, 1, 1 }, { 2, 1, 2 }, { 27, 14, 3 }, { 27, 13, 3 } })), "the whole page is painted")
t.check(painted(OwnMapPicture.land(Kit.module("JohtoLand")), {}), "Johto's too")

-- The drawings.
for region, cities in pairs(MapMarks.CITIES) do
  for id, one in pairs(cities) do
    for _, shape in ipairs({ one, MapMarks.dull(one) }) do
      local isWhole = true
      for _, row in ipairs(shape.rows) do
        isWhole = isWhole and #row == #shape.rows[1]
        for letter in row:gmatch("[^.s]") do isWhole = isWhole and shape.colors[letter] ~= nil end
      end
      t.check(isWhole, region .. "'s drawing " .. id .. " has all its colours")
    end
  end
end
for _, place in ipairs(JohtoPlaces) do
  if place.town then t.check(MapMarks.CITIES.johto[place.name], place.name .. " has a drawing") end
end
local dull = MapMarks.dull(MapMarks.CITIES.kanto[88])
t.equal(dull.colors.a, "2c2030", "a grey city keeps its outline")
t.check(dull.colors.B:sub(1, 2) == dull.colors.B:sub(3, 4), "and its roof is grey")

-- One drawing for all the squares of a city, inside the page.
local mark = { x = -8, y = -6, rows = { ("a"):rep(17), ("a"):rep(17) } }
local marks = RegionSheet.marksOf({
  [0] = { sec = 7, mark = mark, isCity = true }, [28] = { sec = 7, mark = mark, isCity = true },
  [30] = { sec = 8, mark = mark }, [31] = { sec = 8, mark = mark }, [40] = { sec = 9 },
})
t.equal(#marks, 3, "a city once, a cave in each of its squares")
t.check(marks[3].isCity and marks[3].x == 0 and marks[3].y == 2, "the city last, and not cut by the edge")

-- The tabs.
local kanto, one, two, johto = { name = "KANTO" }, { name = "SEVII 1-3" }, { name = "SEVII 4-5" }, { name = "JOHTO" }
local tabs, open = PadMap.tabs({ kanto, one, two, johto }, two)
t.check(#tabs == 3 and open == 2 and tabs[2].name == "SEVII 4-5", "the Sevii Islands share a tab")
tabs, open = PadMap.tabs({ kanto, one, two, johto }, johto)
t.check(open == 3 and tabs[2].name == "SEVII", "which is closed by its first word")

t.finish("pad_map_test")
