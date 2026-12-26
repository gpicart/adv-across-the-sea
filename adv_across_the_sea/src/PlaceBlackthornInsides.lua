-- The insides of Blackthorn City, but the GYM.
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local JohtoTrades = require((...):gsub("[^.]+$", "") .. "JohtoTrades")
local TOWN = "JO_BLACKTHORN_CITY"
local INSIDE = 8

local function home(id, at, things, people, signs)
  return { id = id, mapType = INSIDE, song = "MUS_RG_FUCHSIA", things = things, people = people, signs = signs,
    room = { walls = "home", width = 10, height = 8 }, doors = { { 4, 7, "down", to = TOWN, at = at } } }
end

return {
  TownInsides.center("JO_BLACKTHORN_CENTER", TOWN, 5, 10, {
    { "OBJ_EVENT_GFX_GENTLEMAN", 10, 5, "left", name = "gentleman", talk = {
      { "say", "Deep in these mountains there's a cave\nwhere the dragons live, they say.\\p"
        .. "Only the clan of BLACKTHORN goes in." },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 4, 7, "right", name = "trainer", talk = {
      { "say", "A move that a POKéMON learned from an\nHM can't be forgotten so easily.\\p"
        .. "For that there's the MOVE DELETER." },
    } },
  }),
  TownInsides.mart("JO_BLACKTHORN_MART", TOWN, 4, { { "shop", "blackthorn" } }, {
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 7, 5, "down", name = "shopper", talk = {
      { "say", "I can't afford a MAX POTION, so I buy\nHYPER POTIONS. They do the job." },
    } },
    { "OBJ_EVENT_GFX_BLACK_BELT", 9, 3, "up", name = "planner", talk = {
      { "say", "MAX REPEL keeps the weak ones away.\nIt lasts longer than any other." },
    } },
  }),
  home("JO_BLACKTHORN_DRAGON_HOUSE", 2, {
    { "bookcase", 0, 0 }, { "window", 3, 0 }, { "television", 6, 0 }, { "drawers", 9, 0 },
    { "greenTable", 1, 3 }, { "plant", 0, 6 }, { "mat", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_OLD_WOMAN", 7, 3, "down", name = "granny", talk = {
      { "say", "The TRAINERS of a clan that lives here\nin BLACKTHORN command dragons.\\p"
        .. "That's why this town has so many old\ntales about them." },
    } },
    { "dratini", 7, 5, "down", name = "dratini", talk = {
      { "cry", "DRATINI" },
      { "say", "DRATINI: Draaa!" },
    } },
  }, { { 0, 1, "“The dragon who made the lake.”" }, { 1, 1, "“The dragon who made the lake.”" } }),
  home("JO_BLACKTHORN_EMYS_HOUSE", 3, {
    { "bookcase", 0, 0 }, { "window", 3, 0 }, { "cupboard", 6, 0 }, { "plant", 9, 6 },
    { "woodenTable", 1, 4 }, { "mat", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_LASS", 6, 4, "down", name = "emy", talk = JohtoTrades.steps("DORIS", {
      offer = "I'm EMY! DRAGONAIR is so cute, and I\ndon't have one.\\p"
        .. "Do you have a girl DRAGONAIR? I'd give\nyou my DODRIO for her!",
      no = "EMY: You don't want to trade?\nOh, darn…",
      wrong = "EMY: That's not a girl DRAGONAIR.\nOh, darn…",
      done = "EMY: Wow! Thank you! I always wanted\na DRAGONAIR!",
      after = "EMY: How is that DODRIO of mine?\\pYour DRAGONAIR is so pretty that I\ncan't stop looking at her!",
    }) },
  }, { { 0, 1, "A magazine with DRAGONAIR on the\ncover." }, { 1, 1, "A magazine with DRAGONAIR on the\ncover." } }),
  {
    id = "JO_BLACKTHORN_DELETERS_HOUSE",
    mapType = INSIDE,
    like = "FR_FUCHSIA_CITY_HOUSE3",
    keep = "all",
    people = {},
    signs = {},
    doors = { { 4, 7, "down", to = TOWN, at = 6 } },
  },
}
