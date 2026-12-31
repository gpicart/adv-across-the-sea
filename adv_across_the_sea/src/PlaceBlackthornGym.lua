-- The GYM of Blackthorn City (src/CraterFloor.lua): a crater between the door
-- and CLAIR.  On the floor above there are boulders to push down its holes, and
-- each of the three is then a step to cross.
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")
local ONE, TWO = "JO_BLACKTHORN_GYM_1F", "JO_BLACKTHORN_GYM_2F"

local WON = {
  { "say", "CLAIR: No. I won't admit this.\\p"
    .. "I may have lost, but you still aren't\nready for the POKéMON LEAGUE.\\p"
    .. "…I know. Take the test of those who\nuse dragons.\\p"
    .. "Behind this GYM is the DRAGON'S DEN,\nand in the middle of it a shrine.\\p"
    .. "Go there. If you show that you've left\nyour lazy ideas behind…\\p"
    .. "…then I'll see you as a TRAINER worthy\nof a BADGE!" },
  { "var", "DRAGONS", 1 },
  { "set", "DEN_OPEN" },
  { "clear", "DEN_GUARD_ASIDE_OFF" },
}

local CLAIR = {
  { "ifIs", "DRAGONS", 1, yes = {
    { "say", "CLAIR: What's the matter? Is it too\nmuch for you?" },
  }, no = {
    { "say", "CLAIR: What are you waiting for?\nThe POKéMON LEAGUE is ahead of you!\\p"
      .. "Go back to NEW BARK TOWN. The way is\nto the east of it, over the sea.\\p"
      .. "And don't you dare lose there! I'd\nfeel even worse about losing to you.\\p"
      .. "Give it all you've got." },
  } },
}

local function clan(who, name, x, y, facing, sight, says)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, talk = { { "say", says } } }
end

local PLATE = "BLACKTHORN CITY POKéMON GYM\nLEADER: CLAIR"

local function boulder(x, y, number)
  return { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", x, y, "down", name = "boulder" .. number,
    hidden = "GYM_BOULDER_" .. number }
end

return {
  {
    id = ONE,
    mapType = 8, -- an inside
    song = "MUS_RG_GYM",
    room = { open = HoleFloor.COLOR, width = 26, height = 20 },
    things = {
      { "craterBelow", 0, 0 }, { "dragonStatue", 12, 2 }, { "dragonStatue", 14, 2 }, { "dragonStatue", 11, 15 },
      { "dragonStatue", 14, 15 }, { "craterLadderUp", 9, 7 }, { "craterLadderUp", 15, 9 }, { "gymMat", 12, 18 },
    },
    gates = {
      { "GYM_STEP_1", "craterSteps", 16, 3 }, { "GYM_STEP_2", "craterSteps", 10, 5 },
      { "GYM_STEP_3", "craterSteps", 16, 7 },
    },
    doors = {
      { 12, 18, "down", to = "JO_BLACKTHORN_CITY", at = 1 },
      { 13, 18, "down", to = "JO_BLACKTHORN_CITY", at = 1, aside = true },
      { 9, 8, "ladder", to = TWO, at = 1 },
      { 15, 10, "ladder", to = TWO, at = 2 },
      -- Where who falls from above lands.
      { 10, 7, "landing", to = TWO, at = 3 },
      { 15, 8, "landing", to = TWO, at = 4 },
      { 15, 7, "landing", to = TWO, at = 5 },
    },
    people = {
      { "clair", 13, 4, "down", hidden = "CLAIR_OFF_GYM", trainer = "clair", won = WON, talk = CLAIR },
      clan("OBJ_EVENT_GFX_COOLTRAINER_M", "mike", 14, 7, "down", 1,
        "Did I say that my chances of losing\nwere under one percent? How odd."),
      clan("OBJ_EVENT_GFX_COOLTRAINER_M", "paul", 9, 15, "down", 3,
        "LANCE told you that he wants to see\nyou again? That can't be!"),
      clan("OBJ_EVENT_GFX_COOLTRAINER_F", "lola", 17, 3, "down", 1,
        "Dragons are weak against the moves of\ndragons. That goes for both sides."),
      { "OBJ_EVENT_GFX_GYM_GUY", 15, 16, "down", name = "guide", talk = {
        { "ifIs", "DRAGONS", 0, yes = {
          { "say", "It's been a long road, but here we\nare. Count on me!\\p"
            .. "CLAIR uses DRAGONS, the POKéMON of the\nold tales. Few things hurt them.\\p"
            .. "But they can't stand the cold.\nICE is what you need!" },
        }, no = {
          { "say", "You beat CLAIR! You were great!\\p"
            .. "Only the POKéMON LEAGUE is left now.\nYou're on your way to being CHAMPION!" },
        } },
      } },
    },
    signs = { { 11, 16, PLATE }, { 14, 16, PLATE } },
  },
  {
    id = TWO,
    mapType = 8,
    song = "MUS_RG_GYM",
    room = { open = HoleFloor.COLOR, width = 26, height = 21 },
    things = {
      { "craterAbove", 0, 0 }, { "craterLadderDown", 9, 9 }, { "craterLadderDown", 15, 11 },
    },
    doors = {
      { 9, 9, "ladder", to = ONE, at = 3 },
      { 15, 11, "ladder", to = ONE, at = 4 },
      { 10, 7, "hole", to = ONE, at = 5, falls = "GYM_STEP_2" },
      { 16, 9, "hole", to = ONE, at = 6, falls = "GYM_STEP_3" },
      { 16, 5, "hole", to = ONE, at = 7, falls = "GYM_STEP_1" },
    },
    people = {
      clan("OBJ_EVENT_GFX_COOLTRAINER_M", "cody", 12, 3, "right", 1,
        "In our clan nobody uses dragons until\nthe MASTER says so."),
      clan("OBJ_EVENT_GFX_COOLTRAINER_F", "fran", 12, 13, "left", 1,
        "Oh, no… CLAIR is going to be so angry\nwith me…"),
      boulder(16, 4, 1), boulder(10, 5, 2), boulder(14, 18, 3),
      boulder(11, 5, 4), boulder(14, 3, 5), boulder(16, 16, 6),
    },
    signs = {},
  },
}
