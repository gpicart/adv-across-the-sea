-- The insides of Ecruteak City, but the GYM and BURNED TOWER.
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local TOWN = "JO_ECRUTEAK_CITY"
local INSIDE = 8

local HISTORY = {
  { "ask", "“Things that happened in ECRUTEAK”.\nRead it?", yes = {
    { "say", "“There were two towers, and on each a\ngreat bird used to rest.\\p"
      .. "One of them burned down, and neither\nbird has been seen since.”" },
    { "ask", "Go on reading?", yes = {
      { "say", "“Three POKéMON used to run around the\ntown. They were born of water, of\\l"
        .. "lightning and of fire.\\p"
        .. "But there was too much strength in\nthem, and they went away with the\\lwind.”" },
    } },
  } },
}

-- The one who asks if there is treasure in an adventure.
local SEEKER = {
  { "ifSet", "ITEMFINDER_GIVEN", yes = {
    { "say", "It tells you that something is near,\nbut not exactly where.\\p"
      .. "I heard there's something in the\nBURNED TOWER…" },
  }, no = {
    { "ask", "You go on adventures with your\nPOKéMON, don't you?\\p"
      .. "And what's an adventure without\ntreasure? Am I right?", yes = {
      { "say", "Ha! You understand life. Then this is\nfor you." },
      { "item", "ITEM_ITEMFINDER" },
      { "set", "ITEMFINDER_GIVEN" },
      { "say", "There are many things on the ground\nthat nobody sees. Look for them!" },
    }, no = {
      { "say", "Oh… Well. To each their own." },
    } },
  } },
}

local function home(id, at, mats, things, people, signs)
  return { id = id, mapType = INSIDE, song = "MUS_RG_LAVENDER", things = things, people = people, signs = signs,
    room = { walls = "oldRed", width = 10, height = 8, mats = mats },
    doors = { { 4, 7, "down", to = TOWN, at = at } } }
end

local BELL = "A bell as old as the towers. There's\nnot a speck of dust on it."
local TOWER = "A small TIN TOWER, with each of its\nnine roofs."

-- One of the sages who keep the way to the tower, by the BADGE that opens it.
local GUARD = {
  { "ifSet", "FOG_BADGE", yes = {
    { "say", "You carry the BADGE of this city, so\nthe way is yours.\\p"
      .. "Beyond this hall the leaves are always\nred. Go and see the TIN TOWER." },
    { "walk", "guard", "up" },
    { "sound", "SE_EXIT" },
    { "leave", "guard" },
    { "set", "SAGE_ASIDE" },
  }, no = {
    { "say", "Beyond is the TIN TOWER. Nobody goes\nin without the BADGE of this city.\\p"
      .. "I'm sorry, but you have to go back." },
  } },
}

-- He goes home once somebody takes the EEVEE.
local BILL = {
  { "ask", "Hi! I'm BILL. And you are…?\n{PLAYER}! You come at a good time.\\p"
    .. "I've just finished with the machine\nthat links POKéMON of all regions.\\p"
    .. "While I tried it, an EEVEE came out,\nand nobody has asked for it back.\\p"
    .. "I'm hardly ever outdoors, and it\nwants to run. Will you take it?", yes = {
    { "mon", "EEVEE", 20, yes = {
      { "got", "{PLAYER} received EEVEE!" },
      { "say", "It can evolve in more ways than any\nother. I can't wait to see yours!\\p"
        .. "Now I'm going home to GOLDENROD. My\nfamily is waiting. See you!" },
      { "ifFacing", "up", yes = { { "walk", "bill", "left", "down", "down", "left", "left", "down" } },
        no = { { "walk", "bill", "down", "down", "left", "left", "left", "down" } } },
      { "sound", "SE_EXIT" },
      { "leave", "bill" },
      { "set", "BILL_AWAY" },
    }, no = {
      { "say", "Oh, you've no room for it, not even\nin the PC. I'll wait here with it." },
    } },
  }, no = {
    { "say", "No? I'll stay a while, then, in case\nyou think again." },
  } },
}

