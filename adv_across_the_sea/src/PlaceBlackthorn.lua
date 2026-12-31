-- Blackthorn City, where the clan of the dragons lives, between the mountains:
-- CLAIR's GYM, and behind it the DRAGON'S DEN, where nobody goes in until she
-- has lost.
local function plate(x, y, words) return { x, y, words } end

local SANTOS = {
  { "ifDay", "saturday", yes = {
    { "ifSet", "SANTOS_GAVE", yes = {
      { "say", "SANTOS: …\\pSee you on another Saturday…\\pI have nothing else for you…" },
    }, no = {
      { "say", "SANTOS: …\\pIt's Saturday…\\pI'm SANTOS of Saturday…\\pHere…" },
      { "item", "ITEM_SPELL_TAG" },
      { "set", "SANTOS_GAVE" },
      { "say", "SANTOS: …\\pA SPELL TAG…\\pThe moves of GHOSTS get stronger…\\p"
        .. "You're going to be scared…" },
    } },
  }, no = {
    { "say", "SANTOS: It isn't Saturday today…" },
  } },
}

local function guard(x, y, name, hidden, says)
  return { "OBJ_EVENT_GFX_OLD_MAN_1", x, y, "down", name = name, hidden = hidden, talk = { { "say", says } } }
end

return {
  id = "JO_BLACKTHORN_CITY",
  mapType = 2, -- a city
  song = "MUS_RG_FUCHSIA",
  border = "^",
  grid = [[
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^,,^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^,i^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^oooooo^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^oooooo^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^oooooooooooooo^^^^^^^^^^^^^^
    ^^^^^^^^^^^^oooooooooooooo^^^^^^^^^^^^^^
    ^^^^^^^^^^^^ooo,,,,,,,oooo^^^^^^^^^^^^^^
    ^^^^^^^^^^^^ooo,,,,,,,oooo^^^^^^^^^^^^^^
    ^^^^^^^^^^^^ooo,,,,,,,oooo^^^^^^^^,,,,^^
    ^^^^^^^^^^^^ooo,,,,,,,oooo^^^^^^^^v,vv^^
    ^^^^^^^^^^^^oooo,,,,,,,,,,^^^^^^^^,,,,^^
    ^^^^^^^^^^^^oooo,i,,,,,,,,^^^^^^^^,,,,^^
    ^^^^^^^^^^,,,,,,,,,,,,^^,,^^^^^^^^,,,,^^
    ^^^^^^^^^^,,,,,,,,,,,,^^,,^^^^^^^^v,vv^^
    ^^^^^^^^^^,,,,,,^^^^^^^^,,^^^^^^^^....^^
    ^^^^^^^^^^vvv,vv^^^^^^^^vv^^^^^^^^....^^
    ^^^^^^^^^^........^^^^^^..^^^^^^......^^
    ^^^^^^^^^^........^^^^^^..^^^^^^......^^
    ^^^^^^^^^^........^^^^^^..^^^^^^......^^
    ^^^^^^..............^^....^^^^^^....^^^^
    ^^^^^^vvv.vv.....vv.^^vvvv^^......vv^^^^
    ^^^^^^....................^^........^^^^
    ^^^^^^vvvvvvv.vvvvvvvvvvvv^^........^^^^
    ^^^^..............................i.^^^^
    ^^^^.i..............................^^^^
    ^^^^......................^^......^^^^^^
    ^^^^......................^^......^^^^^^
    ^^....^^......................^^^^^^^^^^
    ^^....^^......................^^^^^^^^^^
    ^^..........................^^^^^^^^^^^^
    ^^.....i....................^^^^^^^^^^^^
    ^^^^..............^^^^^^^^^^^^^^^^^^^^^^
    ^^^^..............^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^......^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^......^^^^^^^^^^^^^^^^^^^^^^^^^^
  ]],
  connections = { { map = "JO_ROUTE_45", dir = "south", offset = 0 } },
  things = {
    { "gym", 15, 11 }, { "mountainHome", 12, 22 }, { "mountainHome", 28, 24 }, { "mountainHome", 8, 32 },
    { "mart", 14, 30 }, { "center", 20, 30 }, { "mouth", 36, 9 }, { "mouth", 20, 1 },
  },
  doors = {
    { 18, 11, "door", to = "JO_BLACKTHORN_GYM_1F", at = 1 },
    { 13, 22, "door", to = "JO_BLACKTHORN_DRAGON_HOUSE", at = 1 },
    { 29, 24, "door", to = "JO_BLACKTHORN_EMYS_HOUSE", at = 1 },
    { 16, 30, "door", to = "JO_BLACKTHORN_MART", at = 1 },
    { 22, 30, "door", to = "JO_BLACKTHORN_CENTER", at = 1 },
    { 9, 32, "door", to = "JO_BLACKTHORN_DELETERS_HOUSE", at = 1 },
    { 36, 9, "opening", to = "JO_ICE_PATH_1F", at = 2 },
    { 20, 1, "opening", to = "JO_DRAGONS_DEN_1F", at = 1 },
  },
  people = {
    { "OBJ_EVENT_GFX_POKE_MANIAC", 19, 12, "down", name = "fan", talk = {
      { "ifIs", "DRAGONS", 0, yes = {
        { "say", "CLAIR, the LEADER of our GYM, is in.\\p"
          .. "But don't get your hopes up. No common\nTRAINER can beat her." },
      }, no = {
        { "say", "You beat CLAIR? Really?\\p"
          .. "The only one I'd ever heard of who\ndid that is LANCE!" },
      } },
    } },
    guard(20, 2, "guard", "DEN_OPEN", "No. Only the TRAINERS who are chosen\nmay train in here.\\pPlease leave."),
    guard(21, 2, "guardAside", "DEN_GUARD_ASIDE_OFF",
      "If CLAIR lets you, so does her\ngrandfather, our MASTER.\\pYou may go in."),
    { "OBJ_EVENT_GFX_BLACK_BELT", 24, 32, "down", name = "listener", talk = {
      { "ifIs", "RADIO", 5, yes = {
        { "say", "Aaah! Voices in my head!\\p…Oh. It's only my radio." },
      }, no = {
        { "say", "Is my radio broken? Lately all I get\nis an odd signal." },
      } },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 9, 26, "up", name = "forgetful", talk = {
      { "say", "Are you going to make your POKéMON\nforget a move? He lives down there." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 13, 15, "down", name = "kid", restless = true, talk = {
      { "ifSet", "CHAMPION", yes = {
        { "ifSet", "SILVER_ANSWERED", yes = {
          { "say", "The boy with the red hair is nice to\nhis POKéMON. He just won't admit it!" },
        }, no = {
          { "say", "A boy with red hair went into the\nDRAGON'S DEN and trains by the shrine\\lall day.\\p"
            .. "He asked me if I knew the CHAMPION!" },
        } },
      }, no = {
        { "say", "All the masters of dragons were born\nin BLACKTHORN. Like me!" },
      } },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 22, 21, "down", name = "santos", talk = SANTOS },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 35, 20, "down", name = "greeter", talk = {
      { "say", "Wow! You came through the ICE PATH?\nThen you must be really good!" },
    } },
    { "OBJ_EVENT_GFX_HIKER", 11, 35, "up", name = "hiker", talk = {
      { "say", "ROUTE 45 goes down from here. There\nare many ways, and all go down.\\p"
        .. "Coming back up is another story. Ask\nmy knees!" },
    } },
  },
  signs = {
    plate(17, 13, "BLACKTHORN CITY POKéMON GYM\nLEADER: CLAIR\\pEven dragons lower their heads to her"),
    plate(21, 3, "The DRAGON'S DEN is ahead"),
    plate(5, 26, "TIPS FOR TRAINERS\\pA POKéMON that holds a LUM BERRY gets\nwell by itself, whatever it has."),
    plate(34, 25, "BLACKTHORN CITY\nA quiet place in the mountains"),
    plate(7, 32, "MOVE DELETER'S HOUSE"),
  },
  scenes = {},
}
