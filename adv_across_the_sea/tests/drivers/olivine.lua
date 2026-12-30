-- From Ecruteak City to Cianwood City by the buttons: the MOOMOO FARM, Olivine
-- and its lighthouse, the sea, and the two GYMs, CHUCK's and JASMINE's.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/olivine.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, var, has = J.Kit, J.beat, J.flag, J.var, J.has
local U, M = Kit.U, Kit.M
local Shop = require("src.ui.game3.shop_menu")
local ROAD_38, ROAD_39, SEA_40, SEA_41 = "JO_ROUTE_38", "JO_ROUTE_39", "JO_ROUTE_40", "JO_ROUTE_41"
local PORT, ISLAND, STEEL, DOJO = "JO_OLIVINE_CITY", "JO_CIANWOOD_CITY", "JO_OLIVINE_GYM", "JO_CIANWOOD_GYM"
local MEDICINE = "JO_CIANWOOD_PHARMACY"
local BARN, HOUSE = "JO_MOOMOO_BARN", "JO_MOOMOO_FARMHOUSE"
local SURF, STRENGTH = 57, 70 -- the numbers of the moves
local BROKEN = 6 -- the number of the boulder that CHUCK throws
local STILL = 30 -- frames for a picture to settle

local function floor(number) return "JO_LIGHTHOUSE_" .. number .. "F" end

local function setUp() J.begin(ROAD_38, 33, 11) end

local function talkTo(place, x, y, way, name)
  Kit.go(place, x, y, way)
  Kit.tap("a", 60)
  if name then Kit.shot(name) end
  Kit.check(M.Message.isOpen(), place .. " " .. x .. "," .. y .. " says something")
  Kit.finish("a")
end

local function meets(place, name, shot)
  J.meet(place, name)
  Kit.tap("a", 60)
  Kit.shot(shot)
  Kit.check(M.Message.isOpen(), name .. " says something")
  Kit.finish("a")
end

local function look(place, spots, name)
  for i, at in ipairs(spots) do
    Kit.go(place, at[1], at[2], "down")
    U.wait(STILL)
    Kit.shot(name .. "-" .. i)
  end
end

local function knows(move) M.Session.party[1].moves[1] = { id = move, pp = 30, ppUps = 0 } end

-- A step onto cells that start a scene, and its first words.
local function into(place, x, y, way, name)
  Kit.go(place, x, y, way)
  Kit.step(way)
  Kit.waitFor(M.Message.isOpen, 600)
  Kit.shot(name)
end

-- On the water from the start, as who came swimming.
local function swim(place, x, y, way)
  Kit.go(place, x, y, way)
  M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
  U.wait(STILL)
end

local function roads()
  look(ROAD_38, { { 33, 11 }, { 25, 11 }, { 14, 11 }, { 4, 12 } }, "route-38")
  look(ROAD_39, { { 18, 11 }, { 9, 9 }, { 8, 15 }, { 16, 22 }, { 13, 28 }, { 13, 35 } }, "route-39")
  J.cross(ROAD_38, "JO_ROUTE_38_GATE")
  beat(ROAD_38, "toby")
  beat(ROAD_38, "harry")
  beat(ROAD_39, "norman")
  beat(ROAD_39, "derek")
  meets(ROAD_39, "cow1", "cow")
end

local function farm()
  talkTo(BARN, 6, 5, "up", "miltank-ill")
  Kit.equal(var("MILTANK"), 0, "nothing to give it")
  local items = M.Constants.of("emerald").items.byName
  M.Bag.add(M.Session.bag, items.ITEM_ORAN_BERRY, 4)
  M.Bag.add(M.Session.bag, items.ITEM_SITRUS_BERRY, 4)
  for i = 1, 7 do
    talkTo(BARN, 6, 5, "up")
    Kit.equal(var("MILTANK"), i, "BERRIES it has had")
  end
  Kit.shot("miltank-well")
  Kit.equal(has("ITEM_ORAN_BERRY") + has("ITEM_SITRUS_BERRY"), 1, "one is left")
  talkTo(BARN, 6, 5, "up")
  Kit.go(HOUSE, 4, 4, "up")
  Kit.press("a", function() return Shop.open end, 40)
  Kit.equal(Shop._status, "Welcome! What can I get for you?", "the farmer's greeting stays")
  U.wait(STILL)
  Kit.shot("farmer")
  Kit.finish("b")
  talkTo(HOUSE, 8, 5, "right", "farmer-wife")
  Kit.equal(has("ITEM_TM42"), 1, "FACADE")
