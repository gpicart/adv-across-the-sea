-- Route 27, east of New Bark Town by the sea: the first of KANTO's ground, and
-- the TOHJO FALLS, under whose mountain the road goes on.
local function rival(who, name, x, y, facing, sight, says)
  return { "OBJ_EVENT_GFX_" .. who, x, y, facing, name = name, trainer = name, sight = sight,
    talk = { { "say", says } } }
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

-- What the fisher says to whoever comes ashore, once.
local ASHORE = {
  { "walk", "welcome", "!" },
  { "say", "Hey! Do you know what you've just\ndone?\\pYou put a foot in KANTO!\\p"
    .. "Look at the map in your POKéPAD if\nyou don't believe me." },
  { "var", "LEAGUE_ROAD", 1 },
}

local function shore()
  local cells = {}
  for x = 18, 23 do cells[#cells + 1] = { x, 12 } end
  for y = 6, 11 do cells[#cells + 1] = { 24, y } end
  return cells
end

return {
  id = "JO_ROUTE_27",
  mapType = 3, -- a road
  song = "MUS_RG_ROUTE24",
  border = "t",
  grid = [[
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^tttttttttttttttttttttttttttttttttttttttt
    tttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^^^tttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^tttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttt^^^^^^^^^^^^^^^^^^^^^^^^tttttttttttttttttttttttttttttttttttttttt
    tttttt~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^~~~~~~,,tttttttttttttttttttttttttttttttt
    tttttt~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^~~~~~~,,tttttttttttttttttttttttttttttttt
    ~~~~~~~~~~~~~~~~~~rr~~~~,,,,,,,,,,,,,,,,~~~~~~ttggggtttttt~~~~~~~~tttt,,,,,,,,,,
    ~~~~~~~~~~~~~~~~~~rr~~~~,,,,,,,,,,,,,,,,~~~~~~ttggggtttttt~~~~~~~~ttttvvvvvv,,,,
    ~~~~~~~~rr~~~~~~~~rr~~~~,,,,tt,,,,,,,,,,~~~~~~ttgggggggg,,================,,tttt
    ~~~~~~~~rr~~~~~~~~rr~~~~,i,,tt,,,,,,,,,,~~~~~~ttgggggggg,,================,,tttt
    ~~~~~~~~~~~~~~~~~~~~rr~~,,,,,,<,,,,,,,^^tt~~~~~~~~tttt~~~~~~~~~~~~~~~~~~==~~~~~~
    ~~~~~~~~~~~~~~~~~~~~rr~~,,,,,,Lvvvvv,,^^tt~~~~~~~~tttt~~~~~~~~~~~~~~~~~~==~~~~~~
    tttt~~~~~~tttttt^^,,,,,,,,,,,,,,,,,,tt^^tt~~~~ttttttttttttttttrrrr~~~~~~========
    tttt~~~~~~tttttt^^,,,,,,,,,,,,,,,,,,tt^^tt~~~~ttttttttttttttttrrrr~~~~~~========
    tttt~~~~rrtt^^tttttt,,,,~~~~~~tt^^tt^^tttttttttt~~~~,,tttt,,,,~~rr~~~~~~~~~~~~~~
    tttt~~~~rrtt^^tttttt,,,,~~~~~~tt^^tt^^tttttttttt~~~~,,tttt,,,,~~rr~~~~~~~~~~~~~~
    tttt^^^^wwttttttttttttttrrrr~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~~~~~~~~~rrrrrrrrrrrr
    tttt^^^^wwttttttttttttttrrrr~~~~~~~~~~~~~~~~~~~~~~~~rr~~~~~~~~~~~~~~rrrrrrrrrrrr
    ttttwwwwwwttttttttttwwwwwwrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrwwwwwwwwwwww
    ttttwwwwwwttttttttttwwwwwwrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrwwwwwwwwwwww
    ttttwwwwwwttttttttttwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    ttttwwwwwwttttttttttwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    ttttwwwwwwttttttttttwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    ttttwwwwwwttttttttttwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    ttttwwwwwwttttttttttwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    ttttwwwwwwttttttttttwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
  ]],
  connections = {
    { map = "JO_NEW_BARK_TOWN", dir = "west", offset = -8 }, { map = "JO_ROUTE_26", dir = "east", offset = -88 },
  },
  things = { { "mouth", 26, 5 }, { "mouth", 36, 5 }, { "home", 30, 9 } },
  doors = {
    { 31, 9, "door", to = "JO_ROUTE_27_HOUSE", at = 1 },
    { 26, 5, "opening", to = "JO_TOHJO_FALLS", at = 1 },
    { 36, 5, "opening", to = "JO_TOHJO_FALLS", at = 2 },
  },
  people = {
    rival("COOLTRAINER_M", "blake", 48, 9, "up", 3,
      "Whoever gets through this road sees\nthe truth!\\pSorry. I only wanted to say something\nthat sounds good."),
    rival("COOLTRAINER_M", "brian", 58, 8, "right", 4,
      "A good TRAINER can tell who else is\none. I should have trusted my nose."),
    rival("COOLTRAINER_F", "reena", 72, 12, "up", 4,
      "You're young, but nobody should think\nless of you for it. I did, and look."),
    rival("COOLTRAINER_F", "megan", 37, 8, "down", 2,
      "I'm comparing POKéMON before and after\nthey evolve.\\p"
        .. "They do get stronger. But some moves\ncome later to them."),
    rival("YOUNGSTER", "gilbert", 65, 9, "left", 3,
      "You'll do well at the LEAGUE. That's\nwhat my mind says.\\pIt also said that I'd beat you, so…"),
    rival("YOUNGSTER", "jose", 58, 15, "right", 3,
      "We whistle like birds, and so our\nPOKéMON know what we want.\\p"
        .. "Once I ordered a pizza by mistake."),
    { "OBJ_EVENT_GFX_FISHER", 21, 13, "up", name = "welcome", talk = {
      { "say", "JOHTO ends here, and KANTO begins.\\pI fish with one foot on each side." },
    } },
    ball(53, 14, "ball1", "ROUTE_27_RARE_CANDY", "ITEM_RARE_CANDY"),
    ball(60, 14, "ball2", "ROUTE_27_TM", "ITEM_TM22"),
  },
  signs = { { 25, 9, "TOHJO FALLS\nWhere KANTO and JOHTO meet" } },
  scenes = { { cells = shore(), var = "LEAGUE_ROAD", is = 0, steps = ASHORE } },
}
