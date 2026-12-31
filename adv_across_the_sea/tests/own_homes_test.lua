-- The house for sale in Celadon City: what it changes of the city, its lock,
-- its room, and what is said about it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local CeladonHouse, Homes = Kit.module("CeladonHouse"), Kit.module("Homes")
local HouseSale = Kit.module("HouseSale")
local OwnEvents, OwnScripts = Kit.module("OwnEvents"), Kit.module("OwnScripts")
local RoomBlocks = Kit.module("RoomBlocks")
local WIDE, HIGH, SOLID = 60, 40, 7
local DOOR, home = CeladonHouse.DOOR, Homes.places[1]

-- The city, all trees.
local trees = {}
for i = 1, WIDE * HIGH do trees[i] = { mid = 30, coll = SOLID, elev = 0 } end
local city = { midLayout = { width = WIDE, height = HIGH, cells = trees }, warps = { {}, {} }, regionMapSectionId = 9 }
local inside = { warps = { { x = 6, y = 9 } } }
local outside = {}
local maps = { [CeladonHouse.MAP] = city, [CeladonHouse.INSIDE] = inside, [CeladonHouse.YARD] = outside }
CeladonHouse.build(maps)
HouseSale.join(maps, CeladonHouse)
local function at(x, y) return city.midLayout.cells[y * WIDE + x + 1] end
local changed = 0
for i, cell in ipairs(city.midLayout.cells) do changed = changed + (cell ~= trees[i] and 1 or 0) end
t.equal(changed, 2 + 2 + 5 * 4 + 1, "only its own cells")
t.equal(at(DOOR.x, DOOR.y).mid .. " " .. at(DOOR.x, DOOR.y).coll, "61 113", "a door of the city's")
t.equal(at(DOOR.x + 1, DOOR.y).coll, SOLID, "between walls")
t.equal(at(52, 6).coll .. at(52, 7).coll .. at(52, 8).coll, "007", "one walks behind it")
t.equal(at(51, 9), trees[9 * WIDE + 52], "the alley is not touched")
local way = city.warps[3]
t.equal(way.x .. "," .. way.y .. " " .. way.destMap .. " " .. way.destWarp, "53,11 FR_CELADON_HOME 1", "the way in")
t.equal(inside.warps[1].destWarp .. " " .. inside.regionMapSectionId, "3 9", "and back, in the same place")
t.equal(outside.regionMapSectionId, 9, "as the yard")

-- The lock.
local isSold = false
local collision = { _mapId = CeladonHouse.MAP,
  warpAt = function() return way end, canEnter = function() return true end }
HouseSale.lock(collision, Homes.houses, function(house) return house == CeladonHouse and isSold end)
t.check(not collision.warpAt(DOOR.x, DOOR.y) and not collision.canEnter(nil, DOOR.x, DOOR.y), "it is shut")
t.check(collision.warpAt(1, 1) and collision.canEnter(nil, 1, 1), "no other door is")
collision._mapId = "FR_OTHER"
t.check(collision.warpAt(DOOR.x, DOOR.y), "nor that cell of another map")
collision._mapId, isSold = CeladonHouse.MAP, true
t.check(collision.warpAt(DOOR.x, DOOR.y) and collision.canEnter(nil, DOOR.x, DOOR.y), "until it is bought")

-- The room.
local blocks = RoomBlocks.new(home)
local function does(x, y) local cell = blocks:cell(x, y) return ("%d %d"):format(cell.coll, cell.behavior) end
t.equal(does(8, 2), "7 131", "the PC")
t.equal(does(9, 2) .. " " .. does(0, 2), "7 0 7 0", "the desk and the bed")
t.equal(does(8, 3) .. " " .. does(0, 4), "0 0 0 0", "and the floor before them")
t.equal(does(6, 9), "0 101", "the way out")
t.equal(does(6, 1), "0 96", "and the way to the yard")
local HomePieces = Kit.module("HomePieces")
for name, style in pairs({ HomeRoom = "city", BeachRoom = "beach" }) do
  local picture = Kit.module(name).draw(home.room)
  t.equal(picture.width .. "x" .. picture.height, "208x176", name .. ": a picture of all of it")
  local colors, count = {}, 0
  for _, picked in ipairs({ picture, HomePieces.bed(style), HomePieces.desk(style) }) do
    for _, color in pairs(picked.pixels) do
      if not colors[color] then colors[color], count = true, count + 1 end
    end
  end
  t.check(count <= 240, count .. " colours, of the 240 that a map can have")
end

-- What is said, and what is written in the save.
local _, emerald = Kit.constants()
local out, flags, taken = { scripts = {}, texts = {} }, {}, {}
for name, number in pairs(Homes.story.flags) do
  t.check(number > 0 and number < 0x80 and not taken[number], name .. " has a number of its own")
  t.check(number < 48 or number > 79, name .. " is not among those left for other mods")
  flags[name], taken[number] = Homes.flags + number, true
end
local writer = OwnScripts.new({ flags = flags, marts = { homeShop = "shop", homeTms = "tms" },
  own = { homeLessons = 1, teamHeals = 2, bedAsks = 3, homeWins = 4, homeSongs = 5 }, vars = Homes.story.vars,
  items = emerald.items.byName,
  songs = emerald.songs.byName,
  specials = emerald.specials.byName, decorations = emerald.decorations.byName }, out)
local function sprite() return 1, "kanto" end
for _, house in ipairs(Homes.houses) do
  local street = OwnEvents.of(Homes, house.visit, writer, sprite)
  t.equal(street.objects[1].flag, flags[house.SOLD], "who sells it is gone once it is bought")
end
for _, place in ipairs(Homes.places) do
  if place.decor then OwnEvents.of(Homes, place, writer, sprite) end
end
for key, words in pairs(out.texts) do Kit.fits(t, words, key) end
local paid, sold = {}, 0
for _, rows in pairs(out.scripts) do
  for _, row in ipairs(rows) do
    if row.op == "removemoney" then paid[#paid + 1] = row[1] end
    for _, house in ipairs(Homes.houses) do
      if row.op == "setflag" and row[1] == flags[house.SOLD] then sold = sold + 1 end
    end
  end
end
t.equal(table.concat(paid, " ") .. " " .. sold, "10000 10000 2", "the price, paid where each is sold")

t.finish()
