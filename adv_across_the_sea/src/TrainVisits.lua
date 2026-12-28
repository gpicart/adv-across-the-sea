-- Where the PASS of the MAGNET TRAIN comes from: the doll that the COPYCAT of
-- Saffron City lost in Vermilion City, and PROF. OAK with the GS BALL.  They are people of maps of the region
-- across the sea (src/OwnVisits.lua).
local COPYCATS, FAN_CLUB = "FR_SAFFRON_CITY_COPYCATS_HOUSE_2F", "FR_VERMILION_CITY_POKEMON_FAN_CLUB"
local SaffronStation = require((...):gsub("[^.]+$", "") .. "SaffronStation")
local GsBallStory = require((...):gsub("[^.]+$", "") .. "GsBallStory")
local COPYCAT = 4 -- her number in her house

local THANKS = {
  { "say", "COPYCAT: Oh! Is that…?\nIt's my CLEFAIRY doll!\\pI thought I had lost it for good!" },
  { "take", "ITEM_LOST_ITEM" },
  { "say", "I was so sad that I didn't feel like\ncopying anybody.\\p"
    .. "This is for you. I won it, but I can't\ncopy a train, so I don't need it!" },
  { "item", "ITEM_PASS" },
  { "set", "PASS_GIVEN" },
  { "say", "The MAGNET TRAIN takes you all the way\nto GOLDENROD CITY.\\p"
    .. "The station is right here in the city,\nnext to SILPH CO.!" },
}

local MISSES = {
  { "say", "COPYCAT: I lost my CLEFAIRY doll…\\p"
    .. "I took it to VERMILION CITY to see the\nPOKéMON there, and it's gone!" },
  { "theirs", COPYCATS, COPYCAT },
}

return {
  {
    id = COPYCATS,
    -- What somebody of the map does from now on, by their number.
    instead = {
      [COPYCAT] = {
        { "ifSet", "PASS_GIVEN", yes = { { "theirs", COPYCATS, COPYCAT } }, no = {
          { "ifItem", "ITEM_LOST_ITEM", yes = THANKS, no = MISSES },
        } },
      },
    },
  },
  {
    id = FAN_CLUB,
    people = {
      { "OBJ_EVENT_GFX_BOY", 10, 8, "left", talk = {
        { "ifSet", "DOLL_GIVEN", yes = { { "ifSet", "PASS_GIVEN", yes = {
          { "say", "So the doll was hers! I'm glad that\nit's back home." },
        }, no = {
          { "say", "That girl lives in SAFFRON CITY. She\ncopies whoever talks to her." },
        } } }, no = {
          { "say", "Look! Somebody left a CLEFAIRY doll\nhere.\\p"
            .. "There was a girl of SAFFRON CITY who\ncopied everything the CHAIRMAN said.\\p"
            .. "I bet it's hers. Will you take it to\nher?" },
          { "item", "ITEM_LOST_ITEM" },
          { "set", "DOLL_GIVEN" },
        } },
      } },
    },
  },
  {
    id = SaffronStation.MAP,
    signs = {
      { SaffronStation.SIGN.x, SaffronStation.SIGN.y, "SAFFRON CITY STATION\\pTHE MAGNET TRAIN" },
    },
  },
  GsBallStory.VISIT,
}
