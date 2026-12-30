-- The DRAGON'S DEN behind Blackthorn City: a cave, and under it a valley full
-- of water with the shrine of the clan in the middle (src/DragonHall.lua).
-- Its door looks south, and only over a whirlpool does one get there.
local folder = (...):gsub("[^.]+$", "")
local DragonStory = require(folder .. "DragonStory")
local SilverWeek = require(folder .. "SilverWeek")
local whirlpool = require(folder .. "Whirlpool")
local CAVE, LAKE, SHRINE = "JO_DRAGONS_DEN_1F", "JO_DRAGONS_DEN_B1F", "JO_DRAGON_SHRINE"

-- The buoys: where each line begins, how long it is, and the piece.
local LINES = { { 15, 12, 3, "buoysAcross" }, { 15, 13, 4, "buoysDown" }, { 11, 16, 4, "buoysAcross" },
  { 11, 17, 7, "buoysDown" }, { 12, 23, 4, "buoysAcross" }, { 30, 16, 4, "buoysDown" }, { 27, 20, 3, "buoysAcross" },
  { 27, 21, 3, "buoysDown" }, { 24, 23, 3, "buoysAcross" } }

local function things()
  local out = { { "mouth", 20, 3 }, { "dragonHall", 18, 29 } }
  for _, line in ipairs(LINES) do
    for i = 0, line[3] - 1 do
      local down = line[4] == "buoysDown"
      out[#out + 1] = { line[4], line[1] + (down and 0 or i), line[2] + (down and i or 0) }
    end
  end
  return out
end

local function trainer(who, name, x, y, facing, sight, says, id)
  return { who, x, y, facing, name = name, trainer = id or name, sight = sight, talk = { { "say", says } } }
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

return {
  {
    id = CAVE,
    mapType = 4, -- under the ground
    song = "MUS_RG_VICTORY_ROAD",
    border = "#",
    grid = [[
      ############
      ############
      ############
      ###ccc*#####
      ###cccc#####
      ###ccc*#####
      ###ccc*#####
      ############
      ############
      ############
      ############
      ############
      ############
      ###**ccc*###
      ###*cccc*###
      ###cccccc###
      ###*ccccc###
      ############
      ############
      ############
    ]],
    things = { { "caveExit", 3, 7 }, { "ladderDown", 4, 4 }, { "ladderUp", 6, 13 }, { "caveExit", 5, 17 } },
    doors = {
      { 4, 6, "down", to = "JO_BLACKTHORN_CITY", at = 8 },
      { 4, 4, "ladder", to = CAVE, at = 3 },
      { 6, 13, "ladder", to = CAVE, at = 2 },
      { 6, 16, "down", to = LAKE, at = 1 },
    },
    people = {},
    signs = {},
  },
  {
    id = LAKE,
    mapType = 4,
    song = "MUS_RG_VICTORY_ROAD",
    border = "^",
    grid = [[
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^,,,,,,....,,,,,,,,,,^^^^^^^^
    ^^^^^^^^^^^^,,,,,,....,,,,,,,,,,^^^^^^^^
    ^^^^^^^^^^,,,,oooo[..]oooooooo^^^^^^^^^^
    ^^^^^^^^^^,,,,oooo[..]oooooooo^^^^^^^^^^
    ^^^^^^^^,,oooooooo[..]oooooooo^^^^^^^^^^
    ^^^^^^^^,,oooooooo[..]oooooooo^^^^^^^^^^
    ^^^^^^^^,,oooooooooooooooooooo^^^^^^^^^^
    ^^^^^^^^,,oooooooooooooooooooo^^^^^^^^^^
    ^^^^^^,,,,oooooooo^^oooooooooo^^^^^^^^^^
    ^^^^^^,,,,oooooooo^^oooooooooo^^^^^^^^^^
    ^^^^^^oooooooooooooooooooooooo^^^^^^^^^^
    ^^^^^^oooooooooooooooooooooooo^^^^^^^^^^
    ^^^^,,oooooooooooooo^^oooooooooooo,,^^^^
    ^^^^,,oooooooooooooo^^oooooooooooo,,^^^^
    ^^^^,,oooooooooooooooooooooooooooo,,^^^^
    ^^^^,,oooooooooooooooooooooooooooo,,^^^^
    ^^^^,,^^^^oooooooooooooooooooo^^^^,,^^^^
    ^^^^,,^^^^oooooooooooooooooooo^^^^,,^^^^
    ^^^^^^^^ooooooooFF....FFoooooooo^^oo^^^^
    ^^^^^^^^oooooooo[......]oooooooo^^oo^^^^
    ^^^^^^^^oooo^^oo[.i....]oooooooooooo^^^^
    ^^^^^^^^oooo^^oo[......]oooooooooooo^^^^
    ^^^^^^^^oooo^^^^[......]oooooooooo^^^^^^
    ^^^^^^^^oooo^^^^[......]oooooooooo^^^^^^
    ^^^^^^^^^^oooo^^[......]oooo,,,,,,^^^^^^
    ^^^^^^^^^^oooo^^FF....FFoooo,,,,,,^^^^^^
    ^^^^^^^^^^^^oo..........oo^^^^^^^^^^^^^^
    ^^^^^^^^^^^^oo..........oo^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    ]],
    things = things(),
    doors = {
      { 20, 3, "opening", to = CAVE, at = 4 },
      { 19, 29, "door", to = SHRINE, at = 1 },
    },
    people = {
      ball(35, 16, "ball1", "DEN_FANG", "ITEM_DRAGON_FANG"),
      { "clair", 14, 30, "right", hidden = "CLAIR_OFF_DEN", talk = {
        { "say", "CLAIR: What are you waiting for?\nGo on, to NEW BARK TOWN!" },
      } },
      { "silver", 20, 23, "right", hidden = "SILVER_OFF_DEN", talk = SilverWeek.IN_THE_DEN },
      trainer("OBJ_EVENT_GFX_COOLTRAINER_M", "darin", 20, 8, "up", 4,
        "The shrine is the home of the MASTER\nof our clan. You can't just go in!"),
      trainer("OBJ_EVENT_GFX_COOLTRAINER_F", "cara", 8, 8, "down", 3,
        "Soon the MASTER is going to let me use\ndragons.\\p"
          .. "Then I'll be a TRAINER he can be\nproud of. You'll see!"),
      trainer("OBJ_EVENT_GFX_LITTLE_GIRL", "lea", 4, 17, "right", 1,
        "It was like a battle with LANCE!", "leapia"),
      trainer("OBJ_EVENT_GFX_LITTLE_GIRL", "pia", 4, 18, "right", 1,
        "We're going to tell on you. The MASTER\nwill be very angry!", "leapia"),
      ball(30, 4, "ball2", "DEN_CALCIUM", "ITEM_CALCIUM"),
      ball(5, 20, "ball3", "DEN_ELIXIR", "ITEM_MAX_ELIXIR"),
      whirlpool(10, 20, "whirlpool", "DEN_WHIRLPOOL_CALM", "smallWhirlpool"),
    },
    buried = {
      { 33, 29, "ITEM_REVIVE", hidden = "DEN_HIDDEN_REVIVE" },
      { 21, 17, "ITEM_MAX_POTION", hidden = "DEN_HIDDEN_POTION" },
      { 31, 15, "ITEM_MAX_ELIXIR", hidden = "DEN_HIDDEN_ELIXIR" },
    },
    signs = { { 18, 24, "THE SHRINE OF THE DRAGON\nFor the dragons that lived here once" } },
    arrives = { SilverWeek.DEN_ARRIVES[1], DragonStory.WAITS[1] },
    scenes = { { var = "DRAGONS", is = 2, steps = DragonStory.SORRY } },
  },
  {
    id = SHRINE,
    mapType = 8, -- an inside
    song = "MUS_RG_VICTORY_ROAD",
    room = { walls = "dojo", width = 11, height = 11 },
    things = { { "shrineHall", 0, 0 }, { "silverDragon", 2, 0 }, { "silverDragon", 6, 0 },
      { "shrineLamp", 3, 6 }, { "shrineLamp", 7, 6 }, { "shrineCornerLeft", 0, 8 }, { "shrineCornerRight", 9, 8 },
      { "shrineMat", 4, 10 } },
    doors = {
      { 5, 10, "down", to = LAKE, at = 2 },
    },
    people = {
      { "dragonMaster", 5, 2, "down", name = "master", talk = DragonStory.MASTER },
      { "sage", 2, 5, "right", name = "sage1", talk = {
        { "ifSet", "RISING_BADGE", yes = {
          { "say", "It's been a long time since the MASTER\napproved of somebody.\\pNot since young LANCE." },
        }, no = {
          { "say", "Silence, please. The MASTER is\nmeditating." },
        } },
      } },
      { "sage", 8, 5, "left", name = "sage2", talk = {
        { "say", "Do you know young LANCE? He looks just\nlike our MASTER at his age.\\p"
          .. "It runs in the family." },
      } },
      { "clair", 5, 10, "up", hidden = "CLAIR_OFF_SHRINE" },
    },
    signs = {},
  },
}
