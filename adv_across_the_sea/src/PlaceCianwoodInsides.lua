-- The insides of Cianwood City, but the GYM.
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local TOWN = "JO_CIANWOOD_CITY"
local INSIDE = 8

local function home(id, at, mats, things, people, signs)
  return { id = id, mapType = INSIDE, song = "MUS_RG_CINNABAR", things = things, people = people, signs = signs,
    room = { walls = "oldSea", width = 10, height = 8, mats = mats },
    doors = { { 4, 7, "down", to = TOWN, at = at } } }
end

-- He only gives his medicine to who has been asked for it.
local PHARMACIST = {
  { "ifIs", "AMPHY", 1, yes = { { "ifSet", "SECRETPOTION_GIVEN", no = {
    { "say", "Your POKéMON look well to me. But you\nlook worried…\\p"
      .. "The POKéMON of the LIGHTHOUSE is ill?\nThen this is what you need!" },
    { "item", "ITEM_SECRETPOTION" },
    { "set", "SECRETPOTION_GIVEN" },
    { "say", "My SECRETPOTION is very strong. I only\ngive it when nothing else will do.\\p"
      .. "Take it to her quickly!" },
  }, yes = {
    { "say", "What are you waiting for? Take the\nmedicine to the LIGHTHOUSE!" },
  } } }, no = {
    { "say", "We've made medicines here for five\nhundred years. What do you need?" },
    { "shop", "cianwood" },
  } },
}

-- His other one was taken by somebody with long red hair.
local MANIAC = {
  { "ifSet", "SHUCKLE_GIVEN", yes = { { "ifSet", "STORM_BADGE", yes = {
    { "say", "How's my SHUCKLE? …I see. It's grown\nfond of you.\\p"
      .. "Then keep it! But promise me you'll be\ngood to it." },
  }, no = {
    { "say", "How's my SHUCKLE? Look after it a bit\nlonger, please.\\pHe could still come back…" },
  } } }, no = {
    { "ask", "I… I'm still shaking!\\p"
      .. "A boy about your age came in, with\nlong hair and eyes like knives.\\p"
      .. "He scared me so much that I gave him\nmy best POKéMON!\\p"
      .. "I've one left. What if he comes back?\\p"
      .. "You look strong. Will you look after\nit for a while?", yes = {
      { "mon", "SHUCKLE", 15, yes = {
        { "set", "SHUCKLE_GIVEN" },
        { "got", "{PLAYER} received SHUCKLE!" },
        { "say", "What a relief! It likes to sleep in\nthe shade. Be good to it!" },
      }, no = {
        { "say", "But you've no room for another\nPOKéMON…" },
      } },
    }, no = {
      { "say", "Oh, no… What do I do if he comes\nback?" },
    } },
  } },
}

local SEER = {
  { "ask", "I see all, I know all…\\pShall I tell you what your POKéMON\nfeels?", yes = {
    { "say", "Hmmm… I look at the first one of\nthem…" },
    { "ifFond", 200, yes = {
      { "say", "It would follow you to the end of the\nworld, and that's no figure of speech!" },
    }, no = { { "ifFond", 100, yes = {
      { "say", "It trusts you. Little by little you\nare becoming friends." },
    }, no = {
      { "say", "It's still watching you from a\ndistance. Walk with it a while." },
    } } } },
  }, no = {
    { "say", "I saw that you would say that." },
  } },
}

local STUDIO = {
  { "ask", "What fine POKéMON you have there!\nA picture, to remember the day?", yes = {
    { "say", "Get close together… Closer…\nAnd smile!" },
    { "sound", "SE_PIN" },
    { "say", "…Click!\\pWonderful! It goes straight into my\nwindow. Come back when you're famous." },
  }, no = {
    { "say", "Oh, what a pity. It would have been a\nlovely one." },
  } },
}

