-- The RADIO TOWER of Goldenrod City: the entrance, where the shows are sold,
-- the offices, the studios, and the DIRECTOR on top.  TEAM ROCKET takes it
-- once the player has seven badges (src/RadioNews.lua), and what happens then
-- is in src/RadioStory.lua; the shows with prizes are in src/RadioPrizes.lua.
local folder = (...):gsub("[^.]+$", "")
local RadioPlans = require(folder .. "RadioPlans")
local RadioPrizes = require(folder .. "RadioPrizes")
local RadioStory = require(folder .. "RadioStory")
local TOWN = "JO_GOLDENROD_CITY"
local UP, DOWN = "officeUp", "officeDown"

local function id(number) return "JO_RADIO_TOWER_" .. number .. "F" end

-- `ways`: its stairs, { column, UP or DOWN, which door of that floor }; those
-- that are walked down to the street come first, in `mats`.
local function floor(number, ways, row, mats)
  local doors = mats or {}
  for _, way in ipairs(ways) do
    row.things[#row.things + 1] = { way[2], way[1], 0 }
    doors[#doors + 1] = { way[1], 1, "opening", to = id(way[2] == UP and number + 1 or number - 1), at = way[3] }
  end
  row.id, row.mapType, row.doors = id(number), 8, doors
  row.song, row.busySong = "MUS_RG_CELADON", { unless = "RADIO_ROCKETS_OFF", song = "MUS_RG_ROCKET_HIDEOUT" }
  row.room = { walls = "office", plan = RadioPlans[number] }
  return row
end

local function person(who, x, y, facing, says, more)
  local row = { who, x, y, facing, talk = type(says) == "string" and { { "say", says } } or says }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

local LOOKS = { restless = true }
local S = RadioStory

local first = floor(1, { { 16, UP, 2 } }, {
  things = { { "officeMachine", 1, 0 }, { "noticeBoard", 4, 0 }, { "wallPlant", 6, 1 }, { "wallPlant", 7, 1 },
    { "wallPlant", 8, 1 }, { "wallPlant", 10, 1 }, { "wallPlant", 11, 1 }, { "wallPlant", 12, 1 },
    { "noticeBoard", 14, 0 }, { "wallPlant", 18, 1 }, { "reception", 5, 5 }, { "officeStool", 7, 7 },
    { "officeStool", 9, 7 }, { "officeStool", 11, 7 }, { "officeStool", 13, 7 }, { "redMat", 2, 8 } },
  people = {
    person("OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 6, 7, "up", S.RECEPTION, { name = "reception" }),
    person("OBJ_EVENT_GFX_LASS", 17, 5, "left",
      "BEN's voice is so sweet… I leave the\nradio on just to hear him.", LOOKS),
    person("OBJ_EVENT_GFX_YOUNGSTER", 16, 5, "right",
      "I like MARY, the one who talks about\nPOKéMON with PROF. OAK.\\p"
        .. "I've never seen her. Only heard her."),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio1", 15, 2, "down", 3,
      "You're too strong… You could ruin it\nall. I have to tell the others!"),
    person("OBJ_EVENT_GFX_GENTLEMAN", 9, 7, "up", RadioPrizes.LUCKY, { name = "lucky" }),
    person("OBJ_EVENT_GFX_WOMAN_2", 13, 7, "up", S.QUIZ, { name = "quiz" }),
  },
  signs = {
    { 4, 1, "1F RECEPTION\n2F SALES\\l3F OFFICES\\l4F STUDIOS\\l5F DIRECTOR" },
    { 14, 1, "THE LUCKY NUMBER!\nListen to us, and it may be yours." },
  },
}, { { 3, 8, "down", to = TOWN, at = 12 }, { 4, 8, "down", to = TOWN, at = 12, aside = true } })

local second = floor(2, { { 1, UP, 1 }, { 16, DOWN, 3 } }, {
  things = { { "noticeBoard", 4, 0 }, { "noticeBoard", 6, 0 }, { "wideLandscape", 7, 0 }, { "records3", 10, 0 },
    { "noticeBoard", 14, 0 }, { "floorPlant", 1, 5 }, { "floorPlant", 1, 7 }, { "prizeCase", 5, 4 },
    { "floorPlant", 7, 5 }, { "floorPlant", 8, 5 }, { "officeStool", 5, 7 }, { "roundTable", 6, 7 },
    { "officeStool", 7, 7 }, { "smallBoards", 13, 5 }, { "studioGlass", 15, 4 }, { "musicRack", 15, 4 },
    { "studioTable", 16, 5 }, { "officeStool", 15, 7 }, { "officeStool", 18, 6 }, { "officeStool", 18, 7 } },
  people = {
    person("OBJ_EVENT_GFX_POKE_MANIAC", 7, 7, "left",
      "You can hear us anywhere in JOHTO.\nTurn it on, and don't turn it off!"),
    person("OBJ_EVENT_GFX_WOMAN_1", 18, 3, "down",
      "When there's a lullaby on the radio,\nwild POKéMON fall asleep.", LOOKS),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio2", 2, 5, "right", 3,
      "Three years we waited for this! And\nyou, all alone…"),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio3", 9, 5, "down", 2,
      "We aren't bad all day long. We do what\nwe like, that's all."),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio4", 5, 2, "down", 3,
      "Our EXECUTIVES have a great plan for\nthis TOWER. I'd like to know which!"),
    S.foe("OBJ_EVENT_GFX_ROCKET_F", "radio5", 11, 6, "left", 3,
      "I was so bored up to now! I won't\nforget you."),
    person("OBJ_EVENT_GFX_POLICEMAN", 1, 2, "down", S.GUARD, { name = "guard", hidden = "TOWER_GUARD_OFF" }),
    person("OBJ_EVENT_GFX_POLICEMAN", 2, 2, "down", "Go up if you like! The DIRECTOR is\nhis old self again.",
      { name = "guardAside", hidden = "TOWER_GUARD_ASIDE_OFF" }),
    person("OBJ_EVENT_GFX_JIGGLYPUFF", 13, 2, "down", { { "cry", "JIGGLYPUFF" }, { "say", "JIGGLYPUFF: Jiggly…" } }),
    person("OBJ_EVENT_GFX_BEAUTY", 15, 6, "down", RadioPrizes.BUENA, { name = "buena" }),
    person("OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 13, 8, "up", RadioPrizes.DESK, { name = "desk" }),
  },
  signs = {
    { 4, 1, "2F SALES" },
    { 6, 1, "PROF. OAK's POKéMON TALK\nThe show that everybody hears!" },
    { 10, 2, S.RECORDS }, { 11, 2, S.RECORDS }, { 12, 2, S.RECORDS },
    { 14, 1, "Wherever you are, at any hour:\nPOKéMON RADIO!" },
  },
})

