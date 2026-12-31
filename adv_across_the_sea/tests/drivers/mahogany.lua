-- From Ecruteak City to PRYCE's GYM by the buttons: Route 42, Mahogany Town,
-- the toll of Route 43, the red GYARADOS, and TEAM ROCKET's hideout with
-- LANCE, from its hidden stairs to the machine.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/mahogany.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J = dofile(HERE .. "johto_kit.lua")
local Songs = dofile(HERE .. "lib/songs.lua")
local Audio = require("src.core.game3.audio")
local Kit, beat, flag, var, has = J.Kit, J.beat, J.flag, J.var, J.has
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local ROAD_42, TOWN, ROAD_43, LAKE = "JO_ROUTE_42", "JO_MAHOGANY_TOWN", "JO_ROUTE_43", "JO_LAKE_OF_RAGE"
local GATE, SHOP, GYM = "JO_ROUTE_43_GATE", "JO_MAHOGANY_SHOP", "JO_MAHOGANY_GYM"
local FIRST, SECOND, THIRD = "JO_ROCKET_HIDEOUT_B1F", "JO_ROCKET_HIDEOUT_B2F", "JO_ROCKET_HIDEOUT_B3F"
local STILL = 30 -- frames for a picture to settle

local function setUp() J.begin(ROAD_42, 38, 13) end

local look, meets, talkTo, into, climb, through = J.look, J.meets, J.talkTo, J.into, J.climb, J.through

local function roads()
  look(ROAD_42, { { 12, 14 }, { 34, 14 }, { 34, 19 }, { 48, 15 }, { 62, 12 } }, "route-42")
  look(ROAD_43, { { 13, 56 }, { 14, 45 }, { 24, 37 }, { 22, 14 }, { 6, 27 }, { 14, 2 } }, "route-43")
  J.cross(ROAD_42, "JO_ROUTE_42_GATE")
  J.cross(ROAD_42, TOWN)
  J.cross(TOWN, "JO_MAHOGANY_GATE")
  J.cross("JO_MAHOGANY_GATE", ROAD_43)
  J.cross(ROAD_43, LAKE)
end

local function trainers()
  beat(ROAD_42, "tully")
  beat(ROAD_42, "benjamin")
  beat(ROAD_42, "shane")
  beat(ROAD_43, "spencer")
  beat(LAKE, "andre")
  beat(LAKE, "lois")
end

local function suicune()
  J.setVar("BEASTS", 3)
  Kit.setFlag(J.flagId("SUICUNE_OFF_ROUTE_42"), false)
  Kit.go(ROAD_42, 33, 18, "left")
  Kit.step("left")
  U.wait(80)
  Kit.shot("suicune")
  Kit.waitFor(M.Message.isOpen, 900)
  Kit.finish("a")
  Kit.equal(var("BEASTS"), 4, "SUICUNE runs on")
end

