-- Professor Elm's laboratory: his desk, his two aides, and the table with the
-- three POKéMON.

local WayLists = require((...):gsub("[^.]+$", "") .. "WayLists")
local ELM_X, AIDE_X = 8, 2 -- their columns

-- Which three are on the table: of any region, as his friends send him theirs.
local whichThree = { "trio",
  kanto = {
    { "say", "PROF. ELM: These three are from\nKANTO. PROF. OAK sent them to me.\\p"
      .. "My own from JOHTO are in the back,\nsafe and sound." },
  },
  johto = { { "say", "PROF. ELM: My own three, from JOHTO!\nI've known them since they hatched." } },
  hoenn = {
    { "say", "PROF. ELM: These three are from\nHOENN. PROF. BIRCH sent them to me.\\p"
      .. "My own from JOHTO are in the back,\nsafe and sound." },
  },
}

-- A ball on the table, with the kind of the three that is in it: its number is
-- that of JohtoStory.TYPES.
local function ball(x, number, kind)
  local flag = kind:upper() .. "_TAKEN"
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, 4, "down", name = kind, hidden = flag, talk = {
    { "ifIs", "ELM", 1, yes = {
      { "call", "lookInBall", number },
      { "ask", ("It's {STR_VAR_1}, of the %s\ntype. Do you want it?"):format(kind:upper()), no = { { "stop" } } },
      { "leave", kind },
      { "set", flag },
      { "var", "ELM", 2 },
      { "starter", kind },
      { "var", "AIDE", 1 },
      { "set", "SILVER_GONE" },
      { "set", "FRIEND_INSIDE" },
      { "clear", "FRIEND_OUTSIDE" },
      { "walk", "elm", "look down" },
      { "ifFacing", "left", yes = { { "walk", "player", "down", "left" } } },
      WayLists.step({ "walk", "player" }, WayLists.times(x - ELM_X, "left"), "look up"),
      { "say", "PROF. ELM: What a pair you make!\\p"
        .. "MR. POKéMON's house is up ROUTE 30,\nnorth of CHERRYGROVE CITY.\\p"
        .. "Take the road to the west.\nAnd tell your mom, {PLAYER}!" },
    }, no = {
      { "say", "A POKé BALL. Somebody is asleep\nin there." },
    } },
  } }
end

-- The aide comes to whoever goes out with their first POKéMON, on each of the
-- three cells before the door.
local PRESENT = {
  { "say", "You're going out for the professor?\nThen take these with you!" },
  { "item", "ITEM_POTION", 3 },
  { "set", "AIDE_GAVE" },
}

local function stops(x)
  local cells = x - AIDE_X - 1
  return { cells = { { x, 9 } }, var = "AIDE", is = 1, steps = {
    { "ifSet", "AIDE_GAVE", no = {
      { "walk", "aide", "look right", "!", "wait" },
      WayLists.step({ "walk", "aide" }, WayLists.times(cells, "right")),
      { "walk", "player", "look left" },
      PRESENT[1], PRESENT[2], PRESENT[3],
      WayLists.step({ "walk", "aide" }, WayLists.times(cells, "left"), "look down"),
    } },
    { "var", "AIDE", 2 },
  } }
end

-- Nobody leaves without having chosen.
local WAIT = {
  { "walk", "elm", "look down", "!" },
  { "say", "PROF. ELM: Wait!\nWhere are you going?" },
  { "walk", "player", "up" },
}

