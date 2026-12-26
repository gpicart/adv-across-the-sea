-- The GYM of Blackthorn City (src/DragonFloor.lua): a lake of lava between the
-- door and CLAIR.  On the floor above there are boulders to push down its
-- holes, and each of the three is then a step to cross.
local ONE, TWO = "JO_BLACKTHORN_GYM_1F", "JO_BLACKTHORN_GYM_2F"
local TOP = 1 -- how many more rows of wall the second floor has than Crystal's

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
  return { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", x, y + TOP, "down", name = "boulder" .. number,
    hidden = "GYM_BOULDER_" .. number }
end

return {
  {
    id = ONE,
    mapType = 8, -- an inside
    song = "MUS_RG_GYM",
    room = { walls = "dojo", width = 10, height = 18 },
    things = {
      { "lavaRoom", 0, 0 }, { "dragonStatue", 4, 1 }, { "dragonStatue", 6, 1 }, { "dragonStatue", 3, 14 },
      { "dragonStatue", 6, 14 }, { "boxUp", 1, 7 }, { "boxUp", 7, 9 }, { "gymMat", 4, 17 },
    },
    gates = {
      { "GYM_STEP_1", "lavaSteps", 8, 2 }, { "GYM_STEP_2", "lavaSteps", 2, 4 }, { "GYM_STEP_3", "lavaSteps", 8, 6 },
    },
    doors = {
      { 4, 17, "down", to = "JO_BLACKTHORN_CITY", at = 1 },
      { 5, 17, "down", to = "JO_BLACKTHORN_CITY", at = 1, aside = true },
      { 1, 7, "ladder", to = TWO, at = 1 },
      { 7, 9, "ladder", to = TWO, at = 2 },
      -- Where who falls from above lands.
      { 2, 6, "landing", to = TWO, at = 3 },
      { 7, 7, "landing", to = TWO, at = 4 },
      { 7, 6, "landing", to = TWO, at = 5 },
    },
    people = {
      { "clair", 5, 3, "down", hidden = "CLAIR_OFF_GYM", trainer = "clair", won = WON, talk = CLAIR },
      clan("OBJ_EVENT_GFX_COOLTRAINER_M", "mike", 6, 6, "down", 3,
        "Did I say that my chances of losing\nwere under one percent? How odd."),
      clan("OBJ_EVENT_GFX_COOLTRAINER_M", "paul", 1, 14, "down", 3,
        "LANCE told you that he wants to see\nyou again? That can't be!"),
      clan("OBJ_EVENT_GFX_COOLTRAINER_F", "lola", 9, 2, "down", 1,
        "Dragons are weak against the moves of\ndragons. That goes for both sides."),
      { "OBJ_EVENT_GFX_GYM_GUY", 7, 15, "down", name = "guide", talk = {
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
    signs = { { 3, 15, PLATE }, { 6, 15, PLATE } },
  },
  {
    id = TWO,
    mapType = 8,
    song = "MUS_RG_GYM",
    room = { walls = "dojo", width = 10, height = 18 + TOP },
    things = {
      { "blocksRoom", 0, 0 }, { "boxDown", 1, 7 + TOP }, { "boxDown", 7, 9 + TOP }, { "stoneHole", 2, 5 + TOP },
      { "stoneHole", 8, 7 + TOP }, { "stoneHole", 8, 3 + TOP },
    },
    doors = {
      { 1, 7 + TOP, "ladder", to = ONE, at = 3 },
      { 7, 9 + TOP, "ladder", to = ONE, at = 4 },
      { 2, 5 + TOP, "hole", to = ONE, at = 5, falls = "GYM_STEP_2" },
      { 8, 7 + TOP, "hole", to = ONE, at = 6, falls = "GYM_STEP_3" },
      { 8, 3 + TOP, "hole", to = ONE, at = 7, falls = "GYM_STEP_1" },
    },
    people = {
      clan("OBJ_EVENT_GFX_COOLTRAINER_M", "cody", 4, 1 + TOP, "right", 1,
        "In our clan nobody uses dragons until\nthe MASTER says so."),
      clan("OBJ_EVENT_GFX_COOLTRAINER_F", "fran", 4, 11 + TOP, "left", 1,
        "Oh, no… CLAIR is going to be so angry\nwith me…"),
      boulder(8, 2, 1), boulder(2, 3, 2), boulder(6, 16, 3), boulder(3, 3, 4), boulder(6, 1, 5), boulder(8, 14, 6),
    },
    signs = {},
  },
}
