-- The GYM of Cianwood City: a dojo, the boulders to push with STRENGTH, and
-- CHUCK under his waterfall.
local folder = (...):gsub("[^.]+$", "")
local RadioNews = require(folder .. "RadioNews")
local RoomLetters = require(folder .. "RoomLetters")
local TOP = 5 -- the first row below the waterfall
local ROWS = {
  "|........|",
  "|........|",
  "|...==...|",
  "|........|",
  "====..====",
  "|.B...B..|",
  "|.B...B..|",
  "==......==",
  "|........|",
  "BBBB..BBBB",
  "|........|",
  "|........|",
  "====..====",
  "|........|",
  "|..S..S..|",
  "==......==",
  "..==..==..",
}
local BOULDERS = { { 5, TOP }, { 3, TOP + 6 }, { 4, TOP + 6 }, { 5, TOP + 6 } }

local GIVES = {
  { "say", "CHUCK: And here, take this one, too!" },
  { "item", "ITEM_TM01" },
  { "set", "CHUCK_TM" },
  { "say", "CHUCK: It's FOCUS PUNCH! It needs a\nmoment of calm…\\p"
    .. "…but when it lands, WAHAHA!\nNothing is left standing!" },
}

local WON = {
  { "say", "CHUCK: WAHAHA! How about that! You're\nworthy of the STORMBADGE!" },
  { "got", "{PLAYER} received the\nSTORMBADGE!", "MUS_OBTAIN_BADGE" },
  { "set", "STORM_BADGE" },
  { "say", "CHUCK: With it, your POKéMON can use\nFLY when you're not in a battle." },
}
for _, step in ipairs(GIVES) do WON[#WON + 1] = step end
WON[#WON + 1] = RadioNews.after("CHUCK: Grrr! The RADIO TOWER of\nGOLDENROD CITY, in such hands?\\p"
  .. "Go, and knock them down one by one!")

local function belt(name, x, y, facing, sight, says)
  return { "OBJ_EVENT_GFX_BLACK_BELT", x, y, facing, name = name, trainer = name, sight = sight,
    talk = { { "say", says } } }
end

local gym = {
  id = "JO_CIANWOOD_GYM",
  mapType = 8, -- an inside
  song = "MUS_RG_GYM",
  room = { walls = "dojo", width = 10, height = 22 },
  things = RoomLetters.of(ROWS, TOP, "logs", {
    { "waterfall", 2, 0 }, { "scroll", 1, 0 }, { "scroll", 8, 0 }, { "gymMat", 4, 21 },
  }),
  doors = {
    { 4, 21, "down", to = "JO_CIANWOOD_CITY", at = 2 },
    { 5, 21, "down", to = "JO_CIANWOOD_CITY", at = 2, aside = true },
  },
  people = {
    { "chuck", 4, 5, "down", trainer = "chuck", won = WON, talk = {
      { "ifSet", "CHUCK_TM", yes = {
        { "say", "CHUCK: WAHAHA! That was a good battle!\\p"
          .. "But a loss is a loss. From now on I\ntrain day and night!" },
      }, no = GIVES },
    } },
    belt("yoshi", 2, 16, "right", 3, "You and your POKéMON are close, too.\nIt shows!"),
    belt("lao", 7, 16, "left", 3, "FIGHTING POKéMON have one fear:\nthe PSYCHIC ones."),
    belt("nob", 3, 13, "right", 3, "…\\p…\\pHe has nothing to say."),
    belt("lung", 5, 9, "left", 1, "My POKéMON lost… And my pride is\nbroken in a thousand pieces…"),
  },
  signs = {
    { 1, 1, "“A calm mind, and a hard fist.”" }, { 8, 1, "“Wash your doubts away.”" },
    { 3, 19, "CIANWOOD CITY POKéMON GYM\nLEADER: CHUCK" }, { 6, 19, "CIANWOOD CITY POKéMON GYM\nLEADER: CHUCK" },
  },
}
for i, at in ipairs(BOULDERS) do
  gym.people[#gym.people + 1] = { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", at[1], at[2], "down", name = "boulder" .. i }
end

return gym
