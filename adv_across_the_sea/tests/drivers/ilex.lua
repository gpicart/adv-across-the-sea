-- From Azalea Town to the door of Goldenrod City, by the buttons: the gate,
-- the FARFETCH'D of Ilex Forest, CUT, and Route 34 with its DAY-CARE.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/ilex.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, var, has = J.Kit, J.beat, J.var, J.has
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

-- Where the player stands, how they look, and the place it runs to: through all
-- of them, by its wrong ways too.
local CHASE = { { 19, 33, "left", 2 }, { 18, 27, "right", 3 }, { 25, 26, "left", 2 }, { 19, 28, "up", 3 },
  { 24, 25, "down", 4 }, { 33, 25, "up", 3 }, { 24, 25, "down", 4 }, { 32, 24, "right", 5 }, { 31, 33, "right", 4 },
  { 32, 24, "right", 5 }, { 32, 32, "down", 6 }, { 29, 37, "left", 7 }, { 26, 34, "up", 8 }, { 19, 30, "down", 9 },
  { 13, 37, "right", 8 }, { 19, 30, "down", 9 }, { 15, 37, "left", 10 } }
local SAVED = 12 -- the run after which the game is saved
local HIDING = { { 18, 33 }, { 19, 27 }, { 24, 26 }, { 33, 24 }, { 32, 33 }, { 28, 37 }, { 26, 33 }, { 19, 31 },
  { 14, 37 }, { 10, 30 } }

local function chase(i, x, y, way, place)
  Kit.go(WOOD, x, y, way)
  Kit.shot("duck-" .. i .. "-a")
  Kit.tap("a", 20)
  Kit.tap("a", 20)
  Kit.shot("duck-" .. i .. "-b")
  Kit.finish("a")
  Kit.shot("duck-" .. i .. "-c")
  Kit.check(M.Objects.at(unpack(HIDING[place])), "run " .. i .. " ends in place " .. place)
  Kit.equal(var("DUCK_AT"), place - 1, "and is known to be there")
end

local function duck()
  meets(WOOD, "apprentice")
  Kit.equal(var("DUCK"), 1, "the FARFETCH'D is lost")
  for i, row in ipairs(CHASE) do
    chase(i, unpack(row))
    if i == SAVED then
      Kit.saveAndContinue()
      Kit.check(M.Objects.at(unpack(HIDING[row[4]])), "it is there in a saved game, too")
    end
  end
  Kit.equal(var("DUCK"), 2, "it is caught beside the young man")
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
  Kit.step("up")
  Kit.shot("shrine")
  Kit.tap("a", 20)
  Kit.shot("shrine-read")
  Kit.finish("a")
  -- A held direction walks two cells.
  Kit.step("right")
  Kit.step("up")
  Kit.equal(Kit.where(), WOOD .. " 14,23", "one walks round the shrine to the LASS")
  Kit.shot("shrine-side")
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
