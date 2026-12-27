-- The ferry at the piers: the picture from its bow, and the water it takes.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Art, Picture, Hull = Kit.module("FerryArt"), Kit.module("FerryPicture"), Kit.module("FerryHull")
local Shores = Kit.module("Shores")

for i, row in ipairs(Art.ROWS) do
  t.equal(#row, 32, "row " .. i .. " is as wide as the picture")
  t.equal(row, row:reverse(), "both sides are the same in row " .. i)
  for letter in row:gmatch("[^.]") do t.check(Art.COLORS[letter], "a colour for " .. letter) end
end
t.equal(#Picture.sheet(), 32 * 64 * 4, "one frame")

local cache = { read = function(_, rel) return "file " .. rel end, exists = function() return false end,
  assetWorkerSpec = function() return "worker" end }
Picture.install(cache, { decodeMeta = function() return { frameCount = 9 } end, encodeMeta = function(m) return m end })
local meta = cache:read("root/ow/19901.meta")
t.check(meta.graphicsId == 19901 and meta.frameCount == 1 and meta.height == 64, "its notes")
t.equal(cache:read("root/ow/19902.meta").drawOffX - meta.drawOffX, 32, "the moored one is two cells to the right")
t.check(cache:exists("root/ow/19901.rgba") and not cache:exists("root/ow/7.rgba"), "its files are there")
t.equal(cache:read("root/ow/7.rgba"), "file root/ow/7.rgba", "the others are the game's")
t.check(cache:assetWorkerSpec("root", "ow", 19901) == nil and cache:assetWorkerSpec("root", "ow", 7), "painted here")

-- Nobody goes through it, while it is there.
local BOAT, map, isThere = 102, { current = "FR_VERMILION_CITY" }, true
local objects = { _byId = { [BOAT] = { visible = true } }, blocks = function(x) return x == 0 end }
local ghosts = { blocksOn = function(_, _, x, y) return isThere and x == 8 and y == 19 end }
Hull.install({ Objects = objects, Ghosts = ghosts, Map = map }, Shores, BOAT)
local function water(boat, left, right, top, bottom)
  local count = 0
  for x = boat.x - 6, boat.x + 6 do
    for y = boat.y - 6, boat.y + 6 do
      local inside = x >= boat.x + left and x <= boat.x + right and y >= boat.y + top and y <= boat.y + bottom
      if objects.blocks(x, y) == inside then count = count + 1 end
    end
  end
  return count == 13 * 13
end
t.check(water(Shores[1].harbour.boat, -1, 2, -1, 0), "four cells long at a pier")
map.current = "FR_PALLET_TOWN"
t.check(water(Shores[1].landing.boat, 0, 1, -2, 1), "two wide in Pallet Town: there is water at both sides")
local at = Shores[1].landing.boat
objects._byId[BOAT].hidden = true
t.check(not objects.blocks(at.x, at.y), "the way is free before it comes")
objects._byId[BOAT] = nil
t.check(not objects.blocks(at.x, at.y) and objects.blocks(0, 0), "and the others are in the way as ever")
objects._byId[BOAT] = { visible = true }
map.current = "EM_SLATEPORT_CITY"
t.check(not objects.blocks(39, 39) and objects.blocks(40, 39), "in Slateport City there is a way along the pier")
t.check(not ghosts.blocksOn("EM_ROUTE134", nil, 2, 39) and ghosts.blocksOn("EM_ROUTE134", nil, 1, 39),
  "and the ship is in the way on the route beside it")
map.current = "EM_ROUTE134"
t.check(not objects.blocks(2, 39) and objects.blocks(1, 39), "coming from the route too")
map.current = "FR_ROUTE_1"
t.check(not objects.blocks(at.x, at.y), "nowhere else")
t.check(ghosts.blocksOn("FR_PALLET_TOWN", nil, 9, 19), "nor from the next map")
t.check(not ghosts.blocksOn("FR_PALLET_TOWN", nil, 10, 19), "where there is a way beside it")
isThere = false
t.check(not ghosts.blocksOn("FR_PALLET_TOWN", nil, 9, 19), "and all the way before it comes")

-- MR. BRINEY leaves his pier on ROUTE 104, at 12,54, straight to the south.
for y = 54, 78 do
  t.check(not Hull.covers(Shores[2].landing.boat, 12, y), "his way is free at 12," .. y)
end

-- Who waits there does not stand in the water it takes.
for _, shore in ipairs(Shores) do
  for _, place in ipairs({ shore.harbour, shore.landing }) do
    for _, who in ipairs({ "lands", "captain", "professor" }) do
      local person = place[who]
      t.check(not person or not Hull.covers(place.boat, person.x, person.y), place.map .. ": " .. who .. " on land")
    end
  end
end
t.finish()