local third = floor(3, { { 1, DOWN, 1 }, { 8, UP, 2 }, { 18, UP, 4 } }, {
  gates = { { "SHUTTER_OPEN", "sideShutter", 16, 3 } },
  things = { { "noticeBoard", 4, 0 }, { "noticeBoard", 10, 0 }, { "wallPlant", 12, 1 }, { "wallPlant", 13, 1 },
    { "wallPlant", 14, 1 }, { "cardSlot", 15, 3 }, { "deskPlain", 4, 3 }, { "deskPlain", 8, 3 },
    { "officeStool", 4, 5 }, { "officeStool", 8, 5 }, { "deskScreen", 3, 6 }, { "deskScreen", 7, 6 },
    { "deskScreen", 11, 6 }, { "officeStool", 3, 8 }, { "officeStool", 7, 8 }, { "officeStool", 11, 8 },
    { "floorPlant", 1, 7 }, { "floorPlant", 14, 7 } },
  people = {
    person("OBJ_EVENT_GFX_POKE_MANIAC", 8, 5, "up",
      "We have the cry of every POKéMON that\nanybody ever met. Two hundred kinds!"),
    person("OBJ_EVENT_GFX_BALDING_MAN", 4, 5, "up", S.WORKER, { name = "worker" }),
    person("OBJ_EVENT_GFX_COOLTRAINER_F", 12, 4, "down", S.SUNNY, { name = "sunny" }),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio6", 6, 2, "down", 2,
      "My orders were to stop everybody. This\nwill cost me my pay…"),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio7", 7, 3, "down", 3,
      "I can't stand losing! And I can't\nstand POKéMON that lose!"),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio8", 17, 7, "up", 3,
      "You came through the UNDERGROUND, with\nall of ours down there? How?"),
    S.foe("OBJ_EVENT_GFX_SCIENTIST", "marc", 10, 7, "right", 3,
      "Hee hee hee! From here I can make the\nsignal as strong as I want."),
  },
  signs = {
    { 4, 1, "3F OFFICES" },
    { 10, 1, "MUSIC FOR POKéMON\nwith your host, BEN" },
    { 15, 3, S.CARD_SLOT },
  },
})

