-- The insides on the way to MT. SILVER: the house of somebody famous, on
-- Route 28, and the CENTER at the foot of the mountain.
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local INSIDE = 8

local HERS = {
  { "ifSet", "STEEL_WING_GIVEN", yes = {
    { "say", "It's hard to be famous. Everybody\nknows you, and nobody does.\\pOut here I can just be me." },
  }, no = {
    { "say", "Oh, no! You found me! And I was so\nwell hidden…\\p"
      .. "Please, tell nobody that I'm here!\nThis is for keeping my secret, OK?" },
    { "item", "ITEM_TM47", yes = {
      { "set", "STEEL_WING_GIVEN" },
      { "say", "It's STEEL WING. FEAROW and I used it\nin a film. It shines, on the screen!" },
    }, no = { { "say", "You have no room for it? Then come\nback later… but come alone!" } } },
  } },
}
local SHELF = "A shelf of films, and she is on the\ncover of all of them!"

return {
  { id = "JO_ROUTE_28_HOUSE", mapType = INSIDE, song = "MUS_RG_FUCHSIA",
    room = { walls = "oldBlack", width = 10, height = 8, mats = { 2, 4, 6, 3 } },
    doors = { { 4, 7, "down", to = "JO_ROUTE_28", at = 1 } },
    things = {
      { "oldBooks", 0, 0 }, { "oldBooks", 2, 0 }, { "roundWindow", 5, 0 }, { "oldTelevision", 7, 0 },
      { "quiltTable", 3, 4 }, { "smallPine", 0, 6 }, { "paperLamp", 9, 6 }, { "entrance", 3, 7 },
    },
    people = {
      { "OBJ_EVENT_GFX_BEAUTY", 2, 3, "right", name = "star", talk = HERS },
      { "OBJ_EVENT_GFX_FEAROW", 6, 5, "left", name = "fearow", talk = {
        { "cry", "FEAROW" },
        { "say", "FEAROW: Feero!" },
      } },
    },
    signs = { { 0, 1, SHELF }, { 1, 1, SHELF }, { 2, 1, SHELF }, { 3, 1, SHELF } } },
  TownInsides.center("JO_MT_SILVER_CENTER", "JO_MT_SILVER", 1, 12, {
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 10, 5, "left", name = "climber", talk = {
      { "say", "They climb MT. SILVER because they\nwant to be stronger, danger or not.\\p"
        .. "With POKéMON you trust you can go\nanywhere. I'm still packing…" },
    } },
  }),
}
