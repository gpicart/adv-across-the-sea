-- The houses that stand across a road.  Inside they are those of the region
-- across the sea, with other people.
local folder = (...):gsub("[^.]+$", "")
local ContestLineUp = require(folder .. "ContestLineUp")
local ContestSteps = require(folder .. "ContestSteps")
local TollSteps = require(folder .. "TollSteps")

local GATE, INSIDE = "FR_ROUTE_2_VIRIDIAN_FOREST_SOUTH_ENTRANCE", 8

-- `south` and `north`: { map, which of its doors }.
local function gate(id, south, north, people)
  local function out(x, aside) return { x, 10, "down", to = south[1], at = south[2], aside = aside } end
  return { id = id, mapType = INSIDE, like = GATE, signs = {}, people = people,
    doors = { out(7), { 7, 1, "opening", to = north[1], at = north[2] }, out(6, true), out(8, true) } }
end

local parkDesk, parkDoor = ContestSteps.officers({ 1, 5, "right" }, { 3, 2, "down" }, 11, 48)
local roadDesk, roadDoor = ContestSteps.officers({ 6, 2, "down" }, { 1, 4, "right" }, 38, 19)

-- Those of a city's road, between two counters.  The officers stand behind them.
local function cityGate(id, south, north, people, scenes, arrives)
  return { id = id, scenes = scenes, arrives = arrives, mapType = INSIDE, like = "FR_ROUTE_5_SOUTH_ENTRANCE",
    signs = {}, people = people,
    doors = { { 4, 9, "down", to = south[1], at = south[2] }, { 4, 1, "opening", to = north[1], at = north[2] } } }
end