local fourth = floor(4, { { 1, UP, 1 }, { 10, DOWN, 2 }, { 13, UP, 2 }, { 18, DOWN, 3 } }, {
  things = { { "wallPlant", 4, 1 }, { "wallPlant", 5, 1 }, { "wallPlant", 6, 1 }, { "noticeBoard", 8, 0 },
    { "noticeBoard", 16, 0 }, { "deskPlain", 6, 3 }, { "officeStool", 6, 5 }, { "deskPlain", 2, 5 },
    { "officeStool", 2, 7 }, { "deskPlain", 8, 5 }, { "officeStool", 8, 7 }, { "smallBoards", 13, 5 },
    { "studioGlass", 15, 4 }, { "musicRack", 15, 4 }, { "studioTable", 16, 5 }, { "officeStool", 15, 7 },
    { "officeStool", 18, 6 }, { "officeStool", 18, 7 } },
  people = {
    person("OBJ_EVENT_GFX_FISHER", 7, 5, "left",
      "I had the radio on in the RUINS OF\nALPH, and there was a strange voice…"),
    person("OBJ_EVENT_GFX_WOMAN_1", 15, 7, "right", S.MARY, { name = "mary" }),
    person("OBJ_EVENT_GFX_MEOWTH", 13, 8, "right", { { "cry", "MEOWTH" }, { "say", "MEOWTH: Meowth…" } }, LOOKS),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio9", 6, 7, "up", 3,
      "They call me the wall of TEAM ROCKET.\nThe wall came down."),
    S.proton(15, 2),
    S.foe("OBJ_EVENT_GFX_ROCKET_F", "radio10", 13, 5, "up", 2,
      "Poor me! With this lovely face, and\nto lose!"),
    S.foe("OBJ_EVENT_GFX_SCIENTIST", "rich", 5, 3, "down", 2,
      "Good, very good. With this TOWER our\ngreat plan will be complete."),
  },
  signs = { { 8, 1, "4F STUDIOS" }, { 16, 1, "4F STUDIO 2" } },
})

local fifth = floor(5, { { 1, DOWN, 1 }, { 13, DOWN, 3 } }, {
  things = { { "noticeBoard", 4, 0 }, { "wallPlant", 6, 1 }, { "wallPlant", 9, 1 }, { "wallPlant", 10, 1 },
    { "noticeBoard", 12, 0 }, { "noticeBoard", 16, 0 }, { "records2", 17, 0 }, { "deskPlain", 2, 3 },
    { "officeStool", 2, 5 }, { "directorDesk", 4, 4 }, { "officeStool", 5, 7 }, { "wideBoards", 9, 5 },
    { "longGlass", 9, 4 }, { "speaker", 9, 4 }, { "musicRack", 11, 4 }, { "speaker", 15, 4 },
    { "studioTable", 12, 5 }, { "officeStool", 11, 7 }, { "officeStool", 14, 6 }, { "officeStool", 14, 7 } },
  people = S.topPeople(),
  signs = {
    { 4, 1, "5F DIRECTOR'S OFFICE" }, { 12, 1, "5F STUDIO 1" }, { 16, 1, "5F STUDIO 1\nSilence, please!" },
    { 17, 2, S.RECORDS }, { 18, 2, S.RECORDS },
  },
  scenes = S.topScenes(),
})

return { first, second, third, fourth, fifth }
