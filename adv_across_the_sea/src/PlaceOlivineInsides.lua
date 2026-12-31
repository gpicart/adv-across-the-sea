-- The insides of Olivine City, but the GYM and the lighthouse.
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local JohtoTrades = require((...):gsub("[^.]+$", "") .. "JohtoTrades")
local TOWN = "JO_OLIVINE_CITY"
local INSIDE = 8

local function home(id, at, mats, things, people, signs)
  return { id = id, mapType = INSIDE, song = "MUS_RG_VERMILLION", things = things, people = people, signs = signs,
    room = { walls = "oldSea", width = 10, height = 8, mats = mats },
    doors = { { 4, 7, "down", to = TOWN, at = at } } }
end

local ROD = {
  { "ifSet", "GOOD_ROD_GIVEN", yes = {
    { "say", "Well? Have you got a big one yet?" },
  }, no = {
    { "ask", "OLIVINE is on the sea, and where\nthere's sea, there are fish!\\p"
      .. "I've been at it for thirty years. Do\nyou want to try it too?", yes = {
      { "say", "Ha ha! One more for the club!" },
      { "item", "ITEM_GOOD_ROD" },
      { "set", "GOOD_ROD_GIVEN" },
      { "say", "And not only the sea has fish. Look\nfor them wherever there's water." },
    }, no = {
      { "say", "Whaaat? You don't like fishing?\nI can't believe my ears!" },
    } },
  } },
}

local STRENGTH = {
  { "ifSet", "STRENGTH_GIVEN", yes = {
    { "say", "Out at sea you can only trust your\nown arms. Look at mine!" },
  }, no = {
    { "say", "Ha! Your POKéMON look like feathers\nto me.\\p"
      .. "Could they push a boulder aside? I\ndon't think so. Teach them this!" },
    { "item", "ITEM_HM04" },
    { "set", "STRENGTH_GIVEN" },
    { "say", "It's STRENGTH. With the PLAINBADGE you\ncan use it wherever you like." },
  } },
}