end

local function town()
  look(PORT, { { 19, 4 }, { 14, 18 }, { 28, 12 }, { 20, 20 }, { 14, 24 },
    { 20, 28 }, { 31, 30 }, { 4, 25 } }, "olivine")
  into(PORT, 10, 14, "up", "silver")
  Kit.finish("a")
  Kit.check(flag("SILVER_LEFT_OLIVINE") and var("OLIVINE") == 1, "Silver goes away")
  talkTo("JO_OLIVINE_CAFE", 5, 4, "up", "cafe")
  Kit.equal(has("ITEM_HM04"), 1, "STRENGTH")
  talkTo("JO_OLIVINE_FISHERS_HOUSE", 3, 5, "up", "fisher")
  Kit.equal(has("ITEM_GOOD_ROD"), 1, "a GOOD ROD")
  talkTo("JO_OLIVINE_HEALED_HOUSE", 6, 5, "right", "healed-house")
  talkTo("JO_OLIVINE_FAMILY_HOUSE", 2, 4, "left", "family-house")
  meets("JO_OLIVINE_PORT", "guard", "port")
  Kit.go("JO_OLIVINE_PORT", 7, 2, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == PORT and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, PORT, "out of the port")
  Kit.shot("port-out")
  talkTo("JO_OLIVINE_MART", 6, 6, "up", "mart")
  talkTo("JO_OLIVINE_CENTER", 9, 5, "right", "center")
end

-- Up the stairs of a floor, from their door's cell.
local function climb(from, x, y, way, to)
  Kit.go(floor(from), x, y, way)
  Kit.step(way)
  Kit.waitFor(function() return M.Map.current == floor(to) and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, floor(to), "the steps by " .. x .. "," .. y .. " of floor " .. from)
end

local function fall(from, x, y, way)
  Kit.go(floor(from), x, y, way)
  Kit.step(way)
  Kit.waitFor(function() return M.Map.current == floor(from - 1) and not M.Warp._busy end, 600)
  Kit.finish("a")
  Kit.equal(M.Map.current, floor(from - 1), "through the hole of floor " .. from)
end

local function tower()
  look(floor(1), { { 9, 15 }, { 13, 6 } }, "tower-1")
  look(floor(2), { { 13, 9 } }, "tower-2")
  look(floor(3), { { 6, 4 }, { 13, 9 } }, "tower-3")
  look(floor(4), { { 7, 6 }, { 13, 7 } }, "tower-4")
  look(floor(5), { { 8, 13 }, { 13, 6 } }, "tower-5")
  look(floor(6), { { 7, 9 } }, "tower-6")
  climb(1, 1, 10, "left", 2) climb(2, 3, 2, "left", 3) climb(3, 11, 3, "left", 4) climb(4, 1, 5, "left", 5)
  fall(5, 14, 6, "down")
  Kit.shot("tower-fallen")
  climb(3, 7, 5, "left", 4) climb(4, 7, 6, "right", 5) climb(5, 8, 14, "right", 6)
  fall(4, 6, 4, "up")
  beat(floor(2), "huey")
  beat(floor(2), "alfred")
  beat(floor(4), "connie")
  beat(floor(5), "ernest")
end

