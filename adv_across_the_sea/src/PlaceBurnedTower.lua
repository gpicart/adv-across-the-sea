-- BURNED TOWER: Silver is looking for what sleeps under it, and it is the
-- player who falls and wakes it up: the floor is whole until Silver loses,
-- and then it breaks under them.  The ladder between the two floors is only
-- there once the three have gone, as in Crystal: before, the way down is the
-- hole, and the way out is past them.
local TOWN, CELLAR = "JO_ECRUTEAK_CITY", "JO_BURNED_TOWER_B1F"

local SCORN = {
  { "song", "MUS_RG_RIVAL_EXIT" },
  { "say", "SILVER: …Humph! It's always the same\nwith the weak. You talk too much.\\p"
    .. "And you'd never catch a POKéMON of\nlegend anyway." },
}

-- The flag that opens the hole takes Silver away, too, the next time.
local BREAK = { "ifSet", "SILVER_LEFT_BURNED", no = {
  { "silence" },
  { "sound", "SE_M_EARTHQUAKE" },
  { "watch", "floorShakes" },
  { "walk", "player", "!", "wait", "wait", "wait" },
  { "set", "SILVER_LEFT_BURNED" },
  { "sound", "SE_BREAKABLE_DOOR" },
  { "gates" },
  { "watch", "boardsBreak" },
  { "sound", "SE_FALL" },
  { "watch", "playerSinks" },
  { "walk", "silver", "!", "wait" },
  { "say", "SILVER: Humph! What are you doing,\nfalling into a hole?" },
} }
local SINK = { "drop", CELLAR, 14, 13 }

local MEETING = {
  { "walk", "silver", "look right", "!", "wait" },
  { "song", "MUS_RG_ENCOUNTER_RIVAL" },
  -- To the boards that will not hold.
  { "walk", "player", "left" },
  { "walk", "silver", "right" },
  { "say", "SILVER: ……\n…Oh. It's you.\\p"
    .. "They say that POKéMON of legend sleep\nhere. I came for them.\\p"
    .. "And there's nothing! All this way to\nan old ruin for nothing!\\p"
    .. "It's your fault. You bring bad luck!" },
  { "fight", "silver3", won = SCORN },
  { "var", "BURNED", 1 },
  BREAK,
  SINK,
}

-- Whoever comes back later finds the hole, and falls alone; and who beat
-- Silver when the floor did not break yet, breaks it now.
local FALL = {
  { "ifSet", "SILVER_LEFT_BURNED", yes = { { "sound", "SE_FALL" }, { "watch", "playerSinks" } }, no = {
    { "walk", "silver", "look right" },
    BREAK,
  } },
  SINK,
}

-- EUSINE introduces himself to whoever comes in, and goes back to his search.
local HELLO = {
  { "ifSet", "SEARCHERS_OFF_TOWER", no = {
    { "walk", "eusine", "!", "wait" },
    { "walk", "eusine", "down", "down", "left", "left", "down", "look left" },
    { "walk", "player", "look right" },
    { "say", "EUSINE: I'm EUSINE. I'm on the trail\nof a POKéMON called SUICUNE.\\p"
      .. "And you? {PLAYER}? A pleasure!\\p"
      .. "It's somewhere in this tower, I'm sure\nof it. But where?" },
    { "walk", "eusine", "up", "right", "right", "up", "up", "look down" },
  } },
  { "var", "EUSINE_MET", 1 },
}

local LEAPS = { "sound", "SE_WARP_OUT" }

-- In silence, but for what each one cries when it wakes up.
local AWAKE = {
  { "walk", "player", "look up" },
  { "silence" },
  { "say", "…!" },
  { "walk", "raikou", "!", "look down", "wait", "wait" },
  { "cry", "RAIKOU" },
  LEAPS,
  { "walk", "raikou", "leap left", "leap left", "leap left" },
  { "leave", "raikou" },
  { "walk", "entei", "!", "look down", "wait", "wait" },
  { "cry", "ENTEI" },
  LEAPS,
  { "walk", "entei", "leap right", "leap right", "leap right" },
  { "leave", "entei" },
  { "walk", "suicune", "down", "wait" },
  { "cry", "SUICUNE" },
  { "walk", "suicune", "wait", "wait" },
  { "say", "SUICUNE looks at you for a moment,\nas if it knew you." },
  -- Round the player, and past them.
  LEAPS,
  { "walk", "suicune", "leap right", "leap down", "leap down", "leap left" },
  { "walk", "player", "look down" },
  { "cry", "SUICUNE" },
  LEAPS,
  { "walk", "suicune", "leap down", "leap down", "leap down" },
  { "leave", "suicune" },
  { "song" },
  { "set", "BEASTS_GONE" },
  { "gates" },
  { "set", "SEARCHERS_OFF_TOWER" },
  { "clear", "MORTY_OFF_GYM" },
  { "var", "BEASTS", 1 },
  { "clear", "EUSINE_OFF_CELLAR" },
  { "appear", "eusine" },
}

-- To the ladder, round whoever stands beside him.
local function goes(...) return { { "walk", "eusine", ... } } end
local AWAY = { "ifFacing", "right", yes = goes("down", "left", "left", "down", "down", "left"),
  no = goes("left", "down", "left", "down", "down", "left") }

