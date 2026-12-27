-- From Azalea Town to the door of Goldenrod City, by the buttons: the gate,
-- the FARFETCH'D of Ilex Forest, CUT, and Route 34 with its DAY-CARE.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/ilex.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, var, has = J.Kit, J.beat, J.flag, J.var, J.has
local M = Kit.M
local TOWN, WOOD, ROAD = "JO_AZALEA_TOWN", "JO_ILEX_FOREST", "JO_ROUTE_34"
local CUT = 15 -- the move

local function setUp() J.begin(TOWN, 22, 13) end

local function talkTo(place, x, y, way)
  Kit.go(place, x, y, way)
  Kit.tap("a", 20)
  Kit.finish("a")
end

local function meets(place, name)
  J.meet(place, name)
  Kit.tap("a", 20)
  Kit.finish("a")
end

local function gates()
  J.cross(TOWN, "JO_AZALEA_GATE")
  Kit.shot("gate-inside")
  J.cross("JO_AZALEA_GATE", WOOD)
  Kit.shot("ilex-in")
  J.cross(WOOD, "JO_ROUTE_34_GATE")
  Kit.go("JO_ROUTE_34_GATE", 9, 5, "right")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(has("ITEM_GREAT_BALL"), 3, "three GREAT BALLS")
  J.cross("JO_ROUTE_34_GATE", ROAD)
  Kit.shot("road-in")
end

local function duck()
  meets(WOOD, "apprentice")
  Kit.equal(var("DUCK"), 1, "the FARFETCH'D is lost")
  J.meet(WOOD, "duck1")
  Kit.shot("duck-1")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.check(flag("DUCK_1_GONE") and not flag("DUCK_2_GONE"), "it runs away")
  meets(WOOD, "duck2")
  Kit.check(not flag("DUCK_3_GONE"), "and again")
  talkTo(WOOD, 24, 36, "down")
  Kit.check(flag("DUCK_3_GONE") and not flag("DUCK_2_GONE"), "it sees who comes by its face")
  meets(WOOD, "duck2")
  Kit.go(WOOD, 25, 37, "left")
  Kit.shot("duck-3")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(var("DUCK"), 2, "from behind it is caught")
  J.meet(WOOD, "collier")
  Kit.shot("collier")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.equal(has("ITEM_HM01"), 1, "CUT")
  Kit.setFlag(J.flagId("ROCKETS_GONE"))
  talkTo("JO_CHARCOAL_KILN", 2, 4, "up")
  Kit.equal(has("ITEM_CHARCOAL"), 1, "and charcoal")
end

local function cut()
  M.Session.party[1].moves[1] = { id = CUT, pp = 30, ppUps = 0 }
  talkTo(WOOD, 12, 28, "up")
  Kit.step("up")
  Kit.equal(Kit.where(), WOOD .. " 12,28", "without the BADGE the tree stays")
  Kit.setFlag(J.flagId("HIVE_BADGE"))
  Kit.go(WOOD, 12, 28, "up")
  Kit.shot("cut")
  Kit.tap("a", 20)
  Kit.finish("a")
  Kit.step("up")
  Kit.check(M.Player.cellY < 28, "with it, it is cut")
  Kit.go(WOOD, 12, 26, "up")
  Kit.shot("shrine")
  beat(WOOD, "wayne")
end

local function wild() J.wild(WOOD, 7, 9, "wild-ilex") end

local function road()
  beat(ROAD, "samuel")
  beat(ROAD, "ian")
  beat(ROAD, "gina")
  beat(ROAD, "brandon")
  J.meet(ROAD, "dayCare")
  Kit.shot("day-care")
  Kit.tap("a", 60)
  Kit.check(M.Message.isOpen(), "the DAY-CARE MAN talks")
  Kit.finish("b")
  Kit.go("JO_DAY_CARE", 2, 3, "up")
  Kit.shot("day-care-inside")
  Kit.tap("a", 60)
  Kit.check(M.Message.isOpen(), "and so does she")
  Kit.finish("b")
end

local PARTS = { gates = gates, duck = duck, cut = cut, wild = wild, road = road }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("ilex", only and { setUp, only } or { setUp, gates, duck, cut, wild, road })