return {
  TownInsides.center("JO_ECRUTEAK_CENTER", TOWN, 1, 6, {
    { "OBJ_EVENT_GFX_BILL", 10, 5, "left", name = "bill", hidden = "BILL_AWAY", talk = BILL },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 4, 7, "right", name = "watcher", talk = {
      { "say", "The KIMONO GIRLS dance beautifully.\\p"
        .. "And they battle just as they dance.\nBe careful!" },
    } },
    { "OBJ_EVENT_GFX_LASS", 13, 7, "left", talk = {
      { "say", "MORTY, the LEADER, is soooo cool!\nAnd his POKéMON give me the shivers." },
    } },
  }),
  TownInsides.mart("JO_ECRUTEAK_MART", TOWN, 2, { { "shop", "ecruteak" } }, {
    { "OBJ_EVENT_GFX_GYM_GUY", 9, 5, "left", name = "shopper", restless = true, talk = {
      { "say", "A REVIVE wakes up a POKéMON that has\nfainted. Never go without one!" },
    } },
    { "OBJ_EVENT_GFX_WOMAN_2", 9, 3, "up", talk = {
      { "say", "My EEVEE became an ESPEON. I walked\nwith it every morning.\\p"
        .. "My friend's turned into an UMBREON.\nThose two go out at night." },
    } },
  }),
  home("JO_ECRUTEAK_OLD_HOUSE", 7, { 1, 3, 6, 3 }, {
    { "stairChest", 0, 0 }, { "roundWindow", 4, 0 }, { "towerScroll", 6, 0 }, { "alcove", 7, 0 }, { "hearth", 3, 2 },
    { "goldScreen", 7, 5 }, { "smallPine", 0, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_OLD_MAN_1", 2, 4, "right", talk = {
      { "say", "It happened when I was young. The sky\nturned black all of a sudden.\\p"
        .. "It was a POKéMON! It flew so low that\nit covered the sun.\\p"
        .. "It looked like a bird, and like a\ndragon, too." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 5, 4, "left", talk = {
      { "say", "Can a POKéMON be that big? Then it\nmust be very strong!" },
    } },
  }, { { 6, 1, "Two towers under the moon.\nOn each one, a great bird." } }),
  home("JO_ECRUTEAK_SEEKERS_HOUSE", 8, { 3, 4, 6, 3 }, {
    { "oldBooks", 0, 0 }, { "oldMap", 3, 0 }, { "roundWindow", 5, 0 }, { "stairChest", 7, 0 }, { "letterTable", 4, 4 },
    { "smallPine", 0, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 3, 3, "down", name = "seeker", talk = SEEKER },
  }, { { 0, 1, HISTORY }, { 1, 1, HISTORY },
    { 3, 1, "A map of JOHTO full of crosses.\nMost of them are crossed out." } }),
  {
    id = "JO_SAGES_HALL",
    mapType = INSIDE,
    song = "MUS_RG_POKE_TOWER",
    room = { walls = "sages", width = 15, height = 14 },
    things = {
      { "sagesBell", 1, 2 }, { "sagesTower", 12, 1 }, { "sagesLamp", 5, 3 }, { "sagesLamp", 9, 3 },
      { "sagesMaple", 1, 11 }, { "sagesMaple", 13, 11 }, { "entrance", 6, 13 }, { "windLeaves", 5, 1 },
    },
    doors = { { 7, 13, "down", to = TOWN, at = 6 },
      { 7, 2, "opening", to = TOWN, at = 11 } },
    people = {
      { "sage", 7, 3, "down", name = "guard", hidden = "SAGE_ASIDE", talk = GUARD },
      { "sage", 11, 7, "left", name = "wise", talk = {
        { "say", "The tower behind this hall has nine\nroofs, and soothes whoever sees it.\\p"
          .. "When the other one burned, both birds\nleft. One day they'll come back." },
      } },
      { "sage", 3, 9, "right", name = "young", talk = {
        { "ifSet", "BEASTS_GONE", yes = {
          { "say", "RAIKOU, ENTEI and SUICUNE are awake!\nIs the legend coming true?" },
        }, no = {
          { "say", "We train at the BURNED TOWER, too.\\p"
            .. "They say something is asleep under\nit. We've never heard a thing." },
        } },
      } },
    },
    signs = { { 4, 2, "“What burns, lights the way.”" }, { 10, 2, "“The bell rings for the pure.”" },
      { 1, 4, BELL }, { 2, 4, BELL }, { 12, 4, TOWER }, { 13, 4, TOWER } },
  },
}
