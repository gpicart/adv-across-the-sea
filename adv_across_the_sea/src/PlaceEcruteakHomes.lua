-- Three homes of Ecruteak City that are closed in Crystal: that of two friends
-- who walk by day and by night, the workshop where the KIMONO GIRLS are
-- dressed, and a house where there is always tea.
local TOWN = "JO_ECRUTEAK_CITY"
local INSIDE = 8

-- What the room is comes in `room`: its size, its mats and the cell of its door.
local function home(id, at, room, things, people, signs)
  return { id = id, mapType = INSIDE, song = "MUS_RG_LAVENDER", things = things, people = people, signs = signs,
    room = { walls = "oldRed", width = room.width, height = 8, mats = room.mats },
    doors = { { room.door, 7, "down", to = TOWN, at = at } } }
end

-- As fond as an EEVEE has to be to become one of these two.
local FOND, FRIENDLY = 220, 120
local WALKER = {
  { "say", "My friend walks in the morning with\nESPEON, and I at night with UMBREON.\\p"
    .. "Both were an EEVEE. It wasn't a STONE\nthat changed them. It was the walks!" },
  { "ifFond", FOND, yes = {
    { "say", "And yours… It never takes its eyes off\nyou! You must have walked a lot." },
  }, no = {
    { "ifFond", FRIENDLY, yes = {
      { "say", "The one that walks first with you is\nhappy. A little more, and you'll see." },
    }, no = {
      { "say", "The one that walks first with you is\nstill shy. Take it along, slowly." },
    } },
  } },
}

local DRESSMAKER = {
  { "say", "I sew for the KIMONO GIRLS. Each one\nasked for a different cloth.\\p"
    .. "Look at them well before you go to the\nTHEATER. A kimono tells who wears it." },
}

local LEAVES = {
  { "say", "We went to see the leaves fall, and\ncame back with a basketful.\\p"
    .. "Boiled, they give this red. No other\ntown has it." },
}

local HOSTESS = {
  { "ask", "Welcome! The tea is ready.\nWill you sit with us for a while?", yes = {
    { "rest" },
    { "say", "Your POKéMON had some, too. How well\nyou all look now!" },
  }, no = {
    { "say", "Another time, then. The water is\nalways hot here." },
  } },
}

local function robe(x, words) return { { x, 1, words }, { x + 1, 1, words } } end

-- In the order in which the sisters stand on their stage.
local function robes()
  local out = {}
  for i, words in ipairs({
    "NAOKO's kimono. Flames climb up from\nits hem.",
    "SAYO's kimono. The sun comes up over\na sea of clouds.",
    "ZUKI's kimono. A ring of gold shines\nin the night.",
    "KUNI's kimono. Waves break along its\nhem.",
    "MIKI's kimono. Lightning falls all\naround it.",
  }) do
    for _, sign in ipairs(robe(i * 2, words)) do out[#out + 1] = sign end
  end
  out[#out + 1] = { 0, 1, "Rolls of cloth in every color of\nautumn." }
  out[#out + 1] = { 1, 1, "Rolls of cloth in every color of\nautumn." }
  return out
end

return {
  home("JO_ECRUTEAK_WALKERS_HOUSE", 13, { width = 10, mats = { 2, 3, 6, 3 }, door = 4 }, {
    { "strawHats", 0, 0 }, { "paperDoors", 2, 0 }, { "oldShelf", 6, 0 }, { "clayStove", 8, 0 }, { "dawnBed", 2, 4 },
    { "duskBed", 5, 4 }, { "paperLamp", 0, 6 }, { "smallPine", 9, 6 }, { "entrance", 3, 7 },
  }, {
    { "OBJ_EVENT_GFX_WOMAN_1", 8, 4, "left", name = "walker", talk = WALKER },
    { "espeon", 3, 4, "down", talk = { { "cry", "ESPEON" }, { "say", "ESPEON: Eeespi!" } } },
    { "umbreon", 6, 4, "down", talk = { { "cry", "UMBREON" }, { "say", "UMBREON: …\\pIt opened one eye." } } },
  }, { { 0, 1, "Two straw hats. One smells of sun, and\nthe other one of rain." },
    { 1, 1, "Two straw hats. One smells of sun, and\nthe other one of rain." } }),
  home("JO_ECRUTEAK_KIMONO_HOUSE", 14, { width = 14, mats = { 4, 3, 6, 3 }, door = 7 }, {
    { "clothRolls", 0, 0 }, { "flameKimono", 2, 0 }, { "dawnKimono", 4, 0 }, { "moonKimono", 6, 0 },
    { "waveKimono", 8, 0 }, { "sparkKimono", 10, 0 }, { "roundWindow", 12, 0 }, { "sewingTable", 5, 3 },
    { "dyeTubs", 0, 5 }, { "goldScreen", 11, 5 }, { "entrance", 6, 7 },
  }, {
    { "OBJ_EVENT_GFX_OLD_WOMAN", 5, 3, "right", name = "dressmaker", talk = DRESSMAKER },
    { "OBJ_EVENT_GFX_OLD_MAN_1", 3, 6, "left", name = "dyer", talk = LEAVES },
  }, robes()),
  home("JO_ECRUTEAK_TEA_HOUSE", 15, { width = 12, mats = { 1, 3, 10, 4 }, door = 6 }, {
    { "clayStove", 0, 0 }, { "waterTub", 2, 0 }, { "chinaCupboard", 3, 0 }, { "roundWindow", 5, 0 },
    { "alcove", 8, 0 }, { "hearth", 5, 2 }, { "guestCushion", 4, 3 }, { "hostCushion", 4, 4 },
    { "guestCushion", 7, 3 }, { "guestCushion", 7, 4 }, { "teaTray", 5, 5 }, { "smallPine", 0, 6 },
    { "paperLamp", 11, 6 }, { "entrance", 5, 7 },
  }, {
    { "kimono", 4, 4, "right", name = "hostess", talk = HOSTESS },
    { "OBJ_EVENT_GFX_OLD_MAN_2", 7, 3, "left", name = "guest", talk = {
      { "say", "I came in for one cup.\\pThat was in spring." },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 7, 4, "left", name = "girl", talk = {
      { "say", "It's bitter! But then you eat the\nsweet, and it isn't anymore." },
    } },
  }, { { 5, 5, "A bowl of green tea, a whisk and three\nsweets." },
    { 6, 5, "A bowl of green tea, a whisk and three\nsweets." } }),
}