local THANKS = {
  { "walk", "eusine", "!" },
  { "say", "EUSINE: I came down, too, and…\nDid you see that?\\p"
    .. "SUICUNE went past me like the wind,\nright before my eyes!\\p"
    .. "Ten years I've been after it, and I've\nfinally seen it. I could cry!\\p"
    .. "And I owe it to you, {PLAYER}.\nThank you!" },
  { "say", "They say that the three only let some\npeople come near, to test them.\\p"
    .. "I'll follow SUICUNE wherever it goes.\nWe'll meet again. Farewell!" },
  AWAY,
  { "sound", "SE_EXIT" },
  { "leave", "eusine" },
  { "set", "EUSINE_OFF_CELLAR" },
  { "var", "BEASTS", 2 },
}

return {
  {
    id = "JO_BURNED_TOWER_1F",
    mapType = 8, -- an inside
    song = "MUS_RG_POKE_TOWER",
    room = { walls = "burned", width = 16, height = 17 },
    things = { { "burnedRuins", 0, 0 } },
    gates = { { "BEASTS_GONE", "wholeBoards", 5, 16 }, { "SILVER_LEFT_BURNED", "soundBoards", 7, 10 } },
    doors = {
      { 7, 16, "down", to = TOWN, at = 5 },
      { 5, 16, "ladder", to = CELLAR, at = 1 },
    },
    people = {
      { "silver", 6, 10, "up", hidden = "SILVER_LEFT_BURNED", talk = { { "say", "SILVER: …" } } },
      { "eusine", 10, 13, "down", hidden = "SEARCHERS_OFF_TOWER", talk = {
        { "say", "EUSINE: SUICUNE is somewhere in here,\n{PLAYER}. I can feel it. But where?" },
      } },
      { "morty", 12, 15, "left", hidden = "SEARCHERS_OFF_TOWER", talk = {
        { "say", "MORTY: I'm the LEADER of ECRUTEAK's\nGYM. We study the three of legend:\\l"
          .. "SUICUNE, ENTEI and RAIKOU.\\p"
          .. "EUSINE asked me to look into this\ntower. The GYM will have to wait." },
      } },
      { "OBJ_EVENT_GFX_FAT_MAN", 15, 9, "left", name = "ned", trainer = "ned", sight = 3, talk = {
        { "say", "It wasn't me who burned it! It was\nlike this when I came." },
      } },
      { "OBJ_EVENT_GFX_FAT_MAN", 13, 12, "up", name = "dick", trainer = "dick", sight = 1, talk = {
        { "say", "Who'd breathe fire in here? Me!\nThere's nothing left to burn." },
      } },
      { "OBJ_EVENT_GFX_ITEM_BALL", 12, 3, "down", hidden = "BURNED_HP_UP", found = "ITEM_HP_UP" },
    },
    buried = { { 6, 8, "ITEM_ETHER", hidden = "BURNED_HIDDEN_ETHER" },
      { 11, 12, "ITEM_ULTRA_BALL", hidden = "BURNED_HIDDEN_BALL" } },
    signs = {},
    scenes = {
      { var = "EUSINE_MET", is = 0, steps = HELLO },
      { cells = { { 9, 10 } }, var = "BURNED", is = 0, steps = MEETING },
      { cells = { { 8, 10 } }, var = "BURNED", is = 1, steps = FALL },
    },
  },
  {
    id = CELLAR,
    mapType = 4, -- under the ground
    song = "MUS_RG_POKE_TOWER",
    border = "#",
    grid = [[
      ############################
      ############################
      ############################
      ############################
      ############################
      ############################
      ############################
      #########c#cccccc#c#########
      #########c#cccccc#c#cc######
      #########c#cccccc#c#cc######
      #########c#cccccc#c#*c######
      #########c####c###c#*c######
      #########cccccccccc#*c######
      ###########cccccc###cc######
      ###########cccccc###cc######
      ##############c#####c*######
      ########****ccc**ccccc######
      ########**cccccccccc**######
      ##########cccccc############
      ##########ccc*c*############
      ############################
      ############################
      ############################
      ############################
      ############################
      ############################
    ]],
    things = { { "burnedNests", 11, 8 }, { "burnedBoards", 12, 14 }, { "burnedBeams", 8, 14 },
      { "burnedLadder", 11, 18 } },
    later = { { "BEASTS_GONE", { { 11, 17 }, { 11, 18 }, { 11, 19 } } } },
    doors = { { 11, 19, "ladder", to = "JO_BURNED_TOWER_1F", at = 2 } },
    people = {
      { "OBJ_EVENT_GFX_RAIKOU", 11, 7, "down", name = "raikou", hidden = "BEASTS_GONE" },
      { "OBJ_EVENT_GFX_SUICUNE", 14, 8, "down", name = "suicune", hidden = "BEASTS_GONE" },
      { "OBJ_EVENT_GFX_ENTEI", 16, 7, "down", name = "entei", hidden = "BEASTS_GONE" },
      { "eusine", 14, 16, "up", hidden = "EUSINE_OFF_CELLAR", talk = THANKS },
      { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", 21, 12, "down" },
      { "OBJ_EVENT_GFX_ITEM_BALL", 20, 8, "down", hidden = "BURNED_ETHER", found = "ITEM_MAX_ETHER" },
    },
    signs = {},
    scenes = {
      { cells = { { 14, 10 } }, var = "BEASTS", is = 0, steps = AWAKE },
      { cells = { { 14, 15 } }, var = "BEASTS", is = 1, steps = THANKS },
    },
  },
}
