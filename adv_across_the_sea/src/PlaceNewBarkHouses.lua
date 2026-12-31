-- The other homes of New Bark Town: Elm's, over his laboratory, the friend's,
-- who is Lyra or Ethan, and a neighbour's.
return {
  {
    id = "JO_ELMS_HOUSE",
    mapType = 8, -- an inside
    song = "MUS_LITTLEROOT",
    room = { walls = "oldFresh", width = 11, height = 8, mats = { 2, 4, 6, 3 } },
    things = {
      { "clayStove", 0, 0 }, { "oldIcebox", 2, 0 }, { "paperWindow", 3, 0 }, { "oldShelf", 5, 0 },
      { "oldBooks", 6, 0 }, { "oldBooks", 8, 0 }, { "lowTable", 3, 4 }, { "smallPine", 0, 6 },
      { "sideEntrance", 10, 3 },
    },
    doors = { { 10, 3, "right", to = "JO_NEW_BARK_TOWN", at = 5 } },
    people = {
      { "OBJ_EVENT_GFX_WOMAN_3", 1, 4, "down", restless = true, talk = {
        { "say", "He works right under our feet, and I\nstill have to call him for lunch!\\p"
          .. "If you see him, tell him the soup\nis getting cold." },
      } },
      { "OBJ_EVENT_GFX_LITTLE_BOY", 6, 6, "down", restless = true, talk = {
        { "say", "When I'm big I'm going to help dad!\\p"
          .. "I already help. I know where all\nhis socks are." },
      } },
    },
    signs = {
      { 0, 1, "A pot of soup, and a plate over it\nto keep it warm." },
      { 1, 1, "A pot of soup, and a plate over it\nto keep it warm." },
      { 2, 1, "A drawing on the door: a man with\nround glasses and a big smile." },
      { 6, 1, "Picture books, and between them,\n“Notes, do not move. ELM”." },
      { 7, 1, "Picture books, and between them,\n“Notes, do not move. ELM”." },
      { 8, 1, "More of the professor's books.\nThey didn't fit downstairs." },
      { 9, 1, "More of the professor's books.\nThey didn't fit downstairs." },
    },
  },
  {
    id = "JO_FRIENDS_HOUSE",
    mapType = 8,
    song = "MUS_LITTLEROOT",
    room = { walls = "oldFresh", width = 11, height = 8, mats = { 3, 4, 6, 3 } },
    things = {
      { "oldBooks", 0, 0 }, { "paperWindow", 2, 0 }, { "oldTelevision", 4, 0 }, { "oldMap", 5, 0 },
      { "oldSink", 8, 0 }, { "oldIcebox", 10, 0 }, { "gameTable", 4, 4 }, { "smallPine", 0, 6 },
      { "paperLamp", 10, 6 }, { "entrance", 4, 7 },
    },
    doors = { { 5, 7, "down", to = "JO_NEW_BARK_TOWN", at = 4 } },
    people = {
      { "friend", 1, 4, "down", hidden = "FRIEND_OUTSIDE", talk = {
        { "ifLyra", yes = { { "say", "ETHAN: So that's your POKéMON!\nIt already looks like you.\\p"
          .. "You go ahead. I'll catch one\nof my own, just wait!" } },
        no = { { "say", "LYRA: So that's your POKéMON!\nIt already looks like you.\\p"
          .. "You go ahead. I'll catch one\nof my own, just wait!" } } },
      } },
      { "OBJ_EVENT_GFX_WOMAN_1", 8, 3, "left", talk = {
        { "say", "You two were this tall when you ran\naway to see the sea.\\p"
          .. "You got as far as the corner!" },
      } },
    },
    signs = {
      { 0, 1, "“How to talk to POKéMON”, and\n“How to listen to them”." },
      { 1, 1, "“How to talk to POKéMON”, and\n“How to listen to them”." },
      { 4, 1, "A cooking show. They're making\nBERRY juice, and most of it is\\lon the wall." },
      { 5, 1, "A map of JOHTO. NEW BARK TOWN is\nthe last dot before the sea." },
      { 6, 1, "A map of JOHTO. NEW BARK TOWN is\nthe last dot before the sea." },
      { 10, 1, "There's a shopping list on the door.\nIt only says “MOOMOO MILK”." },
    },
  },
  {
    id = "JO_NEW_BARK_NEIGHBORS",
    mapType = 8,
    song = "MUS_LITTLEROOT",
    room = { walls = "oldFresh", width = 10, height = 8, mats = { 2, 4, 6, 3 } },
    things = {
      { "clayStove", 0, 0 }, { "waterTub", 2, 0 }, { "townScroll", 4, 0 }, { "paperWindow", 5, 0 },
      { "chinaCupboard", 8, 0 }, { "mealTable", 3, 4 }, { "smallPine", 0, 6 }, { "smallPine", 9, 6 },
      { "entrance", 3, 7 },
    },
    doors = { { 4, 7, "down", to = "JO_NEW_BARK_TOWN", at = 3 } },
    people = {
      { "OBJ_EVENT_GFX_MAN", 2, 3, "down", talk = {
        { "say", "On a clear day you can see KANTO from\nthe shore, they say.\\p"
          .. "I've looked for thirty years.\nIt's never been that clear." },
      } },
      { "OBJ_EVENT_GFX_LASS", 7, 3, "down", restless = true, talk = {
        { "say", "It's all rocks out there, but the\nwind gets through.\\p"
          .. "Somebody with a strong POKéMON will\nget through too, one day!" },
      } },
    },
    signs = {
      { 0, 1, "Something is in the oven.\nIt smells like bread." },
      { 1, 1, "Something is in the oven.\nIt smells like bread." },
      { 4, 1, "A painting of the town, from before\nthe laboratory was here." },
      { 8, 1, "Two cups, washed and put away." },
      { 9, 1, "Two cups, washed and put away." },
    },
  },
}