-- Who is before the player there opens a shop of so many things.
local function sells(x, y, way, many, name)
  local menu = require("src.ui.game3.shop_menu")
  into(SHOP, x, y, way, name)
  Kit.press("a", function() return menu.isOpen() end, 60)
  Kit.equal(menu._items and #menu._items, many, name .. " sells")
  U.wait(STILL)
  Kit.shot(name .. "-sells")
  Kit.finish("b")
end

local function town()
  look(TOWN, { { 11, 14 }, { 6, 22 }, { 15, 22 }, { 9, 9 } }, "mahogany")
  into(TOWN, 17, 14, "right", "seller")
  Kit.finish("a")
  Kit.equal(Kit.where(), TOWN .. " 17,14", "back from Route 44")
  meets(TOWN, "guard", "gym-guard")
  talkTo("JO_MAHOGANY_NINJA_HOUSE", 2, 3, "left", "ninja-house")
  talkTo("JO_MAHOGANY_CENTER", 9, 5, "right", "center")
  talkTo(SHOP, 2, 6, "left", "shop-helper")
  sells(4, 4, "up", 3, "shop-before")
end

local function toll()
  M.Session.money = 1500
  into(GATE, 4, 6, "up", "toll")
  Kit.finish("a")
  Kit.equal(M.Session.money, 500, "1000 less")
  into(GATE, 4, 6, "up", "toll-again")
  Kit.finish("a")
  Kit.equal(M.Session.money, 0, "and then all of it")
end

local function lake()
  look(LAKE, { { 20, 35 }, { 27, 34 }, { 32, 24 }, { 37, 14 }, { 7, 6 }, { 9, 34 } }, "lake")
  Kit.go(LAKE, 18, 25, "up")
  M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
  U.wait(STILL)
  Kit.shot("red-gyarados")
  Kit.tap("a", 20)
  Kit.press("a", M.Battle.isActive, 300)
  U.wait(200)
  local foe = M.Battle._st and M.Battle._st.enemy.mon
  Kit.check(foe and require("src.core.game3.pokemon").isShiny(foe), "it is red")
  J.win("red-gyarados")
  Kit.equal(has("ITEM_RED_SCALE"), 1, "a RED SCALE")
  Kit.equal(var("ROCKETS"), 1, "and LANCE is there")
  Kit.press("a", function() return Kit.wasSaid("watching you") end, 100)
  Kit.press("a", function() return not Kit.busy() end, 100)
  M.Player.surfing = false
  meets(LAKE, "lance", "lance")
  Kit.equal(var("ROCKETS"), 2, "he goes to Mahogany")
  Kit.check(flag("LANCE_OFF_LAKE") and not flag("LANCE_OFF_SHOP"), "to the shop")
  talkTo("JO_LAKE_GURUS_HOUSE", 3, 5, "up", "guru")
  talkTo("JO_LAKE_HIDDEN_HOUSE", 4, 4, "up", "hidden-power")
end

-- TEAM ROCKET's song sounds in the shop from when LANCE is there until they
-- are gone; with Crystal's songs, its own.
local function hearsRockets(isBusy, when)
  local crystal = os.getenv("CRYSTAL_ROM") and dofile(HERE .. "lib/crystal_songs.lua") or {}
  local song = crystal.RocketHideout or Audio.resolveSong("MUS_RG_ROCKET_HIDEOUT")
  Kit.equal(Songs.current() == song, isBusy, "TEAM ROCKET's song " .. when)
end

local function shop()
  into(SHOP, 4, 5, "up", "shop-before")
  hearsRockets(J.flag("RED_GYARADOS_GONE") and J.flag("LANCE_OFF_LAKE"), "only since LANCE waits here")
  J.setVar("ROCKETS", 2)
  Kit.setFlag(J.flagId("RED_GYARADOS_GONE"))
  Kit.setFlag(J.flagId("LANCE_OFF_SHOP"), false)
  Kit.go(TOWN, 11, 14, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == SHOP and not M.Warp._busy end, 300)
  Kit.waitFor(M.Message.isOpen, 900)
  U.wait(STILL)
  Kit.shot("shop-lance")
  hearsRockets(true, "with LANCE")
  Kit.press("a", function() return Kit.wasSaid("better split") end, 100)
  Kit.shot("shop-stairs")
  Kit.finish("a")
  Kit.equal(var("ROCKETS"), 3, "the stairs are open")
  through(SHOP, 6, 3, "up", FIRST, "down to the hideout")
  Kit.equal(Kit.where(), FIRST .. " 27,2", "beside its stairs")
  climb(FIRST, 27, 2, "right", SHOP, "and up again")
  U.wait(STILL)
  hearsRockets(true, "while they are below")
end

-- How many times our siren was played: there may be nothing to hear it with.
local sirens = 0
local function listen()
  local sound = require("src.core.Sound")
  local play = sound.play
  sound.play = function(data, name)
    local source = play(data, name)
    if name == "SE_ADV_ALARM" and source then sirens = sirens + 1 end
    return source
  end
end

-- One of the two guards that a camera calls, from his siren to his defeat.
local function guard(number, which)
  local name = "camera" .. number .. "-" .. which
  Kit.check(Kit.press("a", M.Battle.isActive, 400), name .. " comes")
  Kit.equal(sirens, which, "after a siren of his own")
  U.wait(200)
  Kit.shot(name)
  Story.settle(Kit.game, { limit = 20000, until_ = function() return not M.Battle.isActive() end })
  M.Party.healAll(M.Session.party)
end

-- A camera, seen by a step onto a cell it looks at, and its two guards.
local function alarm(number, x, y, way)
  sirens = 0
  into(FIRST, x, y, way, "alarm-" .. number)
  guard(number, 1)
  Kit.equal(var("CAMERA_" .. number), 0, "another one is on his way")
  guard(number, 2)
  Kit.finish("a")
  Kit.equal(var("CAMERA_" .. number), 1, "and then nobody else")
  Kit.check(flag("GUARD_" .. number .. "_AWAY"), "both are gone")
end

local function first()
  listen()
  look(FIRST, { { 20, 4 }, { 10, 10 }, { 10, 18 }, { 3, 18 }, { 14, 22 } }, "b1f")
  alarm(1, 25, 3, "left")
  alarm(2, 7, 4, "left")
  alarm(3, 23, 8, "right")
  alarm(4, 23, 23, "left")
  talkTo(FIRST, 19, 18, "up", "switch")
  Kit.equal(var("CAMERA_5"), 9, "the cameras are off")
  beat(FIRST, "jed")
end

-- What a row of traps lets out, and the plate and the stairs of each floor.
local function ways()
  into(FIRST, 4, 12, "down", "trap")
  J.win("trap")
  Kit.equal(var("TRAP_3"), 1, "it goes off once")
  Kit.go(FIRST, 5, 23, "up")
  Kit.step("up")
  Kit.waitFor(function() return Kit.where() == FIRST .. " 25,3" and not M.Warp._busy end, 300)
  Kit.equal(Kit.where(), FIRST .. " 25,3", "the plate leads to the stairs")
  climb(FIRST, 2, 21, "left", SECOND, "down to the second floor")
  climb(SECOND, 27, 22, "right", THIRD, "and to the third")
  climb(THIRD, 27, 2, "right", SECOND, "up by the other side")
  climb(SECOND, 2, 3, "left", THIRD, "and to the boss's door")
  climb(THIRD, 2, 8, "left", SECOND, "a room with a ball")
  climb(SECOND, 2, 22, "left", FIRST, "and up")
end

local function rest()
  M.Session.party[1].hp = 1
  into(SECOND, 4, 22, "right", "lance-heals")
  Kit.finish("a")
  Kit.check(M.Session.party[1].hp > 1, "LANCE looks after the POKéMON")
  Kit.check(var("STAIRS_REST") == 1 and flag("LANCE_OFF_STAIRS"), "and goes ahead")
end

local function third()
  J.setVar("ROCKETS", 3)
  look(THIRD, { { 11, 9 }, { 22, 10 }, { 7, 21 }, { 20, 3 } }, "b3f")
  into(THIRD, 27, 20, "down", "lance-advice")
  Kit.finish("a")
  Kit.equal(var("ROCKETS"), 4, "LANCE goes")
  into(THIRD, 7, 13, "right", "silver")
  Kit.finish("a")
  Kit.equal(var("ROCKETS"), 5, "and Silver")
  talkTo(THIRD, 10, 13, "up", "office-door")
  Kit.check(not flag("OFFICE_OPEN"), "shut without the passwords")
  beat(THIRD, "keeper1")
  beat(THIRD, "keeper2")
  talkTo(THIRD, 10, 13, "up")
  Kit.check(flag("OFFICE_OPEN"), "and open with them")
  into(THIRD, 11, 11, "up", "petrel")
  J.win("petrel")
  Kit.equal(var("ROCKETS"), 6, "MURKROW says the password")
  Kit.shot("murkrow")
end

local function ambush()
  into(SECOND, 15, 19, "up", "ariana-stops")
  Kit.press("a", function() return Kit.wasSaid("Share the") end, 100)
  Kit.shot("lance-helps")
  J.win("ariana")
  Kit.equal(var("ROCKETS"), 7, "ARIANA goes")
  Kit.shot("electrodes")
end

-- LANCE keeps to his side: it is he who stands before its next ELECTRODE.
local function lanceIsAt(where, what)
  for _, place in ipairs(require("mods.adv_across_the_sea.src.Johto").places) do
    for i, row in ipairs(place.id == SECOND and place.people or {}) do
      if row.name == "lance" then
        local he = M.Objects.find(i + (place.keep or 0))
        Kit.equal(he and he.cellX .. "," .. he.cellY, where, what)
      end
    end
  end
end

local function hisSide()
  lanceIsAt("21,15", "LANCE goes to his ELECTRODE")
  for _, y in ipairs({ 17, 7 }) do
    Kit.go(SECOND, 17, y, "right")
    U.wait(STILL)
    Kit.step("right")
    Kit.waitFor(M.Message.isOpen, 300)
    Kit.check(Kit.wasSaid("this side to me"), "he takes care of it")
    U.wait(STILL)
    Kit.shot("his-side-" .. y)
    Kit.finish("a")
    Kit.equal(Kit.where(), SECOND .. " 17," .. y, "and the player steps back")
    lanceIsAt("21,15", "and he is there for who comes in again")
  end
end

local function second()
  Kit.setFlag(J.flagId("LANCE_OFF_STAIRS"))
  look(SECOND, { { 14, 18 }, { 8, 12 }, { 19, 21 }, { 26, 14 } }, "b2f")
  J.setVar("ROCKETS", 5)
  talkTo(SECOND, 14, 21, "up", "machine-door")
  J.setVar("ROCKETS", 6)
  Kit.go(SECOND, 14, 21, "up")
  Kit.tap("a", 20)
  Kit.press("a", function() return Kit.wasSaid("knew the voice") end, 100)
  Kit.shot("murkrow-opens")
  Kit.finish("a")
  Kit.check(flag("MACHINE_OPEN"), "MURKROW says it in GIOVANNI's voice")
  Kit.check(flag("GUARD_1_AWAY"), "and flies away")
  ambush()
  hisSide()
  for i, y in ipairs({ 9, 12, 15 }) do
    Kit.go(SECOND, 8, y, "left")
    U.wait(STILL)
    Kit.shot("electrode-" .. i)
    Kit.tap("a", 20)
    J.win("electrode" .. i)
    if i < 3 then lanceIsAt("21," .. 15 - i * 3, "LANCE goes on with the next one") end
  end
  Kit.shot("machine-off")
  Kit.equal(has("ITEM_SEA_CHARM"), 1, "a SEA CHARM")
  Kit.check(var("ROCKETS") == 8 and flag("HIDEOUT_GONE"), "nobody is left")
  Kit.go(SECOND, 14, 18, "up")
  U.wait(STILL)
  Kit.shot("empty")
end

local function peace()
  J.setVar("TOLL", 1)
  for _, name in ipairs({ "HIDEOUT_GONE", "CABINET_GONE" }) do Kit.setFlag(J.flagId(name)) end
  for _, name in ipairs({ "GRANNY_AWAY", "TOLL_OFFICER_AWAY" }) do Kit.setFlag(J.flagId(name), false) end
  talkTo(GATE, 2, 5, "left", "officer")
  Kit.equal(has("ITEM_TM36"), 1, "SLUDGE BOMB")
  Kit.setFlag(J.flagId("RED_GYARADOS_GONE"))
  sells(3, 2, "left", 7, "granny")
  hearsRockets(false, "once they are gone")
end

-- The way over the ice, by where each slide ends.
local WAY = {
  { "up", 12, 8 }, { "left", 10, 8 }, { "up", 10, 6 }, { "right", 14, 6 },
  { "down", 14, 14 }, { "left", 11, 14 }, { "up", 11, 5 }, { "right", 13, 5 },
}

local function slide()
  Kit.go(GYM, 12, 16, "up")
  Kit.shot("ice-gym")
  for i, row in ipairs(WAY) do
    Kit.step(row[1])
    U.wait(60)
    if M.Battle.isActive() or M.Message.isOpen() then J.win("on-the-ice-" .. i) end
    Kit.equal(Kit.where(), GYM .. " " .. row[2] .. "," .. row[3], "slide " .. i)
  end
  Kit.shot("pryce-near")
end

local function gym()
  slide()
  beat(GYM, "brad")
  beat(GYM, "pryce")
  Kit.check(flag("GLACIER_BADGE"), "the GLACIERBADGE")
  Kit.equal(has("ITEM_TM07"), 1, "and HAIL")
end

local PARTS = { roads = roads, trainers = trainers, suicune = suicune, town = town, toll = toll, lake = lake,
  shop = shop, first = first, ways = ways, rest = rest, third = third, second = second, peace = peace, gym = gym }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("mahogany", only and { setUp, only }
  or { setUp, roads, trainers, suicune, town, toll, lake, shop, first, ways, rest, third, second, peace,
    gym })
