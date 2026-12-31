-- From Goldenrod City to Ecruteak City by the buttons: the odd tree, the
-- DANCE THEATER, BURNED TOWER and MORTY's floor.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/ecruteak.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, var, has = J.Kit, J.beat, J.flag, J.var, J.has
local U, M = Kit.U, Kit.M
local ROAD_35, ROAD_36, ROAD_37 = "JO_ROUTE_35", "JO_ROUTE_36", "JO_ROUTE_37"
local PARK, TOWN, GYM = "JO_NATIONAL_PARK", "JO_ECRUTEAK_CITY", "JO_ECRUTEAK_GYM"
local THEATER, TOWER, CELLAR = "JO_DANCE_THEATER", "JO_BURNED_TOWER_1F", "JO_BURNED_TOWER_B1F"
local EEVEE, SPEAROW = 133, 21
local HM_CUT = 339
local STILL = 30 -- frames for a picture to settle

local function setUp() J.begin("JO_GOLDENROD_CITY", 31, 7) end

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

local function roads()
  look(ROAD_35, { { 12, 34 }, { 12, 26 }, { 5, 9 }, { 14, 9 } }, "route-35")
  look(PARK, { { 13, 47 }, { 20, 38 }, { 20, 25 }, { 20, 12 }, { 36, 19 } }, "park")
  look(ROAD_36, { { 19, 8 }, { 28, 8 }, { 34, 9 }, { 46, 9 }, { 57, 9 }, { 46, 6 } }, "route-36")
  look(ROAD_37, { { 12, 15 }, { 14, 8 }, { 15, 2 } }, "route-37")
  J.cross(ROAD_36, "JO_VIOLET_CITY")
  J.cross(ROAD_36, ROAD_37)
  J.cross(ROAD_37, TOWN)
end

local function mail() return require("src.core.game3.mail") end
local function carries(mon) return mail().monHasMail(mon) end
local function officer(name) talkTo("JO_ROUTE_35_GATE", 3, 5, "left", name) end

-- The letter on the screen, as READ shows it from the team.
local function readLetter(mon)
  local view = require("src.ui.game3.rse.mail")
  view.read(mail().get(M.Session, mon.mail), { session = M.Session })
  U.wait(STILL)
  Kit.shot("letter-read")
  Kit.check(view.isOpen(), "the letter is read")
  Kit.press("b", function() return not view.isOpen() end, 100)
end