return {
  TownInsides.center("JO_OLIVINE_CENTER", TOWN, 1, 7, {
    { "OBJ_EVENT_GFX_FISHER", 10, 5, "left", name = "neighbor", talk = {
      { "say", "There's a SAILOR in the CAFE next\ndoor who gives things away.\\p"
        .. "He taught my POKéMON STRENGTH! It now\nmoves boulders like pillows." },
    } },
    { "OBJ_EVENT_GFX_WOMAN_2", 4, 7, "right", name = "traveler", talk = {
      { "say", "Across the sea, in CIANWOOD, a man\nkept bragging to me about his POKéMON.\\p"
        .. "He said nobody else has one like it." },
    } },
  }),
  TownInsides.mart("JO_OLIVINE_MART", TOWN, 2, { { "shop", "olivine" } }, {
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 6, 5, "right", name = "swimmer", talk = {
      { "say", "Do your POKéMON know the move to carry\nyou over the water?" },
    } },
    { "OBJ_EVENT_GFX_LASS", 9, 3, "up", name = "girlfriend", talk = {
      { "say", "My boyfriend lives overseas, and he\nsent me a BUTTERFREE with a letter!\\p"
        .. "Do you want to know what it says?\nLet's see…\\pNo! It's a secret!" },
    } },
  }),
  home("JO_OLIVINE_CAFE", 4, nil, {
    { "oldSink", 0, 0 }, { "clayStove", 2, 0 }, { "oldIcebox", 4, 0 }, { "paperWindow", 5, 0 },
    { "waveScroll", 7, 0 }, { "chinaCupboard", 8, 0 }, { "mealTable", 1, 4 }, { "lowTable", 6, 4 },
    { "doorstep", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_SAILOR", 5, 3, "down", name = "strong", talk = STRENGTH },
    { "OBJ_EVENT_GFX_CHEF", 1, 3, "right", name = "cook", talk = {
      { "say", "The OLIVINE CAFE's cooking is for\nSAILORS: big plates, and seconds!" },
    } },
    { "OBJ_EVENT_GFX_SAILOR", 9, 5, "left", name = "eater", talk = {
      { "say", "Whenever I'm in port I come here.\\p"
        .. "Everything they make gives me more\nstrength. I can't stop eating!" },
    } },
  }, {}),
  home("JO_OLIVINE_HEALED_HOUSE", 6, { 1, 4, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "paperWindow", 3, 0 }, { "oldTelevision", 6, 0 }, { "oldDrawers", 9, 0 },
    { "lowTable", 2, 4 }, { "smallPine", 0, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_BALDING_MAN", 7, 5, "left", name = "man", talk = {
      { "say", "My POKéMON was very ill once. No\nmedicine did anything for it.\\p"
        .. "It was a PHARMACIST who made one just\nfor it. In CIANWOOD, that was!" },
    } },
    { "OBJ_EVENT_GFX_PIKACHU", 8, 5, "left", name = "pikachu", talk = {
      { "cry", "PIKACHU" },
      { "say", "PIKACHU: Pika pi!" },
    } },
    { "OBJ_EVENT_GFX_SAILOR", 4, 3, "down", name = "tim", talk = JohtoTrades.steps("VOLTY", {
      offer = "TIM: Hi, I'm looking for a KRABBY.\\pIf you have one, would you trade it\nfor my VOLTORB?",
      no = "TIM: You don't have one either?\nThat's really disappointing…",
      wrong = "TIM: That's not a KRABBY. That's\nreally disappointing…",
      done = "TIM: Great! Thank you! I finally got\na KRABBY!",
      after = "TIM: Hi! The KRABBY you gave me is\ndoing great. And VOLTY?",
    }) },
  }, { { 0, 1, "Books about ships and knots." }, { 1, 1, "Books about ships and knots." } }),
  home("JO_OLIVINE_FAMILY_HOUSE", 5, { 2, 4, 6, 3 }, {
    { "oldSink", 0, 0 }, { "oldIcebox", 2, 0 }, { "paperWindow", 4, 0 }, { "chinaCupboard", 7, 0 },
    { "mealTable", 3, 4 }, { "smallPine", 9, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_MAN", 1, 4, "right", name = "father", talk = {
      { "say", "On the way to CIANWOOD there are four\nislands with nobody on them.\\p"
        .. "That's where we take the kids who\ndon't behave!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 8, 5, "left", name = "kid", restless = true, talk = {
      { "say", "Every time I do something wrong, Dad\ntells me about the islands…" },
    } },
  }, {}),
  home("JO_OLIVINE_FISHERS_HOUSE", 7, { 3, 3, 6, 3 }, {
    { "oldDrawers", 0, 0 }, { "oldShelf", 2, 0 }, { "roundWindow", 4, 0 }, { "fishPhoto", 6, 0 },
    { "oldTelevision", 8, 0 }, { "quiltTable", 4, 3 }, { "smallPine", 0, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_FISHER", 3, 4, "down", name = "fisher", talk = ROD },
  }, {}),
  {
    id = "JO_OLIVINE_PORT",
    mapType = INSIDE,
    song = "MUS_RG_VERMILLION",
    room = { walls = "laboratory", width = 15, height = 9 },
    things = {
      { "labWindow", 1, 0 }, { "labWindow", 3, 0 }, { "portDoor", 6, 0 }, { "labWindow", 11, 0 },
      { "labWindow", 13, 0 }, { "plant", 0, 2 }, { "plant", 14, 2 }, { "workbench", 1, 4 }, { "workbench", 11, 4 },
      { "mat", 6, 2 }, { "mat", 6, 8 },
    },
    doors = { { 7, 1, "door", to = TOWN, at = 9 } },
    people = {
      { "OBJ_EVENT_GFX_SAILOR", 7, 7, "up", name = "guard", talk = {
        { "say", "This way to the FAST SHIP! But not\ntoday.\\p"
          .. "She's in the dockyard. As soon as she\nsails again, all JOHTO will hear it." },
      } },
      { "OBJ_EVENT_GFX_SAILOR", 9, 7, "up", name = "mate", talk = {
        { "say", "I've been polishing the same rail for\na week. I miss the sea!" },
      } },
      { "OBJ_EVENT_GFX_OLD_MAN_1", 4, 6, "right", name = "gramps", talk = {
        { "say", "They say the ship flies over the\nwaves! I want to see KANTO once more." },
      } },
      { "OBJ_EVENT_GFX_LASS", 11, 6, "left", name = "waiting", talk = {
        { "say", "In KANTO there are lots of POKéMON\nthat I've never seen. I'd love to go!" },
      } },
    },
    buried = { { 14, 7, "ITEM_PROTEIN", hidden = "PORT_HIDDEN_PROTEIN" } },
    signs = { { 1, 1, "Outside, the sea shines." }, { 13, 1, "Outside, the sea shines." } },
  },
}