-- He sells over his counter.  Whoever saved where it stands now walks out, and
-- so does whoever goes behind it.
local function pharmacy()
  Kit.go(MEDICINE, 4, 5, "up")
  Kit.tap("a", 60)
  Kit.check(Kit.wasSaid("What do you need?"), "the PHARMACIST talks over his counter")
  Kit.press("a", Shop.isOpen, 40)
  Kit.check(Shop.isOpen(), "and sells")
  U.wait(STILL)
  Kit.shot("pharmacy-shop")
  Kit.press("b", function() return not Shop.isOpen() end, 20)
  Kit.finish("b")
  Kit.go(MEDICINE, 4, 5, "up")
  Kit.check(not Kit.step("up"), "nobody walks through the counter")
  for _, x in ipairs({ 2, 3, 4, 5, 6 }) do
    Kit.go(MEDICINE, x, 4, "down")
    Kit.saveAndContinue()
    Kit.check(Kit.step("down"), "out of the counter from " .. x .. ",4")
  end
  Kit.go(MEDICINE, 6, 3, "right")
  Kit.check(Kit.step("right"), "and from behind it")
end

local function amphy()
  talkTo(floor(6), 6, 9, "up", "jasmine-asks")
  Kit.equal(var("AMPHY"), 1, "she asks for the medicine")
  Kit.go(MEDICINE, 4, 5, "up")
  Kit.shot("pharmacy")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.equal(has("ITEM_SECRETPOTION"), 1, "the PHARMACIST's SECRETPOTION")
  Kit.go(floor(6), 6, 9, "up")
  Kit.press("a", function() return var("AMPHY") == 2 end, 200)
  Kit.shot("amphy-well")
  Kit.finish("a")
  Kit.check(flag("JASMINE_OFF_TOWER") and not flag("JASMINE_OFF_GYM"), "she goes back to the GYM")
  Kit.equal(has("ITEM_SECRETPOTION"), 0, "the medicine is spent")
end

local function gym()
  Kit.go(STEEL, 13, 17, "up")
  Kit.shot("steel-gym")
  talkTo(STEEL, 14, 17, "right", "steel-guide")
  Kit.setFlag(J.flagId("JASMINE_OFF_GYM"), false)
  beat(STEEL, "jasmine")
  Kit.check(flag("MINERAL_BADGE"), "the MINERALBADGE")
  Kit.equal(has("ITEM_TM23"), 1, "and IRON TAIL")
end

local function sea()
  look(SEA_40, { { 18, 6 }, { 11, 9 } }, "route-40")
  knows(SURF)
  Kit.setFlag(J.flagId("FOG_BADGE"))
  Kit.go(SEA_40, 15, 13, "down")
  Kit.press("down", function() return not Kit.step("down") end, 20)
  Kit.press("a", function() return M.Player.surfing end, 60)
  Kit.finish("a")
  Kit.check(M.Player.surfing, "onto the sea at " .. Kit.where())
  Kit.shot("surfing")
  swim(SEA_40, 14, 22, "right")
  Kit.shot("route-40-sea")
  swim(SEA_41, 25, 12, "up")
  Kit.shot("route-41")
  swim(SEA_41, 22, 34, "up")
  Kit.shot("whirl-islands")
end

local function swimmers()
  for _, row in ipairs({ { SEA_40, 15, 15, "right", "simon" }, { SEA_40, 8, 19, "left", "elaine" },
    { SEA_41, 18, 4, "left", "kaylee" }, { SEA_41, 33, 30, "left", "kirk" } }) do
    swim(row[1], row[2], row[3], row[4])
    Kit.shot(row[5])
    Kit.tap("a", 20)
    J.win(row[5])
  end
  swim(SEA_40, 12, 36, "down")
  for _ = 1, 5 do Kit.step("down") end
  Kit.equal(M.Map.current, SEA_41, "from one sea into the other")
end

