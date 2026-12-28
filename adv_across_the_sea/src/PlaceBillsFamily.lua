-- The house of BILL's family in Goldenrod City, by the sea.  He is there once
-- he comes back from ECRUTEAK CITY (src/PlaceEcruteakInsides.lua).
local TOWN, INSIDE = "JO_GOLDENROD_CITY", 8

local MOTHER = {
  { "ifSet", "BILL_AWAY", yes = {
    { "say", "He's home at last! He ate three\nplates, and went on with his machine.\\p"
      .. "At the table, {PLAYER}! He brought it\nto the table!" },
  }, no = {
    { "say", "You like POKéMON? My son BILL knows\nall there is to know about them!\\p"
      .. "They called him to ECRUTEAK CITY,\nto mend the PCs of its CENTER." },
  } },
}

local SISTER = {
  { "ifSet", "BILL_AWAY", yes = {
    { "say", "He says that he gave you his EEVEE. He\nnever gives anything to ME!" },
  }, no = {
    { "say", "When you leave a POKéMON in a PC, it's\nmy brother who keeps it safe.\\p"
      .. "Don't tell him that I said so, but\nhe's a genius." },
  } },
}

local BILL = {
  { "say", "{PLAYER}! How is that EEVEE? Did it\nevolve yet?\\p"
    .. "Some like stones, and some would only\ndo it for somebody they love.\\p"
    .. "I'd write it all down, but my mother\nwants me to eat first." },
}

return {
  id = "JO_GOLDENROD_BILLS_HOUSE",
  mapType = INSIDE,
  song = "MUS_RG_CELADON",
  room = { walls = "oldCity", width = 11, height = 8, mats = { 2, 4, 6, 3 } },
  things = {
    { "oldBooks", 0, 0 }, { "oldDesk", 3, 0 }, { "paperWindow", 6, 0 }, { "stairChest", 8, 0 },
    { "mealTable", 3, 4 }, { "smallPine", 0, 6 }, { "paperLamp", 10, 6 }, { "entrance", 4, 7 },
  },
  doors = { { 5, 7, "down", to = TOWN, at = 19 } },
  arrives = { { "ifSet", "BILL_AWAY", yes = { { "clear", "BILL_OFF_HOME" } }, no = { { "set", "BILL_OFF_HOME" } } } },
  people = {
    { "OBJ_EVENT_GFX_WOMAN_2", 8, 4, "left", name = "mother", talk = MOTHER },
    { "OBJ_EVENT_GFX_LASS", 1, 4, "right", name = "sister", talk = SISTER },
    { "OBJ_EVENT_GFX_BILL", 4, 3, "down", name = "bill", hidden = "BILL_OFF_HOME", talk = BILL },
  },
  signs = {
    { 0, 1, "Books about POKéMON, and notes in\nthe margins of every page." },
    { 1, 1, "Books about POKéMON, and notes in\nthe margins of every page." },
  },
}