-- With the EGG: an officer asks about the boy with red hair, and Elm finds out
-- what MR. POKéMON had.
local comingBack = {
  { "walk", "officer", "look down", "!" },
  { "walk", "player", "up", "up", "up", "up", "up", "look right" },
  { "walk", "officer", "look left" },
  { "say", "OFFICER: Somebody broke a window and\ntook a POKéMON from this laboratory.\\p"
    .. "I'm looking for whoever saw him…\nYou did? Red hair? And you fought him?\\p"
    .. "Did he say what he's called?" },
  { "say", "{PLAYER} told him about the\nTRAINER CARD." },
  { "say", "OFFICER: SILVER, you say. Good work!\nI'll be on my way, then." },
  { "walk", "officer", "down", "down", "down", "down", "left", "down" },
  { "sound", "SE_DOOR" },
  { "leave", "officer" },
  { "set", "OFFICER_GONE" },
  { "walk", "player", "up", "up", "right" },
  { "walk", "elm", "look left" },
  { "say", "PROF. ELM: {PLAYER}! What a day…\nAt least you're all right.\\p"
    .. "What was it that MR. POKéMON found?" },
  { "got", "{PLAYER} gave the MYSTERY EGG\nto PROF. ELM." },
  { "walk", "elm", "!", "wait" },
  { "say", "PROF. ELM: This? But… Is it an EGG?\nOf a POKéMON?\\p"
    .. "And nobody knows what's inside!\nI have to study it right now.\\p"
    .. "Wait. PROF. OAK gave you a POKéDEX?\nHe doesn't do that every day!\\p"
    .. "{PLAYER}, why don't you go to the\nGYMS? There are eight in JOHTO.\\p"
    .. "The nearest is in VIOLET CITY, past\nROUTE 30 and ROUTE 31.\\p"
    .. "And take these. You'll need them to\nfill in those pages!" },
  { "item", "ITEM_POKE_BALL", 5 },
  { "set", "BALLS_GIVEN" },
  { "set", "ROAD_QUIET" },
  { "clear", "ROAD_BUSY" },
  { "var", "ELM", 5 },
  { "say", "PROF. ELM: Make a wild one tired, and\nthen throw it a BALL.\\p"
    .. "And tell your mom, {PLAYER}!\nIt's a long way." },
}

