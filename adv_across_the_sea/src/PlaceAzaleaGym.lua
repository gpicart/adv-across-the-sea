-- The GYM of Azalea Town: a garden of hedges with a roof, for BUG
-- POKéMON.
local TOWN = "JO_AZALEA_TOWN"

local function out(x, aside) return { x, 19, "down", to = TOWN, at = 4, aside = aside } end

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

return {
  id = "JO_AZALEA_GYM",
  mapType = 8, -- an inside
  song = "MUS_RG_GYM",
  border = "t",
  grid = [[
    tttttttttttttttttt
    tttttttttttttttttt
    tttttttttttttttttt
    tttttttttttttttttt
    tttttttttttttttttt
    tttttttttttttttttt
    tttt,,,,,,,,,,tttt
    tttt,,,,,,,,,,tttt
    tttt,,HH,,HH,,tttt
    tttt,,H____H,,tttt
    tttt_H__bb__H_tttt
    tttt_H______H_tttt
    tttt,,H____H,,tttt
    tttt,,HH,,HH,,tttt
    tttt,,,,,,,,,,tttt
    tttt,,f,,,,f,,tttt
    tttttt______tttttt
    tttttt______tttttt
    ttttttH____Htttttt
    ttttttH____Htttttt
  ]],
  things = { { "gymSign", 7, 17 }, { "gymSign", 10, 17 } },
  doors = { out(8), out(9, true) },
  people = {
    { "bugsy", 9, 11, "down", trainer = "bugsy", won = {
      { "say", "BUGSY: Wow! You really know your\nPOKéMON!\\p"
        .. "My research isn't finished, then.\nAll right, this BADGE is yours." },
      { "got", "{PLAYER} received the\nHIVEBADGE!", "MUS_OBTAIN_BADGE" },
      { "set", "HIVE_BADGE" },
      { "say", "BUGSY: I'd like you to have this one\nas well. I've studied it a lot!" },
      { "item", "ITEM_TM43" },
      { "set", "BUGSY_TM" },
      { "say", "BUGSY: It's SECRET POWER. It does\nsomething else in each place!\\p"
        .. "Grass, sand, water… I'm still taking\nnotes." },
    }, talk = {
      { "ifSet", "BUGSY_TM", no = {
        { "say", "BUGSY: Do you have room for it now?" },
        { "item", "ITEM_TM43" },
        { "set", "BUGSY_TM" },
      } },
      { "say", "BUGSY: There is so much about BUG\nPOKéMON that nobody knows yet.\\p"
        .. "Choose the ones you like, and look at\nthem closely. That's all I do!" },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 9, 7, "left", name = "benny", trainer = "benny", sight = 3, talk = {
      { "say", "BUG POKéMON evolve early.\nSo they're strong before the others." },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 12, 12, "down", name = "al", trainer = "al", sight = 3, talk = {
      { "say", "They're the coolest there are, and\nnobody at school agrees." },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 8, 14, "down", name = "amy", trainer = "amymay", sight = 3, talk = {
      { "say", "AMY: You're really strong!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_GIRL", 9, 14, "down", name = "may", trainer = "amymay", sight = 3, talk = {
      { "say", "MAY: Our poor BUGS! They did all\nthey could." },
    } },
    { "OBJ_EVENT_GFX_BUG_CATCHER", 4, 6, "down", name = "josh", trainer = "josh", sight = 3, talk = {
      { "say", "I should teach them better moves…" },
    } },
    { "OBJ_EVENT_GFX_GYM_GUY", 11, 17, "down", name = "guide", talk = GUIDE },
  },
  signs = {
    { 7, 17, "AZALEA TOWN POKéMON GYM\nLEADER: BUGSY" },
    { 10, 17, "AZALEA TOWN POKéMON GYM\nLEADER: BUGSY" },
  },
  scenes = {},
}
