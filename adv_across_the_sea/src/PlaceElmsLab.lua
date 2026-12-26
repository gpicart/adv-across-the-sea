-- Professor Elm's laboratory: his desk, his two aides, and the table with the
-- three POKéMON.

-- A ball on the table, with the kind of the three that is in it.
local function ball(x, kind, name, what)
  local flag = kind:upper() .. "_TAKEN"
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, 4, "down", name = kind, hidden = flag, talk = {
    { "ifIs", "ELM", 1, yes = {
      { "ask", ("It's %s, the %s\nPOKéMON. Do you want it?"):format(name, what), no = { { "stop" } } },
      { "leave", kind },
      { "set", flag },
      { "var", "ELM", 2 },
      { "starter", kind },
      { "set", "SILVER_GONE" },
      { "set", "FRIEND_INSIDE" },
      { "clear", "FRIEND_OUTSIDE" },
      { "walk", "elm", "look down" },
      { "say", "PROF. ELM: What a pair you make!\\p"
        .. "MR. POKéMON's house is up ROUTE 30,\nnorth of CHERRYGROVE CITY.\\p"
        .. "Take the road to the west.\nAnd tell your mom, {PLAYER}!" },
    }, no = {
      { "say", "A POKé BALL. Somebody is asleep\nin there." },
    } },
  } }
end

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
    { "elm", 8, 4, "down", talk = {
      { "ifIs", "ELM", 1, yes = {
        { "say", "PROF. ELM: Go on, choose one!\nThey're as nervous as you are." },
      } },
      { "ifIs", "ELM", 2, yes = {
        { "say", "PROF. ELM: MR. POKéMON's house is up\nROUTE 30, north of CHERRYGROVE CITY.\\p"
          .. "The road starts to the west\nof town." },
      } },
      { "ifIs", "ELM", 3, yes = {
        { "say", "PROF. ELM: {PLAYER}! There were two\nPOKé BALLS here, and now…\\p"
          .. "A boy with red hair? And he had\none of my POKéMON?\\p"
          .. "Oh, dear… Keep your eyes open,\nand take care of yours." },
      } },
    } },
    { "OBJ_EVENT_GFX_SCIENTIST", 2, 9, "down", restless = true, talk = {
      { "ifSet", "AIDE_GAVE", yes = {
        { "say", "A POTION in time is worth more than\na CENTER far away." },
      }, no = {
        { "ifIs", "ELM", 2, yes = {
          { "say", "You're going out for the professor?\nThen take these with you!" },
          { "item", "ITEM_POTION", 3 },
          { "set", "AIDE_GAVE" },
        }, no = {
          { "say", "These shelves are in order…\nThe professor's order.\\p"
            .. "Nobody else can find a thing!" },
        } },
      } },
    } },
    { "OBJ_EVENT_GFX_SCIENTIST", 1, 5, "right", name = "typist", talk = {
      { "say", "I type what the professor writes.\nWell, what I think he writes…" },
    } },
    ball(9, "grass", "CHIKORITA", "leaf"),
    ball(10, "fire", "CYNDAQUIL", "fire mouse"),
    ball(11, "water", "TOTODILE", "big jaw"),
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
    { var = "ELM", is = 0, steps = {
      { "walk", "elm", "!", "wait" },
      { "walk", "player", "up", "up", "up", "up", "up", "up", "up", "right" },
      { "walk", "elm", "look left" },
      { "say", "PROF. ELM: {PLAYER}! You came!\nWatch your step, those are notes.\\p"
        .. "I study what POKéMON and people\nlearn from each other.\\p"
        .. "My friend MR. POKéMON has written:\nhe found something odd, he says.\\p"
        .. "He always says so. But this time…\nI have a feeling!\\p"
        .. "I can't leave all this. Would you go\nand see it for me?\\p"
        .. "Nobody should walk that road alone.\nTake one of my three POKéMON!" },
      { "walk", "elm", "look right", "wait", "look left" },
      { "say", "PROF. ELM: They're on the table.\nTake your time." },
      { "var", "ELM", 1 },
    } },
  },
}
