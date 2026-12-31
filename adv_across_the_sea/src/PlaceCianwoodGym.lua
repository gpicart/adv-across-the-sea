-- The GYM of Cianwood City: a dojo in the rock (src/DojoFloor.lua), the
-- boulders to push with STRENGTH, and CHUCK under his waterfall.
local folder = (...):gsub("[^.]+$", "")
local DojoFloor = require(folder .. "DojoFloor")
local HoleFloor = require(folder .. "HoleFloor")
local RadioNews = require(folder .. "RadioNews")
local RoomLetters = require(folder .. "RoomLetters")
local TOP = DojoFloor.TOP -- the first row below the waterfall
local ROWS = {
  "        |........|",
  "        |........|",
  "        |...==...|",
  "        |........|",
  "        ====..====",
  "        |.B...B..|",
  "        |.B...B..|",
  "        ==......==",
  "        |........|",
  "        BBBB..BBBB",
  "        |........|",
  "        |........|",
  "        ====..====",
  "        |........|",
  "        |..S..S..|",
  "        ==......==",
  "        ..==..==..",
}
local BOULDERS = { { 13, TOP }, { 11, TOP + 6 }, { 12, TOP + 6 }, { 13, TOP + 6 } }

local GIVES = {
  { "say", "CHUCK: And here, take this one, too!" },
  { "item", "ITEM_TM01" },
  { "set", "CHUCK_TM" },
  { "say", "CHUCK: It's FOCUS PUNCH! It needs a\nmoment of calm…\\p"
    .. "…but when it lands, WAHAHA!\nNothing is left standing!" },
}

-- He pulls the boulder at his side loose and throws it: src/BoulderShow.lua.
local SHOW = {
  { "say", "WAHAHA! So you made it this far!\\p"
    .. "I'm tough, I warn you. My POKéMON\nbreak rocks with their bare hands!\\pNow watch this!" },
  { "walk", "chuck", "look right" },
  { "say", "Hnnnng…" },
  { "watch", "boulderPulled", "chuck", "boulder1" },
  { "say", "RAAAAAH!" },
  { "watch", "boulderThrown", "chuck", "boulder1" },
  { "leave", "boulder1" },
  { "faces" },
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
  room = { open = HoleFloor.COLOR, width = 26, height = 27 },
  things = RoomLetters.of(ROWS, TOP, "logs", {
    { "rockDojo", 0, 0 }, { "dojoFall", 0, 0 }, { "gymMat", 12, 25 },
  }),
  doors = {
    { 12, 25, "down", to = "JO_CIANWOOD_CITY", at = 2 },
    { 13, 25, "down", to = "JO_CIANWOOD_CITY", at = 2, aside = true },
  },
  people = {
    { "chuck", 12, 9, "down", trainer = "chuck", before = SHOW, won = WON, talk = {
      { "ifSet", "CHUCK_TM", yes = {
        { "say", "CHUCK: WAHAHA! That was a good battle!\\p"
          .. "But a loss is a loss. From now on I\ntrain day and night!" },
      }, no = GIVES },
    } },
    belt("yoshi", 10, 20, "right", 3, "You and your POKéMON are close, too.\nIt shows!"),
    belt("lao", 15, 20, "left", 3, "FIGHTING POKéMON have one fear:\nthe PSYCHIC ones."),
    belt("nob", 11, 17, "right", 3, "…\\p…\\pHe has nothing to say."),
    belt("lung", 13, 13, "left", 1, "My POKéMON lost… And my pride is\nbroken in a thousand pieces…"),
  },
  signs = {
    { 9, 8, "“A calm mind, and a hard fist.”" }, { 16, 8, "“Wash your doubts away.”" },
    { 11, 23, "CIANWOOD CITY POKéMON GYM\nLEADER: CHUCK" }, { 14, 23, "CIANWOOD CITY POKéMON GYM\nLEADER: CHUCK" },
  },
}
for i, at in ipairs(BOULDERS) do
  gym.people[#gym.people + 1] = { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", at[1], at[2], "down", name = "boulder" .. i }
end

return gym
