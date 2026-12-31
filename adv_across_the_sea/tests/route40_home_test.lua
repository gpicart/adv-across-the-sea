-- The house for sale on Route 40: its door and who sells it, its room, its
-- yard, who comes to its pen, and the woods that are seen behind it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local HomeClerks, Homes, Johto = Kit.module("HomeClerks"), Kit.module("Homes"), Kit.module("Johto")
local MapBlocks, MapGrid = Kit.module("MapBlocks"), Kit.module("MapGrid")
local MapThings, PenVisitors = Kit.module("MapThings"), Kit.module("PenVisitors")
local RoomBlocks, House = Kit.module("RoomBlocks"), Kit.module("Route40House")

local places = {}
for _, region in ipairs({ Johto, Homes }) do
  for _, place in ipairs(region.places) do places[place.id] = place end
end
local route, home, yard = places[House.MAP], places[House.INSIDE], places[House.YARD]

-- On the route: its door is the picture's, and is reached.
local street = MapBlocks.new(MapGrid.new(route, places), MapThings)
local door, seller = House.DOOR, House.seller
t.equal(route.doors[1][1] .. "," .. route.doors[1][2], door.x .. "," .. door.y, "one door, which is locked")
t.equal(street:cell(door.x, door.y + 1).coll, 0, "with open ground before it")
t.equal(street:cell(seller.x, seller.y).coll, 0, "and beside it, for who sells it")
t.equal(street:cell(door.x + 1, door.y).coll, 7, "between walls")
local thing = route.things[1]
local picture = MapThings[thing[1]].draw()
local leaf = picture.doors[1]
t.equal(thing[2] + math.floor((leaf.x + leaf.w / 2) / 16), door.x, "the door that is drawn is that one")

-- The roof goes over the edge of its map, where the woods are.
local woods = places.JO_OLIVINE_WOODS
local top, over = woods.things[1], MapThings.beachHouseTop.draw()
t.equal(top[2] .. "," .. top[3], thing[2] .. "," .. 19, "the top of its roof is on the line above")
t.equal(over.height, 16, "a cell of it")
for x = 0, over.width - 1 do
  t.equal(over.pixels[15 * over.width + x], picture.pixels[(picture.height - 65) * picture.width + x], "and they meet")
end

-- The room.
local room = RoomBlocks.new(home)
local function does(x, y) local cell = room:cell(x, y) return ("%d %d"):format(cell.coll, cell.behavior) end
t.equal(does(0, 2) .. " " .. does(1, 2), "7 131 7 0", "the PC and its desk")
t.equal(does(11, 2) .. " " .. does(12, 2), "7 0 7 0", "the bed")
t.equal(does(6, 9) .. " " .. does(6, 1), "0 101 0 96", "the way out and the way to the yard")
t.equal(#home.people, #HomeClerks.LIST + 2, "whom the player can hire, the poster and the JUKEBOX")
for line, row in ipairs(home.decor) do t.equal(#row, home.room.width, "what goes on line " .. line) end

-- The yard: as gpicart painted it.
local ground = MapGrid.new(yard, {})
for _, who in ipairs(yard.people) do t.check(ground:isOpen(who[2], who[3]), who.name .. " is on the ground") end
local beds = {}
for _, bed in ipairs(yard.yard.beds) do beds[bed[1] .. "," .. bed[2]] = true end
for _, row in ipairs(yard.things) do
  if row[1] == "bed" then t.check(beds[row[2] .. "," .. row[3]], "a bed drawn is a bed") end
end
local other = Homes.places[2].yard
t.check(yard.yard.first >= other.first + #other.beds, "its trees are not those of the other yard")
t.check(yard.yard.first + #yard.yard.beds <= 128, "and are among those of the save")

-- Who comes to the pen: nobody of the other one's.
local seen = {}
for _, list in pairs(PenVisitors.LISTS) do
  for _, group in ipairs(list) do
    for _, name in ipairs(group.species) do
      t.check(emerald.species.byName["SPECIES_" .. name] and not seen[name], name .. " exists, and is in one group")
      seen[name] = true
    end
  end
end
t.check(PenVisitors.LISTS[yard.yard.pen.list], "it has a list")

t.finish()
