-- Route 41: open sea around the WHIRL ISLANDS, which nobody gets to yet, and
-- on the west Cianwood City.
local function swimmer(who, x, y, facing, name, says)
  return { "OBJ_EVENT_GFX_SWIMMER_" .. who .. "_WATER", x, y, facing, name = name, trainer = name, sight = 3,
    talk = { { "say", says } } }
end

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
    ~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~rryy~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~rryy~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~yyyyyyyyyyyy~~~~~~~~~~~~~~~~rr~~yyyy~~~~~~~~~~rrww
    ~~~~yyyyyyyyyyyy~~~~~~~~~~~~~~~~rr~~yyyy~~~~~~~~~~rrww
    ~~~~yyyy^^^^^^^^^^~~~~~~~~~~~~yyyyyyyyyyyy~~~~~~~~rrww
    ~~~~yyyy^^^^^^^^^^~~~~~~~~~~~~yyyyyyyyyyyy~~~~~~~~rrww
    ~~~~rryy^^^^^^^^^^~~~~~~~~~~yyyy^^^^^^^^yy~~~~~~~~rrww
    ~~~~rryy^^^^^^^^^^~~~~~~~~~~yyyy^^^^^^^^yy~~~~~~~~rrww
    ~~~~~~~~yyyyyjyyyy~~~~~~~~~~yyyy^^^^^^^^~~~~~~~~~~rrww
    ~~~~~~~~yyyyyyyyyy~~~~~~~~~~yyyy^^^^^^^^~~~~~~~~~~rrww
    ~~~~~~~~~~yyyyrr~~~~~~~~~~~~~~~~yyyyyjyyrr~~~~~~~~rrww
    ~~~~~~~~~~yyyyrr~~~~~~~~~~~~~~~~yyyyyyyyrr~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~yyrr~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~yyrr~~~~~~~~~~~~rrww
    ~~rr~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~~~~~~~rrww
    ~~rr~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rrww
    ~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~yyyyyyyy~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~yyyyyyyy~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~yy^^^^^^^^yy~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~yy^^^^^^^^yy~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~^^^^^^^^^^^^~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~^^^^^^^^^^^^~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~rrww
    ~~~~~~rryyyyyjyyyy~~~~~~~~~~~~~~yyyyyyrr~~~~~~~~~~rrww
    ~~~~~~rryyyyyyyyyy~~~~~~~~~~~~~~yyyyyyrr~~~~~~~~~~rrww
    ~~~~~~~~yyyy~~~~~~~~~~~~~~~~~~yyyyyyyyyyyyyy~~~~~~rrww
    ~~~~~~~~yyyy~~~~~~~~~~~~~~~~~~yyyyyyyyyyyyyy~~~~~~rrww
    ~~~~~~~~yy~~rr~~~~~~~~~~~~~~yyyyyy^^^^^^^^yy~~~~~~rrww
    ~~~~~~~~yy~~rr~~~~~~~~~~~~~~yyyyyy^^^^^^^^yy~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~^^^^^^^^^^yy~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~^^^^^^^^^^yy~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rr~~yyyjyyyy~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rr~~yyyyyyyy~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rrww
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~rrww
    ~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~rr~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~rrww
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
  doors = {},
  people = {
    swimmer("M", 32, 6, "left", "charlie", "Isn't it nice to float here, with\nnothing to do?"),
    swimmer("M", 46, 8, "right", "george",
      "It's still far to CIANWOOD, and going\nback isn't short either. What do I do?"),
    swimmer("M", 20, 26, "down", "berke",
      "It was a dark night, with a storm…\\pA huge POKéMON left the islands, and\n"
      .. "feathers of silver fell from it."),
    swimmer("M", 32, 30, "right", "kirk", "The current won't let me get to that\nisland. I've tried all day."),
    swimmer("M", 19, 46, "left", "mathew", "One secret of the islands: inside\nit's as black as night!"),
    swimmer("F", 17, 4, "right", "kaylee",
      "They say there's a great POKéMON deep\nunder the islands. What could it be?"),
    swimmer("F", 23, 19, "left", "susie", "Wasn't there a song about somebody who\nrides on a LAPRAS?"),
    swimmer("F", 27, 34, "left", "denise", "The sun is bad for the skin, but I put\nnothing on. It dirties the sea."),
    swimmer("F", 44, 28, "right", "kara", "I heard roars from inside the islands.\nIt gave me the chills!"),
    swimmer("F", 9, 50, "down", "wendy", "When they all shine at once it's so\nlovely that it's frightening."),
  },
  buried = {},
  signs = {
    { 13, 18, "WHIRL ISLANDS\nThe sea is too rough to go in." },
    { 37, 20, "WHIRL ISLANDS\nThe sea is too rough to go in." },
    { 13, 38, "WHIRL ISLANDS\nThe sea is too rough to go in." },
    { 37, 46, "WHIRL ISLANDS\nThe sea is too rough to go in." },
  },
  scenes = {},
}
