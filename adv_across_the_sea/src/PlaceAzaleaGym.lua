-- The GYM of Azalea Town: the top of a giant tree, with webs for bridges
-- (src/TreeFloor.lua), for BUG POKéMON.
local HoleFloor = require((...):gsub("[^.]+$", "") .. "HoleFloor")
local TOWN = "JO_AZALEA_TOWN"

local function out(x, aside) return { x, 17, "down", to = TOWN, at = 4, aside = aside } end

local GUIDE = {
  { "ifSet", "HIVE_BADGE", yes = {
    { "say", "Well done! Two young TRAINERS, and\nwhat a battle!\\p"
      .. "With people like you, I don't worry\nabout what's to come." },
  }, no = {
    { "say", "Hey! BUGSY is young, but nobody knows\nmore about BUG POKéMON.\\p"
      .. "Without my advice you'd have a hard\ntime. Let me see…\\p"
      .. "They don't like FIRE. And what flies\nhits them twice as hard!" },
  } },
}

-- U-TURN when there is a TM of it (src/BugsysMachine.lua), or SECRET POWER.
-- Whoever got this one before the other was there is given the other too.
local function giveUTurn(words)
  return {
    { "say", words },
    { "gift", yes = {
      { "set", "BUGSY_TM" },
      { "set", "BUGSY_U_TURN" },
      { "say", "BUGSY: It's U-TURN! The POKéMON hits,\nand comes back at once.\\p"
        .. "Another one goes in its place. That is\nhow BUGS win: nobody can catch them!" },
    } },
  }
end

local function giveSecretPower(words)
  return {
    { "say", words },
    { "item", "ITEM_TM43", yes = {
      { "set", "BUGSY_TM" },
      { "say", "BUGSY: It's SECRET POWER. It does\nsomething else in each place!\\p"
        .. "Grass, sand, water… I'm still taking\nnotes." },
    } },
  }
end

local PRIZE = "BUGSY: I'd like you to have this one\nas well. I've studied it a lot!"
local AGAIN = "BUGSY: Do you have room for it now?"
local BETTER = "BUGSY: {PLAYER}! My research goes on,\nand I have something new for you."

local LATER = { "call", "bugsysMachine", cases = { {
  { "ifSet", "BUGSY_U_TURN", no = {
    { "ifSet", "BUGSY_TM", yes = giveUTurn(BETTER), no = giveUTurn(AGAIN) },
  } },
} }, no = { { "ifSet", "BUGSY_TM", no = giveSecretPower(AGAIN) } } }

return {
  id = "JO_AZALEA_GYM",
  mapType = 8, -- an inside
  song = "MUS_RG_GYM",
  room = { open = HoleFloor.COLOR, width = 26, height = 19 },
  things = { { "treeTop", 0, 0 }, { "lowStatue", 11, 14 }, { "lowStatue", 14, 14 } },
  doors = { out(12), out(13, true) },
  people = {
    { "bugsy", 13, 9, "down", trainer = "bugsy", won = {
      { "say", "BUGSY: Wow! You really know your\nPOKéMON!\\p"
        .. "My research isn't finished, then.\nAll right, this BADGE is yours." },
      { "got", "{PLAYER} received the\nHIVEBADGE!", "MUS_OBTAIN_BADGE" },
      { "set", "HIVE_BADGE" },
      { "call", "bugsysMachine", cases = { giveUTurn(PRIZE) }, no = giveSecretPower(PRIZE) },
    }, talk = {
      LATER,
      { "say", "BUGSY: There is so much about BUG\nPOKéMON that nobody knows yet.\\p"
        .. "Choose the ones you like, and look at\nthem closely. That's all I do!" },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 13, 5, "left", name = "benny", trainer = "benny", sight = 3, talk = {
      { "say", "BUG POKéMON evolve early.\nSo they're strong before the others." },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 16, 10, "down", name = "al", trainer = "al", sight = 3, talk = {
      { "say", "They're the coolest there are, and\nnobody at school agrees." },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 12, 12, "down", name = "amy", trainer = "amymay", sight = 3, talk = {
      { "say", "AMY: You're really strong!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 13, 12, "down", name = "may", trainer = "amymay", sight = 3, talk = {
      { "say", "MAY: Our poor BUGS! They did all\nthey could." },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 8, 4, "down", name = "josh", trainer = "josh", sight = 3, talk = {
      { "say", "I should teach them better moves…" },
    } },
    { "OBJ_EVENT_GFX_GYM_GUY", 15, 15, "down", name = "guide", talk = GUIDE },
  },
  signs = {
    { 11, 15, "AZALEA TOWN POKéMON GYM\nLEADER: BUGSY" },
    { 14, 15, "AZALEA TOWN POKéMON GYM\nLEADER: BUGSY" },
  },
  scenes = {},
}