return {
  TownInsides.center("JO_CIANWOOD_CENTER", TOWN, 1, 8, {
    { "OBJ_EVENT_GFX_LASS", 4, 7, "right", name = "visitor", talk = {
      { "say", "Have you met the man with the rare\nPOKéMON? He never stops talking of it." },
    } },
    { "OBJ_EVENT_GFX_GYM_GUY", 10, 5, "left", name = "guide", talk = {
      { "ifSet", "STORM_BADGE", yes = {
        { "say", "{PLAYER}! You won! I can see it in\nyour face!" },
      }, no = {
        { "say", "The people of the GYM frighten me, so\nI stay here. But listen:\\p"
          .. "CHUCK's are FIGHTING POKéMON. Use\nPSYCHIC ones, or ones that fly.\\p"
          .. "And the boulders? Push the middle one\nup, and go around it.\\p"
          .. "If you get stuck, go out and come\nback in." },
      } },
    } },
    { "OBJ_EVENT_GFX_BOY", 13, 7, "left", name = "friend", talk = {
      { "say", "I'd love to show my POKéMON to a\nfriend in VIOLET. If it were nearer!" },
    } },
  }),
  home("JO_CIANWOOD_PHARMACY", 3, { 3, 2, 4, 2 }, {
    { "oldShelf", 0, 0 }, { "oldShelf", 1, 0 }, { "stairChest", 2, 0 }, { "paperWindow", 5, 0 },
    { "oldDrawers", 7, 0 }, { "oldShelf", 8, 0 }, { "oldShelf", 9, 0 }, { "smallPine", 9, 6 }, { "paperLamp", 0, 6 },
    { "medicineStand", 2, 3 }, { "doorstep", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_OLD_MAN_2", 4, 3, "down", name = "pharmacist", talk = PHARMACIST },
  }, {
    { 0, 1, "Jars with roots, powders and leaves.\nThe smell is terrible." },
    { 9, 1, "“500 years of recipes. Do not touch.”" },
  }),
  home("JO_MANIACS_HOUSE", 4, { 4, 3, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "oldMap", 3, 0 }, { "paperWindow", 6, 0 }, { "oldIcebox", 9, 0 }, { "gameTable", 5, 3 },
    { "smallPine", 0, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_POKE_MANIAC", 3, 4, "down", name = "maniac", talk = MANIAC },
  }, { { 3, 1, "A map with every place where he has\ncaught something rare." } }),
  home("JO_PHOTO_STUDIO", 5, { 4, 4, 6, 3 }, {
    { "fishPhoto", 1, 0 }, { "ridePhoto", 3, 0 }, { "fallPhoto", 5, 0 }, { "chinaCupboard", 8, 0 },
    { "letterTable", 5, 4 }, { "paperLamp", 0, 2 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_BALDING_MAN", 3, 3, "down", name = "photographer", talk = STUDIO },
  }, { { 1, 1, "A TRAINER with six MAGIKARP." }, { 3, 1, "A girl on a TAUROS." },
    { 5, 1, "CHUCK under the waterfall." } }),
  home("JO_CIANWOOD_TALES_HOUSE", 6, { 2, 3, 6, 3 }, {
    { "waterTub", 0, 0 }, { "clayStove", 1, 0 }, { "paperWindow", 4, 0 }, { "waveScroll", 7, 0 },
    { "oldBooks", 8, 0 }, { "mealTable", 3, 3 }, { "smallPine", 9, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_WOMAN_2", 3, 4, "right", name = "mother", talk = {
      { "say", "Did you come from OLIVINE? Then you\npassed four islands.\\p"
        .. "They say a creature of the sea hides\nin them." },
    } },
    { "OBJ_EVENT_GFX_LASS", 8, 5, "left", name = "daughter", talk = {
      { "say", "You can only see it with a SILVER\nWING. It smells like the creature!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 1, 6, "up", name = "boy", talk = {
      { "say", "And it makes the whirlpools! You need\na special move to get past them." },
    } },
  }, { { 8, 1, "Tales of sailors, and a few of them\nare true." } }),
  home("JO_SEERS_HOUSE", 7, { 2, 2, 6, 4 }, {
    { "oldBooks", 0, 0 }, { "eyesScroll", 4, 0 }, { "roundWindow", 6, 0 }, { "oldShelf", 9, 0 },
    { "paperLamp", 0, 6 }, { "paperLamp", 9, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_OLD_WOMAN", 4, 3, "down", name = "seer", talk = SEER },
  }, { { 4, 1, "The picture seems to follow you with\nits eyes." } }),
}