-- KENYA with its letter; without it, the sleeper gives nothing and the
-- officer writes it again.
local function letter()
  officer("letter")
  local kenya = M.Session.party[2]
  Kit.check(flag("KENYA_GIVEN") and flag("KENYA_LETTER"), "the SPEAROW and its letter")
  Kit.equal(kenya and kenya.nickname, "KENYA", "it has its name")
  Kit.check(kenya and carries(kenya), "and carries the letter")
  readLetter(kenya)
  mail().takeMailFromMon(M.Session, kenya)
  meets("JO_ROUTE_31", "sleepy", "sleeper-no-letter")
  Kit.check(not flag("KENYA_READ"), "without it he sleeps on")
  officer("letter-again")
  Kit.check(carries(kenya), "it is written again")
  meets("JO_ROUTE_31", "sleepy", "sleeper")
  Kit.equal(has("ITEM_TM44"), 1, "REST from who is always asleep")
  Kit.check(not carries(kenya), "who keeps the letter")
  Kit.equal(#M.Session.party, 2, "and KENYA stays")
  officer("letter-thanks")
  Kit.check(flag("KENYA_THANKED"), "the officer gives thanks")
end

-- A save from before the letter was MAIL: a SPEAROW without it.
local function old()
  M.Party.giveMonToPlayer(M.Session, SPEAROW, 10)
  Kit.setFlag(J.flagId("KENYA_GIVEN"))
  meets("JO_ROUTE_31", "sleepy", "old-sleeper")
  Kit.check(flag("KENYA_READ"), "the letter is taken for given")
  Kit.equal(has("ITEM_TM44"), 1, "with its REST")
end

-- The same one, whose player goes to the officer first.
local function oldAgain()
  M.Party.giveMonToPlayer(M.Session, SPEAROW, 10)
  Kit.setFlag(J.flagId("KENYA_GIVEN"))
  officer("old-officer")
  Kit.check(carries(M.Session.party[2]), "the SPEAROW of an old save gets the letter")
  meets("JO_ROUTE_31", "sleepy", "old-sleeper-letter")
  Kit.check(flag("KENYA_READ") and not carries(M.Session.party[2]), "and takes it to him")
end

-- The tree of Route 35 is CUT, and behind it one walks up to the Park's gate.
local function parkWay()
  local X, GRASS_Y, TREE_Y, CLEARING = 19, 10, 8, 15
  Kit.go(ROAD_35, X, GRASS_Y - 1, "up")
  Kit.shot("park-way-tree")
  Kit.step("up")
  Kit.equal(M.Player.cellY, GRASS_Y - 1, "the tree shuts the way")
  Kit.setFlag(require("src.core.game3.field_moves").badgeFlag("CUT"), true)
  M.Bag.add(M.Session.bag, HM_CUT, 1)
  Kit.press("a", function() return not M.Objects.at(X, TREE_Y) end, 100)
  Kit.finish("a")
  Kit.check(not M.Objects.at(X, TREE_Y), "the tree is CUT")
  for _, way in ipairs({ "up", "up", "up", "left", "up", "up", "up", "up", "right" }) do Kit.step(way) end
  for _ = 1, 20 do
    if M.Map.current == ROAD_36 and M.Player.cellY <= CLEARING then break end
    if M.Map.current == ROAD_36 and M.Player.cellY == 21 then Kit.shot("park-way-edge") end
    Kit.step("up")
  end
  Kit.equal(Kit.where(), ROAD_36 .. " 17,15", "and the way ends by the Park's gate")
  Kit.shot("park-way-clearing")
end

local function grass()
  J.wild(ROAD_36, 42, 4, "wild-36-east")
  J.wild(ROAD_36, 25, 12, "wild-36-west")
end

local function tree()
  Kit.setFlag(J.flagId("PLAIN_BADGE"))
  meets(ROAD_36, "tree", "odd-tree")
  Kit.check(not flag("TREE_FELL"), "it stays without water")
  meets(ROAD_36, "floria", "floria")
  Kit.check(not flag("FLORIA_OFF_SHOP"), "FLORIA is back at the shop")
  talkTo("JO_GOLDENROD_FLOWER_SHOP", 3, 5, "up", "bottle")
  Kit.equal(has("ITEM_SQUIRTBOTTLE"), 1, "the SQUIRTBOTTLE")
  J.meet(ROAD_36, "tree")
  Kit.tap("a", 60)
  Kit.shot("tree-asked")
  J.win("sudowoodo")
  Kit.check(flag("TREE_FELL"), "the tree is gone")
  Kit.shot("tree-gone")
  meets(ROAD_36, "smasher", "smasher")
  Kit.equal(has("ITEM_HM06"), 1, "ROCK SMASH")
end

local function trainers()
  beat(ROAD_35, "ivan")
  beat(ROAD_35, "elliot")
  beat(ROAD_35, "irwin")
  beat(PARK, "william")
  beat(PARK, "beverly")
  beat(ROAD_36, "mark")
  beat(ROAD_37, "annanne")
end

-- The three that are closed in Crystal.
local function homes()
  local lead = M.Session.party[1]
  for name, fond in pairs({ shy = 0, happy = 150, fond = 255 }) do
    lead.friendship = fond
    talkTo("JO_ECRUTEAK_WALKERS_HOUSE", 8, 5, "up", "walker-" .. name)
  end
  talkTo("JO_ECRUTEAK_WALKERS_HOUSE", 3, 5, "up", "walkers-espeon")
  talkTo("JO_ECRUTEAK_KIMONO_HOUSE", 4, 3, "right", "dressmaker")
  talkTo("JO_ECRUTEAK_KIMONO_HOUSE", 6, 2, "up", "a-kimono")
  lead.hp = 1
  talkTo("JO_ECRUTEAK_TEA_HOUSE", 4, 5, "up", "tea")
  Kit.check(lead.hp > 1, "the tea does the POKéMON good")
end

local function town()
  look(TOWN, { { 13, 14 }, { 44, 17 }, { 26, 20 }, { 13, 26 }, { 21, 26 }, { 13, 32 },
    { 31, 32 }, { 15, 38 }, { 31, 38 }, { 37, 38 }, { 10, 27 }, { 42, 36 } }, "ecruteak")
  talkTo("JO_ECRUTEAK_CENTER", 9, 5, "right", "bill")
  Kit.check(flag("BILL_AWAY"), "BILL goes home")
  Kit.equal(M.Session.party[#M.Session.party].species, EEVEE, "and leaves an EEVEE")
  talkTo("JO_ECRUTEAK_SEEKERS_HOUSE", 3, 4, "up", "seeker")
  Kit.equal(has("ITEM_ITEMFINDER"), 1, "an ITEMFINDER")
  talkTo("JO_ECRUTEAK_OLD_HOUSE", 2, 5, "up", "old-house")
  homes()
  talkTo("JO_SAGES_HALL", 7, 4, "up", "sages")
  Kit.setFlag(J.flagId("FOG_BADGE"))
  Kit.go("JO_SAGES_HALL", 7, 4, "up")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.go("JO_SAGES_HALL", 7, 3, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == TOWN and not M.Warp._busy end, 300)
  U.wait(60)
  Kit.shot("trail-house")
  Kit.equal(M.Player.cellY, 10, "out on the way to the TIN TOWER")
  meets(TOWN, "keeper", "tin-tower")
  Kit.go(TOWN, 24, 10, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == "JO_SAGES_HALL" and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, "JO_SAGES_HALL", "in by the house of the way")
end

local function theater()
  talkTo(THEATER, 4, 9, "left", "gentleman")
  Kit.equal(has("ITEM_HM03"), 0, "no SURF yet")
  for _, sister in ipairs({ "naoko", "sayo", "zuki", "kuni", "miki" }) do
    beat(THEATER, sister)
  end
  talkTo(THEATER, 4, 9, "left", "surf")
  Kit.equal(has("ITEM_HM03"), 1, "SURF")
end

-- The ladder is only there once the three have gone; before, whoever steps on
-- its place stays on that floor.
local function noLadder()
  Kit.go(TOWER, 5, 15, "down")
  Kit.shot("no-ladder-down")
  Kit.step("down")
  U.wait(60)
  Kit.equal(Kit.where(), TOWER .. " 5,16", "no ladder goes down yet")
  Kit.go(CELLAR, 12, 18, "left")
  Kit.shot("no-ladder-up")
  Kit.step("left")
  U.wait(60)
  Kit.equal(M.Map.current, CELLAR, "nor up")
  Kit.check(M.Player.cellX <= 11, "from its place, which is walked")
end

local function ladder()
  Kit.go(CELLAR, 12, 18, "left")
  Kit.shot("ladder-up")
  Kit.step("left")
  Kit.waitFor(function() return M.Map.current == TOWER end, 300)
  Kit.equal(M.Map.current, TOWER, "the ladder goes up")
  U.wait(60)
  Kit.shot("ladder-down")
  Kit.go(TOWER, 5, 15, "down")
  Kit.step("down")
  Kit.waitFor(function() return M.Map.current == CELLAR end, 300)
  Kit.equal(M.Map.current, CELLAR, "and down")
end

local function falls(what)
  Kit.finish("a")
  Kit.waitFor(function() return M.Map.current == CELLAR and not M.Warp._busy end, 900)
  Kit.equal(Kit.where(), CELLAR .. " 14,13", what)
  Kit.check(M.Player.visible, "and is seen there")
end

local function tower()
  Kit.go(TOWER, 7, 15, "up")
  Kit.shot("burned-tower")
  talkTo(TOWER, 10, 14, "up", "eusine")
  talkTo(TOWER, 11, 15, "right", "morty-out")
  noLadder()
  Kit.go(TOWER, 10, 10, "left")
  Kit.step("left")
  Kit.waitFor(M.Message.isOpen, 400)
  Kit.shot("silver")
  J.win("silver3")
  falls("the floor breaks under the player")
  Kit.equal(var("BURNED"), 1, "Silver has lost")
  Kit.go(TOWER, 9, 10, "left")
  Kit.shot("hole")
  Kit.step("left")
  falls("and later one falls by the hole")
  U.wait(60)
  Kit.shot("cellar")
  Kit.go(CELLAR, 14, 11, "up")
  Kit.step("up")
  U.wait(60)
  Kit.shot("beasts")
  Kit.finish("a")
  Kit.waitFor(function() return var("BEASTS") == 1 end, 1200)
  Kit.finish("a")
  Kit.check(flag("BEASTS_GONE"), "the three are gone")
  Kit.shot("beasts-gone")
  Kit.go(CELLAR, 14, 14, "down")
  Kit.step("down")
  Kit.waitFor(M.Message.isOpen, 400)
  Kit.shot("eusine-thanks")
  Kit.finish("a")
  Kit.equal(var("BEASTS"), 2, "EUSINE follows SUICUNE")
  ladder()
end

local function gym()
  Kit.setFlag(J.flagId("BEASTS_GONE"), false) -- as before the tower
  Kit.go(GYM, 12, 18, "up")
  Kit.shot("gym")
  talkTo(GYM, 12, 17, "up", "granny")
  Kit.setFlag(J.flagId("BEASTS_GONE"))
  Kit.setFlag(J.flagId("MORTY_OFF_GYM"), false)
  Kit.go(GYM, 12, 14, "up")
  Kit.step("up")
  U.wait(300)
  Kit.finish("a")
  Kit.equal(Kit.where(), GYM .. " 12,17", "who falls is back at the door")
  Kit.shot("gym-fallen")
  beat(GYM, "martha")
  beat(GYM, "ping")
  beat(GYM, "jeffrey")
  beat(GYM, "grace")
  beat(GYM, "morty")
  Kit.check(flag("FOG_BADGE"), "the FOGBADGE")
  Kit.equal(has("ITEM_TM30"), 1, "and SHADOW BALL")
  Kit.shot("morty-after")
end

local PARTS = { roads = roads, letter = letter, old = old,
  oldAgain = oldAgain, parkWay = parkWay, grass = grass, tree = tree,
  trainers = trainers, town = town, theater = theater, tower = tower, gym = gym }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("ecruteak", only and { setUp, only }
  or { setUp, roads, letter, parkWay, grass, tree, trainers, town, theater, tower, gym })