-- Without a map on one of its sides, that door is shut.
local function sideGate(id, west, east, people, scenes, arrives)
  local doors = {}
  if west then doors[1] = { 1, 5, "left", to = west[1], at = west[2] } end
  if east then doors[#doors + 1] = { 11, 5, "right", to = east[1], at = east[2] } end
  return { id = id, mapType = INSIDE, like = "FR_ROUTE_7_EAST_ENTRANCE", signs = {}, people = people,
    doors = doors, scenes = scenes, arrives = arrives }
end

-- The letter of this one, for a friend of his who is always asleep
-- (src/KenyaLetter.lua).  He writes it again for whoever is without it.
local LETTER = {
  { "ifSet", "KENYA_THANKED", yes = {
    { "say", "He was asleep, wasn't he? Ha!\nWhat did I tell you?" },
  }, no = { { "ifSet", "KENYA_READ", yes = {
    { "say", "You took it to him? Thank you, you're\nvery kind! This is for you." },
    { "item", "ITEM_HP_UP" },
    { "set", "KENYA_THANKED" },
  }, no = { { "ifSet", "KENYA_GIVEN", yes = {
    { "call", "kenyaLetter", cases = { {
      { "say", "My friend is on ROUTE 31. He's round,\nand he sleeps all day." },
    }, {
      { "set", "KENYA_LETTER" },
      { "say", "Hm? None of your POKéMON has my\nletter! Wait, I'll write it again." },
      { "got", "{STR_VAR_1} is holding\nthe letter!" },
      { "say", "My friend is on ROUTE 31. He's round,\nand he sleeps all day." },
    } }, no = {
      { "say", "Hm? None of your POKéMON has my\nletter! I can write it again…\\p"
        .. "But they all have something in their\nhands. Take it off one of them first." },
    } },
  }, no = {
    { "ask", "Excuse me! Would you do me a favor?\\p"
      .. "I have a letter for a friend on ROUTE\n31, and a SPEAROW that knows the way.\\p"
      .. "Will you take them with you?", yes = {
      { "call", "kenyaRoom", cases = { { { "mon", "SPEAROW", 10, yes = {
        { "call", "kenyaComes" },
        { "set", "KENYA_GIVEN" },
        { "set", "KENYA_LETTER" },
        { "got", "{PLAYER} received KENYA,\nthe SPEAROW with the letter!" },
        { "say", "You're a star! He's round, and he\nsleeps all day. You can't miss him.\\p"
          .. "And KENYA, keep it. It likes to\ntravel." },
      } } } }, no = {
        { "say", "But you've no room for another\nPOKéMON on your team…" },
      } },
    }, no = {
      { "say", "Oh… Well, never mind." },
    } },
  } } } } } },
}

return {
  cityGate("JO_ROUTE_35_GATE", { "JO_GOLDENROD_CITY", 13 }, { "JO_ROUTE_35", 1 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 1, 5, "right", name = "officer", talk = LETTER },
    { "OBJ_EVENT_GFX_WOMAN_2", 5, 3, "left", talk = {
      { "ifSet", "TREE_FELL", yes = {
        { "say", "So the tree was a POKéMON! I'll never\nlook at my garden the same way." },
      }, no = {
        { "say", "There's a strange tree on the road.\nIf you talk to it, it wiggles.\\p"
          .. "They say it went wild when somebody\nwatered it with a SQUIRTBOTTLE." },
      } },
    } },
    { "OBJ_EVENT_GFX_FISHER", 5, 7, "left", talk = {
      { "say", "There used to be 150 kinds of\nPOKéMON. PROF. OAK said so himself.\\p"
        .. "And how many are there now?" },
    } },
  }),
  cityGate("JO_ROUTE_46_GATE", { "JO_ROUTE_29", 1 }, { "JO_ROUTE_46", 1 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 1, 5, "right", name = "officer", talk = {
      { "say", "Nobody climbs up a ledge.\\p"
        .. "But jump down from one, and you'll\nsave yourself a walk." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 5, 5, "left", talk = {
      { "say", "The POKéMON past this house aren't the\nsame as here.\\p"
        .. "If you want them all, you have to look\neverywhere!" },
    } },
  }),
  cityGate("JO_NATIONAL_PARK_GATE", { "JO_ROUTE_35", 2 }, { "JO_NATIONAL_PARK", 1 }, {
    parkDesk,
    { "OBJ_EVENT_GFX_YOUNGSTER", 5, 6, "left", talk = {
      { "say", "The BUG-CATCHING CONTEST is held in\nthe park. Bring your best net!" },
    } },
    parkDoor,
  }, ContestSteps.scenes(11, 48), ContestSteps.ARRIVES),
  sideGate("JO_ROUTE_31_GATE", { "JO_VIOLET_CITY", 8 }, { "JO_ROUTE_31", 1 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 6, 2, "down", name = "officer", talk = {
      { "say", "Welcome to VIOLET CITY! SPROUT TOWER\nis the first thing to see.\\p"
        .. "The young TRAINERS go there before\nthey try the GYM." },
    } },
  }),
  sideGate("JO_ROUTE_36_GATE", { "JO_NATIONAL_PARK", 2 }, { "JO_ROUTE_36", 1 },
    { roadDesk, roadDoor, unpack(ContestLineUp.people()) },
    ContestSteps.judgesScenes(38, 19), ContestSteps.judgesArrive()),
  sideGate("JO_ROUTE_38_GATE", { "JO_ROUTE_38", 1 }, { "JO_ECRUTEAK_CITY", 9 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 6, 2, "down", name = "officer", talk = {
      { "say", "This way to ROUTE 38 and the MOOMOO\nFARM. After it comes OLIVINE CITY.\\p"
        .. "At night its LIGHTHOUSE could be seen\nfrom here. Not lately, though…" },
    } },
  }),
  sideGate("JO_ROUTE_42_GATE", { "JO_ECRUTEAK_CITY", 10 }, { "JO_ROUTE_42", 1 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 6, 2, "down", name = "officer", talk = {
      { "say", "This way to ROUTE 42 and MAHOGANY\nTOWN. There are ponds to cross!\\p"
        .. "MT. MORTAR is a maze. Someone went in\nto train, and that was years ago." },
    } },
  }),
  cityGate("JO_MAHOGANY_GATE", { "JO_MAHOGANY_TOWN", 5 }, { "JO_ROUTE_43", 6 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 1, 5, "right", name = "officer", talk = {
      { "say", "To the south, MAHOGANY TOWN. To the\nnorth, the LAKE OF RAGE.\\p"
        .. "You may have to pay to go on. Those\ntwo in black aren't with us!" },
    } },
  }),
  cityGate("JO_ROUTE_43_GATE", { "JO_ROUTE_43", 1 }, { "JO_ROUTE_43", 2 }, TollSteps.people(), TollSteps.scenes()),
  sideGate("JO_AZALEA_GATE", { "JO_ILEX_FOREST", 1 }, { "JO_AZALEA_TOWN", 7 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 6, 2, "down", talk = {
      { "say", "ILEX FOREST is big, so mind where\nyou're going. Don't get lost!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 9, 4, "left", talk = {
      { "say", "The forest has a guardian.\nIt's better to behave in there!" },
    } },
  }),
  cityGate("JO_RUINS_NORTH_GATE", { "JO_RUINS_OF_ALPH", 1 }, { "JO_ROUTE_36", 2 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 1, 5, "right", name = "officer", talk = {
      { "say", "This way to the RUINS OF ALPH! There's\na RESEARCH CENTER down there, too.\\p"
        .. "Look at everything, but don't take a\nstone home." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 5, 6, "left", talk = {
      { "say", "I pushed the pieces round for an hour,\nand it still had its wing on its foot." },
    } },
  }),
  sideGate("JO_RUINS_EAST_GATE", { "JO_RUINS_OF_ALPH", 3 }, { "JO_ROUTE_32", 3 }, {
    { "OBJ_EVENT_GFX_POLICEMAN", 6, 2, "down", name = "officer", talk = {
      { "say", "The RUINS OF ALPH are more than a\nthousand years old. Or two thousand!\\p"
        .. "Two of the chambers can't be reached\nfrom here. They say there's a cave…" },
    } },
  }),
  gate("JO_ROUTE_34_GATE", { "JO_ILEX_FOREST", 2 }, { "JO_ROUTE_34", 1 }, {
    { "OBJ_EVENT_GFX_WOMAN_1", 10, 5, "left", talk = {
      { "ifSet", "GREAT_BALLS_GIVEN", yes = {
        { "say", "Walk slowly and look well. They were\nthere before you came." },
      }, no = {
        { "say", "Oh, you're filling a POKéDEX? They\ndon't make it easy, do they?\\p"
          .. "These are better than the usual ones.\nTake them!" },
        { "item", "ITEM_GREAT_BALL", 3 },
        { "set", "GREAT_BALLS_GIVEN" },
      } },
    } },
    { "OBJ_EVENT_GFX_LASS", 4, 6, "right", talk = {
      { "say", "Did you see the SHRINE? It's for the\nforest's protector.\\p"
        .. "They say it watches from across time.\nI think it's a GRASS POKéMON." },
    } },
  }),
}