local function island()
  look(ISLAND, { { 5, 18 }, { 10, 17 }, { 6, 26 }, { 14, 32 }, { 15, 38 }, { 24, 46 }, { 9, 46 }, { 12, 49 } },
    "cianwood")
  meets(ISLAND, "wife", "wife")
  Kit.equal(has("ITEM_HM02"), 0, "no FLY without the BADGE")
  talkTo("JO_MANIACS_HOUSE", 3, 5, "up", "maniac")
  Kit.check(flag("SHUCKLE_GIVEN"), "SHUCKLE to look after")
  talkTo("JO_SEERS_HOUSE", 4, 4, "up", "seer")
  talkTo("JO_PHOTO_STUDIO", 3, 4, "up", "studio")
  Kit.setFlag(J.flagId("STORM_BADGE"))
  meets(ISLAND, "wife", "fly")
  Kit.equal(has("ITEM_HM02"), 1, "FLY")
end

local function suicune()
  J.setVar("BEASTS", 0)
  Kit.go(ISLAND, 10, 20, "up")
  Kit.check(flag("SUICUNE_OFF_CIANWOOD"), "nobody there before it wakes up")
  J.setVar("BEASTS", 2)
  Kit.go(ISLAND, 10, 20, "up")
  Kit.check(not flag("SUICUNE_OFF_CIANWOOD"), "SUICUNE is seen from the beach")
  Kit.shot("suicune-waits")
  Kit.go(ISLAND, 11, 17, "up")
  Kit.step("up")
  U.wait(60)
  Kit.shot("suicune")
  Kit.waitFor(M.Message.isOpen, 900)
  Kit.press("a", function() return Kit.wasSaid("Wasn't that") end, 100)
  Kit.shot("eusine")
  J.win("eusine")
  Kit.equal(var("BEASTS"), 3, "EUSINE goes on")
  Kit.go(ISLAND, 10, 20, "up")
  Kit.check(flag("EUSINE_OFF_CIANWOOD") and flag("SUICUNE_OFF_CIANWOOD"), "and nobody stays")
end

-- By where each stretch ends; a boulder gives way at the second push.
local function walk(way)
  for _, row in ipairs(way) do
    for _ = 1, 8 do
      if M.Player.cellX ~= row[2] or M.Player.cellY ~= row[3] then Kit.tap(row[1], STILL) end
    end
    Kit.equal(Kit.where(), DOJO .. " " .. row[2] .. "," .. row[3], "pushing " .. row[1])
  end
end

-- Those at the sides up, and the one between them out of the way.
local function boulders()
  knows(STRENGTH)
  Kit.setFlag(J.flagId("PLAIN_BADGE"))
  Kit.go(DOJO, 13, 16, "up")
  Kit.shot("dojo")
  Kit.tap("a", 40)
  Kit.finish("a")
  walk({ { "up", 13, 15 }, { "down", 13, 16 }, { "left", 11, 16 }, { "up", 11, 15 }, { "right", 12, 15 },
    { "up", 12, 14 } })
  U.wait(STILL)
  Kit.shot("boulder-pushed")
  Kit.equal(Kit.where(), DOJO .. " 12,14", "and the way is open")
end

local function dojo()
  beat(DOJO, "yoshi")
  beat(DOJO, "lao")
  beat(DOJO, "nob")
  beat(DOJO, "lung")
  local boulder = M.Objects.find(BROKEN)
  Kit.check(not boulder.hidden, "a boulder is by CHUCK's side")
  beat(DOJO, "chuck")
  Kit.check(M.Objects.find(BROKEN).hidden, "and he broke it (src/BoulderShow.lua)")
  Kit.check(flag("STORM_BADGE"), "the STORMBADGE")
  Kit.equal(has("ITEM_TM01"), 1, "and FOCUS PUNCH")
  boulders()
end

local PARTS = { roads = roads, farm = farm, town = town, tower = tower, amphy = amphy, pharmacy = pharmacy,
  gym = gym, sea = sea, swimmers = swimmers, island = island, suicune = suicune, dojo = dojo }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("olivine", only and { setUp, only }
  or { setUp, roads, farm, town, tower, pharmacy, amphy, gym, sea, swimmers, island, suicune, dojo })
