-- The GYM of Goldenrod City: a maze of flower boxes for NORMAL POKéMON.  WHITNEY
-- cries when she loses, and gives her BADGE once she has been calmed down.
local RoomLetters = require((...):gsub("[^.]+$", "") .. "RoomLetters")
local TOWN = "JO_GOLDENROD_CITY"

-- The maze, from the first row of floor on (src/RoomLetters.lua).
local MAZE = {
  "FF................FF",
  ".......FFFFF........",
  "..FFFFFF....FFFFFF..",
  "...FFF.F..FFF.FFF..F",
  ".F..F....FF....F....",
  ".F..F.........F.....",
  "....F..F..F...F.FF..",
  ".FFFF..F..F...F..FF.",
  "..F...........FF..F.",
  "...FF.F.FF..F...F.F.",
  ".F..F..........FF.F.",
  "..F.FF........F...F.",
  "F....F..........FF..",
  "......F.FFFF..FFF.F.",
  ".S..S.FFF..FF.F.....",
  "F......FF....FF.F...",
  "..........FF......FF",
}

local BADGE = {
  { "say", "WHITNEY: …Sniff…\\pWhat? What do you want? A BADGE?\nOh, that's right!" },
  { "got", "{PLAYER} received the\nPLAINBADGE!", "MUS_OBTAIN_BADGE" },
  { "set", "PLAIN_BADGE" },
  { "var", "WHITNEY", 3 },
  { "say", "WHITNEY: Now your POKéMON can use\nSTRENGTH outside of a battle.\\p"
    .. "And you can have this one, too!" },
  { "item", "ITEM_TM45" },
  { "set", "WHITNEY_TM" },
  { "say", "WHITNEY: It's ATTRACT! It's for a\nPOKéMON with a lot of charm.\\p"
    .. "Just made for a cutie like me, isn't\nit?" },
}

local TALK = {
  { "ifIs", "WHITNEY", 1, yes = { { "say", "WHITNEY: Waaaaah! Waaaaah!\\p…Sob… You meanie!" } }, no = {
    { "ifIs", "WHITNEY", 2, yes = BADGE, no = {
      { "ifSet", "WHITNEY_TM", no = {
        { "say", "WHITNEY: Have you made some room?" },
        { "item", "ITEM_TM45" },
        { "set", "WHITNEY_TM" },
      } },
      { "say", "WHITNEY: Ah, I needed that cry!\\pCome and see me again. Bye-bye!" },
    } },
  } },
}

local CALM = {
  { "walk", "bridget", "!", "wait" },
  { "say", "Oh, no. You made WHITNEY cry.\\p"
    .. "Don't worry, she'll stop soon. It's\nthe same whenever she loses." },
  { "var", "WHITNEY", 2 },
}

return {
  id = "JO_GOLDENROD_GYM",
  mapType = 8, -- an inside
  song = "MUS_RG_GYM",
  room = { walls = "pink", width = 20, height = 19 },
  things = RoomLetters.of(MAZE, 2, "logs", {
    { "heartPicture", 2, 0 }, { "heartPicture", 6, 0 }, { "heartPicture", 12, 0 },
    { "heartPicture", 16, 0 }, { "gymMat", 2, 18 },
  }),
  doors = { { 2, 18, "down", to = TOWN, at = 2 }, { 3, 18, "down", to = TOWN, at = 2, aside = true } },
  people = {
    { "whitney", 8, 4, "down", trainer = "whitney", won = {
      { "var", "WHITNEY", 1 },
      { "say", "WHITNEY: Waaaaah! You didn't have to\nbe so serious about it!" },
    }, talk = TALK },
    { "OBJ_EVENT_GFX_LASS", 9, 14, "right", name = "carrie", trainer = "carrie", sight = 4, talk = {
      { "say", "Don't let a cute face fool you. Mine\nhave teeth!" },
    } },
    { "OBJ_EVENT_GFX_LASS", 9, 7, "left", name = "bridget", trainer = "bridget", sight = 4, talk = {
      { "say", "I want to beat WHITNEY one day…\\p"
        .. "If I lose, I'll try harder the next\ntime. That's how it works!" },
    } },
    { "OBJ_EVENT_GFX_BEAUTY", 0, 3, "down", name = "victoria", trainer = "victoria", sight = 3, talk = {
      { "say", "You must be good if you beat me.\nKeep going!" },
    } },
    { "OBJ_EVENT_GFX_BEAUTY", 19, 6, "down", name = "samantha", trainer = "samantha", sight = 3, talk = {
      { "say", "I taught MEOWTH moves against every\ntype. Every one!" },
    } },
    { "OBJ_EVENT_GFX_GYM_GUY", 5, 16, "down", name = "guide", talk = {
      { "ifSet", "PLAIN_BADGE", yes = {
        { "say", "You won? Great! I was… smelling the\nflowers. I missed it." },
      }, no = {
        { "say", "Hey! In this GYM they use NORMAL\nPOKéMON.\\p"
          .. "Bring one that FIGHTS with its fists.\nThey can't stand that!\\p"
          .. "And watch her MILTANK. When it begins\nto roll, it doesn't stop!" },
      } },
    } },
  },
  signs = {
    { 1, 16, "GOLDENROD CITY POKéMON GYM\nLEADER: WHITNEY" },
    { 4, 16, "GOLDENROD CITY POKéMON GYM\nLEADER: WHITNEY" },
  },
  scenes = { { cells = { { 8, 6 } }, var = "WHITNEY", is = 1, steps = CALM } },
}
