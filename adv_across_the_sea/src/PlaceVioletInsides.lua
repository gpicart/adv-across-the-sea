-- The insides of Violet City, but the tower.
local folder = (...):gsub("[^.]+$", "")
local DeepFall = require(folder .. "DeepFall")
local HoleFloor = require(folder .. "HoleFloor")
local JohtoTrades = require(folder .. "JohtoTrades")
local SkyGym = require(folder .. "SkyGym")
local TownInsides = require(folder .. "TownInsides")
local TOWN = "JO_VIOLET_CITY"

-- Elm's aide, who comes when FALKNER has been beaten: the EGG has to be
-- carried by somebody.  He goes out by the door, round the player.
local OUT = { "sound", "SE_EXIT" }
local GOES = { { "walk", "aide", "down", "down", "down", "down", "right" }, OUT, { "leave", "aide" } }
local GOES_ROUND = { { "walk", "aide", "right", "down", "down", "down", "down" }, OUT, { "leave", "aide" } }
local BRINGS = {
  { "say", "{PLAYER}! I was looking for you.\nPROF. ELM sends me.\\p"
    .. "That EGG won't hatch in a drawer. It\nwants to be with other POKéMON!\\p"
    .. "And you're the only one we can ask.\nWould you carry it?" },
  { "egg", "TOGEPI", yes = {
    { "got", "{PLAYER} received the EGG!" },
    { "set", "AIDE_AWAY" },
    { "say", "Keep walking, and it will hatch. The\nprofessor wants to know what it is!" },
    { "ifFacing", "up", yes = GOES_ROUND, no = GOES },
  }, no = {
    { "say", "Oh, there's no room for it anywhere.\nI'll wait here while you make some." },
  } },
}
local aide = { { "ifSet", "AIDE_AWAY", yes = {
  { "say", "Is the EGG all right? Keep it with you\nand walk a lot!" },
}, no = BRINGS } }

local BOARD = {
  { "say", "The blackboard is full of notes about\nwhat can happen to a POKéMON." },
  { "ask", "Read about POISON and BURNS?", yes = {
    { "say", "POISON takes HP away, even on foot.\nAn ANTIDOTE cures it.\\p"
      .. "A BURN takes HP away too, and makes\nATTACK weaker. Use a BURN HEAL." },
  } },
  { "ask", "Read about SLEEP, ICE and\nPARALYSIS?", yes = {
    { "say", "Asleep or frozen, a POKéMON can't\nmove. AWAKENING, or ICE HEAL.\\p"
      .. "Paralysed it's slow, and sometimes\ndoesn't move. PARLYZ HEAL cures it." },
  } },
}