return {
  id = "JO_ELMS_LAB",
  mapType = 8, -- an inside
  song = "MUS_RG_OAK_LAB",
  room = { walls = "laboratory", width = 13, height = 12 },
  things = {
    { "healer", 0, 0 },
    { "computer", 2, 0 },
    { "labWindow", 5, 0 },
    { "calendar", 6, 0 },
    { "books", 7, 0 },
    { "machines", 9, 0 },
    { "machines", 11, 0 },
    { "showTable", 9, 4 },
    { "workbench", 2, 4 },
    { "stool", 3, 6 },
    { "leftBooks", 0, 7 },
    { "rightBooks", 8, 7 },
    { "plant", 0, 10 },
    { "plant", 12, 10 },
    { "mat", 5, 11 },
  },
  doors = { { 6, 11, "down", to = "JO_NEW_BARK_TOWN", at = 1 } },
  people = {
    { "elm", ELM_X, 4, "down", talk = {
      { "ifIs", "ELM", 1, yes = {
        { "ask", "PROF. ELM: Go on, choose one!\nThey're as nervous as you are.\\p"
          .. "Or would you like to see three from\nanother region?", yes = { whichThree } },
      } },
      { "ifIs", "ELM", 2, yes = {
        { "say", "PROF. ELM: MR. POKéMON's house is up\nROUTE 30, north of CHERRYGROVE CITY.\\p"
          .. "The road starts to the west\nof town." },
      } },
      { "ifIs", "ELM", 3, yes = {
        { "say", "PROF. ELM: {PLAYER}! Something awful\nhas happened here…" },
      } },
      { "ifSet", "RISING_BADGE", yes = {
        { "ifSet", "MASTER_BALL_GIVEN", yes = {
          { "say", "PROF. ELM: Think well about where to\nthrow it. There's only one!" },
        }, no = {
          { "say", "PROF. ELM: {PLAYER}! The eight BADGES\nof JOHTO! And you left from here…\\p"
            .. "Take this. I was sent it to study, but\nit'll do more in your hands." },
          { "item", "ITEM_MASTER_BALL" },
          { "set", "MASTER_BALL_GIVEN" },
          { "say", "PROF. ELM: It's a MASTER BALL! No\nPOKéMON can break out of it.\\p"
            .. "But it only works once." },
        } },
        { "stop" },
      } },
      { "ifIs", "ELM", 5, yes = {
        { "say", "PROF. ELM: I've listened to the EGG,\nand I've turned it round…\\p"
          .. "It doesn't hatch! It may want to be\ncarried. I'll tell you if it does.\\p"
          .. "The GYM of VIOLET CITY is past\nROUTE 30 and ROUTE 31." },
      } },
    } },
    { "OBJ_EVENT_GFX_SCIENTIST", AIDE_X, 9, "down", name = "aide", restless = true, talk = {
      { "ifSet", "AIDE_GAVE", yes = {
        { "say", "A POTION in time is worth more than\na CENTER far away." },
      }, no = {
        { "ifIs", "ELM", 2, yes = PRESENT, no = {
          { "say", "These shelves are in order…\nThe professor's order.\\p"
            .. "Nobody else can find a thing!" },
        } },
      } },
    } },
    { "OBJ_EVENT_GFX_SCIENTIST", 1, 5, "right", name = "typist", talk = {
      { "say", "I type what the professor writes.\nWell, what I think he writes…" },
    } },
    { "OBJ_EVENT_GFX_POLICEMAN", 7, 6, "right", name = "officer", hidden = "OFFICER_GONE" },
    ball(9, 0, "grass"),
    ball(10, 1, "fire"),
    ball(11, 2, "water"),
  },
  signs = {
    { 0, 2, { { "ask", "It heals POKéMON. Do you want\nto use it?", yes = { { "heal" } } } } },
    { 1, 2, { { "ask", "It heals POKéMON. Do you want\nto use it?", yes = { { "heal" } } } } },
    { 2, 1, "An e-mail is open: “I found it!\nCome and see it! MR. POKéMON”" },
    { 3, 1, "A cold cup of coffee.\nThere are four more behind it." },
    { 6, 1, "Every day this month has a red\ncircle and “SLEEP!” in it." },
    { 7, 1, "“POKéMON that walk with people:\nhow they change, and how we do.”" },
    { 8, 1, "“POKéMON that walk with people:\nhow they change, and how we do.”" },
    { 9, 1, "Rows of jars, each with a very\nsmall label." },
    { 11, 1, "Rows of jars, each with a very\nsmall label." },
    { 3, 5, "The page says: “…or maybe it's\nthe other way around?”" },
  },
  scenes = {
    stops(5), stops(6), stops(7),
    { cells = { { 5, 8 }, { 6, 8 }, { 7, 8 } }, var = "ELM", is = 1, steps = WAIT },
    { var = "ELM", is = 4, steps = comingBack },
    { var = "ELM", is = 0, steps = {
      { "walk", "elm", "!", "wait" },
      { "walk", "player", "up", "up", "up", "up", "up", "up", "up", "right" },
      { "walk", "elm", "look left" },
      { "say", "PROF. ELM: {PLAYER}! You came!\nWatch your step, those are notes.\\p"
        .. "I study what POKéMON and people\nlearn from each other.\\p"
        .. "My friend MR. POKéMON has written:\nhe found something odd, he says.\\p"
        .. "He always says so. But this time…\nI have a feeling!\\p"
        .. "I can't leave all this. Would you go\nand see it for me?\\p"
        .. "Nobody should walk that road alone.\nI want you to have a POKéMON!\\p"
        .. "My friends send me theirs, too.\nWhich region should yours be from?" },
      whichThree,
      { "walk", "elm", "look right", "wait", "look left" },
      { "say", "PROF. ELM: They're on the table.\nTake your time." },
      { "var", "ELM", 1 },
    } },
  },
}
