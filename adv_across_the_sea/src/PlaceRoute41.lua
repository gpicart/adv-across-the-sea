-- Route 41: the sea, with the four WHIRL ISLANDS in it, each inside currents
-- that only a whirlpool opens, and on the west Cianwood City.
local whirlpool = require((...):gsub("[^.]+$", "") .. "Whirlpool")
local function swimmer(who, x, y, facing, name, says)
  return { "OBJ_EVENT_GFX_SWIMMER_" .. who .. "_WATER", x, y, facing, name = name, trainer = name, sight = 3,
    talk = { { "say", says } } }
end

-- One of two who are one trainer.
local function both(who, x, y, name, fight, says)
  return { "OBJ_EVENT_GFX_" .. who .. "_WATER", x, y, "down", name = name, trainer = fight, sight = 3,
    talk = { { "say", says } } }
end

local function sign(x, y) return { x, y, "WHIRL ISLANDS\nIt is dark inside. Bring a light." } end

return {
  id = "JO_ROUTE_41",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "w",
  grid = [[
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~%%%%%%~~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~%~~~~%~~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~%%%~~~~%~~~~%%%%~~~~~~~~~~~~~~~~~~~~%%%%%~~~~~~rrww
    ~~~%~~~~~~%%%%%%~~%~~~~~~~~~~~~~~~~~~~~%~~~%~~~~~~rrww
    ~%%%~~rryy~~~~~~~~%%%%~%~~~~~~~%%%%%%%%%~~~%~~~~~~rrww
    ~%~~~~rryy~~~~~~~~~~~%~%~~~~~~~%~~~~~~~~~~~%%%~~~~rrww
    ~%~~yyyyyyyyyyyy~~~~~%~%~~~%%%%%rr~~yyyy~~~~~%~~~~rrww
    ~%~~yyyyyyyyyyyy~~~~~%~%~~%%~~~~rr~~yyyy~~~~~%~~~~rrww
    ~%~~yyyy^^^^^^^^rr~~~~~%~~%~~~yyyyyyyyyyyy~~~%~~~~rrww
    ~%~~yyyy^^^^^^^^rr~~%%%%~~%~~~yyyyyyyyyyyy~~~%%%~~rrww
    ~%~~rryy^^^^^^^^yyrr%~~~~~%~~~yy^^^^^^^^yyyy~~~%~~rrww
    ~%%%rryy^^^^^^^^yyrr%~~~~~%~~~yy^^^^^^^^yyyy~~~%~~rrww
    ~~~%~~~~yyyyyjyyyy~~%~~~~~%~yyyy^^^^^^^^yy~~~%%%~~rrww
    ~~~%~~~~yyyyyyyyyy~~%%~~%%%~yyyy^^^^^^^^yy~~~%~~~~rrww
    ~~~%~~~~~~yyyyrr~~~~~%~~%~~~~~~~yyyyyjyyrr~~~%~~~~rrww
    ~~~%%%%%~~yyyyrr~~~~~%~~%~~~~~~~yyyyyyyyrr~~~%~~~~rrww
    ~~~~~~~%~~~~~~~~~~~~%%~~%~rr~~~~~~~~yyrr~~~%%%~~~~rrww
    ~~~~~~~%%%%%~~~~%%%%%~~~%~rr~~~~~~~~yyrr~~~%~~~~~~rrww
    ~~rr~~~~~~~%~~~~%~~~~~~~%~~~~%%%~~~~rr~~~%~%~~~~~~rrww
    ~~rr~~~~~~~%%%%%%~~~~~~~%~~~~%~%%%%%rr~~%%~%~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~%%%~~%~~~~~%~~~~%~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~%%%%~~~~~%%%%%%~~~~~~~~~rrww
    ~~~~~%~~~%%%%%%%%~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rrww
    ~~~~~%~~~%~~~~~~%~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rrww
    ~~~~~%~%%%rr~~~~%%%%%%~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~%%~%~~rr~~~~~~~~~%~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~%~~~~~yyyyyyyyyy~%~~~~rr~~~~~~~%%%%%%~~~~~~~~~rrww
    ~~~~%%~~~~yyyyyyyyyy~%%%~~rr~~~~~~%%~~~~%~~~~~~~~~rrww
    ~~~~~%~~yy^^^^^^^^yy~~~%~~~~~~~~%%%%~~~~%%%~~~~~~~rrww
    ~~~~~%~~yy^^^^^^^^yy~~~%~~%%%%%%%~~~~~~~~~%%%%~~~~rrww
    ~~~~~%~~rr^^^^^^^^rr~%%%~~%~~~~~rr~~~~~~~~~~~%~~~~rrww
    ~~~~~%~~rr^^^^^^^^rr~%~~~~%~~~~~rr~~~~~~~~~~~%~~~~rrww
    ~~~~~%rryyyyyjyyyy~~~%~~~~%~~~~~yyyyyyrr~~~~~%~~~~rrww
    ~~~~~%rryyyyyyyyyy~~~%~~%%%~~~~~yyyyyyrr~~~~~%~~~~rrww
    ~~~~~%~~yyyy~~~~~~~~~%~~%~~~~~yyyyyyyyyyyyyy~%~~~~rrww
    ~~~~%%~~yyyy~~~~%%%%%%~~%~~~~~yyyyyyyyyyyyyy~%%%~~rrww
    ~~~~%~~~yy~~rr~~%~~~~~~~%~~~yyyyyy^^^^^^^^yy~~~%~~rrww
    ~~~~%~~~yy~~rr%%%~~~~~~~%~~~yyyyyy^^^^^^^^yy~~%%~~rrww
    ~~~~%~~~~~~~~~%~~~~~~~~~%%~~~~~~rr^^^^^^^^yy~~%~~~rrww
    ~~~~%%~~~~%%%%%~~~~~~~~~~%%%~~~~rr^^^^^^^^yy~~%~~~rrww
    ~~~~~%~~~~%~~~~~~~~~~~rr~~~%~~rr~~yyyjyyyy~~~~%~~~rrww
    ~~~~~%%%%%%~~~~~~~~~~~rr~~~%~~rr~~yyyyyyyy~~%%%~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~%%~%~~~~~~~~~~~~rr%~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~%%%%%%%%%%%~~rr%~~~~~rrww
    ~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~~%~~~~%~~~~~rrww
    ~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~~%%%%%%~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrww
    rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrww
  ]],
  connections = {
    { map = "JO_ROUTE_40", dir = "north", offset = 28 },
    { map = "JO_CIANWOOD_CITY", dir = "west", offset = 0 },
  },
  things = {
    { "mouth", 12, 17 }, { "mouth", 36, 19 }, { "mouth", 12, 37 }, { "mouth", 36, 45 },
  },
  doors = {
    { 12, 17, "opening", to = "JO_WHIRL_ISLAND_NW", at = 1 }, { 36, 19, "opening", to = "JO_WHIRL_ISLAND_NE", at = 1 },
    { 12, 37, "opening", to = "JO_WHIRL_ISLAND_SW", at = 1 }, { 36, 45, "opening", to = "JO_WHIRL_ISLAND_SE", at = 1 },
  },
  people = {
    whirlpool(22, 12, "whirlpool1", "ROUTE_41_CALM_1"), whirlpool(42, 24, "whirlpool2", "ROUTE_41_CALM_2"),
    whirlpool(6, 30, "whirlpool3", "ROUTE_41_CALM_3"), whirlpool(28, 48, "whirlpool4", "ROUTE_41_CALM_4"),
    swimmer("M", 32, 6, "left", "charlie", "Isn't it nice to float here, with\nnothing to do?"),
    swimmer("M", 46, 8, "right", "george",
      "It's still far to CIANWOOD, and going\nback isn't short either. What do I do?"),
    swimmer("M", 20, 26, "down", "berke",
      "It was a dark night, with a storm…\\pA huge POKéMON left the islands, and\n"
      .. "feathers of silver fell from it."),
    swimmer("M", 32, 30, "right", "kirk", "The current won't let me get to that\nisland. I've tried all day."),
    swimmer("M", 19, 46, "left", "mathew", "One secret of the islands: inside\nit's as black as night!"),
    swimmer("F", 28, 8, "right", "kaylee",
      "They say there's a great POKéMON deep\nunder the islands. What could it be?"),
    both("SWIMMER_F", 14, 4, "nel", "nelsam", "NEL: My brother can swim to CIANWOOD\nand back. He says so, at least."),
    both("TUBER_M", 15, 4, "sam", "nelsam", "SAM: This isn't a float. It's my\nPOKéMON's bed!"),
    swimmer("F", 23, 19, "left", "susie", "Wasn't there a song about somebody who\nrides on a LAPRAS?"),
    swimmer("F", 27, 34, "left", "denise", "The sun is bad for the skin, but I put\nnothing on. It dirties the sea."),
    swimmer("F", 37, 30, "left", "kara", "I heard roars from inside the islands.\nIt gave me the chills!"),
    swimmer("F", 9, 50, "down", "wendy", "When they all shine at once it's so\nlovely that it's frightening."),
  },
  buried = { { 9, 35, "ITEM_MAX_ETHER", hidden = "ROUTE_41_HIDDEN_ETHER" } },
  signs = { sign(13, 18), sign(37, 20), sign(13, 38), sign(37, 46) },
  scenes = {},
}