return {
  TownInsides.center("JO_VIOLET_CENTER", TOWN, 1, 2, {
    { "OBJ_EVENT_GFX_SCIENTIST", 6, 4, "down", name = "aide", hidden = "AIDE_AWAY", talk = aide },
    { "OBJ_EVENT_GFX_FAT_MAN", 10, 6, "right", talk = {
      { "say", "BILL made the system that keeps\nPOKéMON in the PC.\\p"
        .. "He comes from GOLDENROD, they say.\nAll the clever ones do." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 4, 7, "down", restless = true, talk = {
      { "say", "POKéMON are clever. Without the right\nBADGES they won't do what you say." },
    } },
  }),
  TownInsides.mart("JO_VIOLET_MART", TOWN, 2, { { "shop", "violet" } }, {
    { "OBJ_EVENT_GFX_OLD_WOMAN", 6, 5, "right", restless = true, talk = {
      { "say", "When you've just caught it, it may be\nweak. Give it time, and love!" },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 9, 3, "up", talk = {
      { "say", "A POKéMON can hold a POTION, but it\ndoesn't know how to use it.\\p"
        .. "A BERRY, on the other hand…" },
    } },
  }),
  {
    id = "JO_VIOLET_ACADEMY",
    mapType = 8, -- an inside
    like = "FR_VIRIDIAN_CITY_SCHOOL",
    doors = { { 4, 7, "down", to = TOWN, at = 4 }, { 3, 7, "down", to = TOWN, at = 4, aside = true },
      { 5, 7, "down", to = TOWN, at = 4, aside = true } },
    people = {
      { "OBJ_EVENT_GFX_BALDING_MAN", 3, 3, "down", name = "earl", hidden = "EARL_OUTSIDE", talk = {
        { "ask", "EARL, I am! Of POKéMON,\nshall I teach you?", yes = {
          { "say", "The first of your team, first into\nbattle goes. Its place change, and\\leasier it is!" },
          { "say", "And the one that comes out, though\nlittle it fights, EXP. gets.\\p"
            .. "So the weak one first put, and\nquickly another send. Strong it\\lwill be!" },
        }, no = {
          { "say", "Back you will come. All of them do!" },
        } },
      } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 4, 6, "up", talk = {
        { "say", "I write down all he says.\\pThen I read it backwards, and then I\nget it." },
      } },
      { "OBJ_EVENT_GFX_LASS", 5, 6, "up", talk = {
        { "say", "A POKéMON with a BERRY eats it by\nitself in the middle of a battle!" },
      } },
      { "OBJ_EVENT_GFX_GBA_KID", 8, 5, "down", talk = {
        { "say", "I swapped my best POKéMON with the\nboy who sits next to me.\\p"
          .. "And it was holding something! He\ndidn't know. I didn't tell him." },
      } },
    },
    signs = { { 4, 1, BOARD }, { 5, 1, BOARD } },
  },
  {
    id = "JO_VIOLET_NAMES_HOUSE",
    mapType = 8,
    song = "MUS_RG_CELADON",
    room = { walls = "old", width = 10, height = 8, mats = { 2, 3, 6, 3 } },
    things = {
      { "chinaCupboard", 0, 0 },
      { "paperWindow", 3, 0 },
      { "towerScroll", 6, 0 },
      { "clayStove", 7, 0 },
      { "waterTub", 9, 0 },
      { "lowTable", 3, 3 },
      { "smallPine", 0, 6 },
      { "paperLamp", 9, 6 },
      { "entrance", 3, 7 },
    },
    doors = { { 4, 7, "down", to = TOWN, at = 6 } },
    people = {
      { "OBJ_EVENT_GFX_OLD_MAN_2", 3, 3, "right", talk = {
        { "say", "My daughter calls her PIDGEY after\nwhat she likes to eat.\\p"
          .. "Better not to ask about the others." },
      } },
      { "OBJ_EVENT_GFX_LASS", 7, 4, "down", restless = true, talk = {
        { "say", "This is STRAWBERRY, my PIDGEY!\nAnd at home I have CUSTARD." },
      } },
      { "OBJ_EVENT_GFX_PIDGEY", 6, 5, "left", talk = {
        { "cry", "PIDGEY" },
        { "say", "STRAWBERRY: Pidgii!" },
      } },
    },
    signs = {
      { 0, 1, "Three bags of seeds.\nOn each there's a name of a fruit." },
      { 1, 1, "Three bags of seeds.\nOn each there's a name of a fruit." },
      { 6, 1, "SPROUT TOWER, painted by somebody who\nhad never seen it straight." },
    },
  },
  {
    id = "JO_VIOLET_TRADES_HOUSE",
    mapType = 8,
    song = "MUS_RG_CELADON",
    room = { walls = "old", width = 10, height = 8, mats = { 3, 4, 6, 3 } },
    things = {
      { "oldBooks", 0, 0 }, { "oldMap", 3, 0 }, { "roundWindow", 6, 0 }, { "waterTub", 9, 0 }, { "gameTable", 4, 4 },
      { "smallPine", 0, 6 }, { "entrance", 3, 7 },
    },
    doors = { { 4, 7, "down", to = TOWN, at = 7 } },
    people = {
      { "OBJ_EVENT_GFX_FISHER", 2, 3, "down", talk = {
        { "say", "A POKéMON from a trade grows quickly.\\p"
          .. "But without the BADGE for it, it may\nlook the other way when you talk." },
      } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 8, 5, "left", name = "kyle", talk = JohtoTrades.steps("ROCKY", {
        offer = "KYLE: I'm looking for a BELLSPROUT.\nHere everybody loves them.\\p"
          .. "I'd give my ONIX for one!\nShall we trade?",
        no = "KYLE: You don't want to trade? Aww…",
        wrong = "KYLE: Huh? That's no BELLSPROUT.\nWhat a pity…",
        done = "KYLE: Yay! A BELLSPROUT of my own!\nThanks! Be good to ROCKY.",
        after = "KYLE: Hi! How's my old ROCKY?\\pMy BELLSPROUT dances all day long.",
      }) },
    },
    signs = {
      { 0, 1, "“Trades and tears”.\nIt has been read many times." },
      { 1, 1, "“Trades and tears”.\nIt has been read many times." },
      { 3, 1, "A map of JOHTO. Somebody has marked\nwhere each friend lives." },
      { 4, 1, "A map of JOHTO. Somebody has marked\nwhere each friend lives." },
    },
  },
  {
    id = "JO_VIOLET_GYM",
    mapType = 8,
    song = "MUS_RG_GYM",
    room = { open = HoleFloor.COLOR, width = 23, height = 26 },
    things = { { "skyWalks", 0, 0 }, { "lowStatue", 9, 18 }, { "lowStatue", 13, 18 } },
    doors = { { 11, 21, "down", to = TOWN, at = 3 } },
    scenes = { DeepFall.scene(SkyGym.FLOOR, "JO_VIOLET_GYM", 11, 20) },
    people = {
      { "falkner", 11, 4, "down", trainer = "falkner", won = {
        { "say", "FALKNER: Father's beloved birds…\\p"
          .. "All right. Take this. It's the\nZEPHYRBADGE of the LEAGUE." },
        { "got", "{PLAYER} received the\nZEPHYRBADGE!", "MUS_OBTAIN_BADGE" },
        { "set", "ZEPHYR_BADGE" },
        { "clear", "AIDE_AWAY" },
        { "say", "FALKNER: And take this one with you." },
        { "item", "ITEM_TM40" },
        { "set", "FALKNER_TM" },
        { "say", "FALKNER: It's AERIAL ACE. No matter\nhow they hide, it never misses." },
      }, talk = {
        { "ifSet", "FALKNER_TM", no = {
          { "say", "FALKNER: Have you made some room?\nThen this is yours." },
          { "item", "ITEM_TM40" },
          { "set", "FALKNER_TM" },
        } },
        { "say", "FALKNER: There are GYMS in other\ncities. Try yourself there!\\p"
          .. "I'll train harder. One day I'll be\nthe greatest master of the birds!" },
      } },
      { "OBJ_EVENT_GFX_CAMPER", 8, 16, "right", name = "abe", trainer = "abe", sight = 3, talk = {
        { "say", "Losing to somebody who has just\nstarted… I have to train!" },
      } },
      { "OBJ_EVENT_GFX_CAMPER", 14, 10, "left", name = "rod", trainer = "rod", sight = 3, talk = {
        { "say", "FALKNER is the real thing!\nDon't think it's done with me." },
      } },
      { "OBJ_EVENT_GFX_GYM_GUY", 13, 20, "left", name = "guide", talk = {
        { "ifSet", "ZEPHYR_BADGE", yes = {
          { "say", "What a battle! Keep it up, and you'll\nbe the CHAMPION in no time.\\p"
            .. "By the way, a man with glasses is\nlooking for you at the CENTER." },
        }, no = {
          { "say", "Hey! I don't fight, but I give good\nadvice. Do you believe in yourself?\\p"
            .. "Then listen: GRASS is weak against\nthese birds. Don't forget it!\\p"
            .. "And they say that electricity makes\nthem come down in a hurry." },
        } },
      } },
    },
    signs = {
      { 9, 19, "VIOLET CITY POKéMON GYM\nLEADER: FALKNER" },
      { 13, 19, "VIOLET CITY POKéMON GYM\nLEADER: FALKNER" },
      { 11, 2, "“The wind has no master.”" },
    },
  },
}
