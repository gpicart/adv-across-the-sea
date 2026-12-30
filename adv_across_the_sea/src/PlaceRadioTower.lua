-- The RADIO TOWER of Goldenrod City: the entrance, where the shows are sold,
-- the offices, the studios, and the DIRECTOR on top.  TEAM ROCKET takes it
-- once the player has seven badges (src/RadioNews.lua), and what happens then
-- is in src/RadioStory.lua; the shows with prizes are in src/RadioPrizes.lua.
local folder = (...):gsub("[^.]+$", "")
local RadioPlans = require(folder .. "RadioPlans")
local RadioPrizes = require(folder .. "RadioPrizes")
local RadioStory = require(folder .. "RadioStory")
local SideStairs = require(folder .. "SideStairs")
local TOWN = "JO_GOLDENROD_CITY"
local ROW = 2 -- of all its doors: the first one of floor

local function id(number) return "JO_RADIO_TOWER_" .. number .. "F" end

local LOOK = { "marble", "marble", "carpet", "carpet", "parlor" }
local ZONES = { [2] = { { 12.4, 4, 6.6, 5, "studio" } }, [4] = { { 13, 4, 6, 5, "studio" } },
  [5] = { { 9, 0, 11, 9, "studio" } } }

-- `ways`: its stairs, { column, way (src/SideStairs.lua), which door of that
-- floor }; those that are walked down to the street come first, in `mats`.
local function floor(number, ways, row, mats)
  local doors = mats or {}
  for _, way in ipairs(ways) do
    local stairs, kind = SideStairs.at("studio", way[2], way[1], ROW)
    row.things[#row.things + 1] = stairs
    doors[#doors + 1] = { way[1], ROW, kind, to = id(way[2]:find("^Up") and number + 1 or number - 1), at = way[3] }
  end
  row.id, row.mapType, row.doors = id(number), 8, doors
  row.song, row.busySong = "MUS_RG_CELADON", { unless = "RADIO_ROCKETS_OFF", song = "MUS_RG_ROCKET_HIDEOUT" }
  row.room = { walls = "studio", plan = RadioPlans[number], floor = LOOK[number], zones = ZONES[number] }
  return row
end

local function person(who, x, y, facing, says, more)
  local row = { who, x, y, facing, talk = type(says) == "string" and { { "say", says } } or says }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

local LOOKS = { restless = true }
local S = RadioStory

local first = floor(1, { { 17, "UpRight", 2 } }, {
  things = { { "terminal", 1, 0 }, { "microphonePoster", 2, 0 }, { "floorBoard", 4, 0 },
    { "window3on1", 6, 0 }, { "flowerBox", 6, 1 }, { "wallClock", 9, 0 }, { "window3on1", 10, 0 },
    { "goldBox", 10, 1 }, { "starPoster", 14, 0 }, { "up2Left", 17, 0 },
    { "longDesk", 5, 5 }, { "blueChair", 7, 7 }, { "blueChair", 9, 7 }, { "blueChair", 11, 7 },
    { "blueChair", 13, 7 }, { "towerMat", 2, 8 } },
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

local second = floor(2, { { 2, "UpLeft", 1 }, { 17, "DownRight", 3 } }, {
  things = { { "up3Right", 2, 0 }, { "floorBoard", 4, 0 }, { "ballPoster", 6, 0 }, { "window3on2", 7, 0 },
    { "recordWall3", 10, 0 }, { "microphonePoster", 14, 0 }, { "down1Right", 17, 0 }, { "treePot", 1, 5 },
    { "palmPot", 1, 7 }, { "prizeStand", 5, 4 }, { "bladesPot", 7, 5 }, { "palmPot", 8, 5 },
    { "roseChair", 5, 7 }, { "teaTable", 6, 7 }, { "roseChair", 7, 7 }, { "chestWall", 12, 4 },
    { "airGlass", 15, 4 }, { "tapeTower", 15, 4 }, { "airTable", 16, 5 }, { "roseChair", 15, 7 },
    { "roseChair", 18, 6 }, { "roseChair", 18, 7 } },
  people = {
    person("OBJ_EVENT_GFX_POKE_MANIAC", 7, 7, "left",
      "You can hear us anywhere in JOHTO.\nTurn it on, and don't turn it off!"),
    person("OBJ_EVENT_GFX_WOMAN_1", 15, 3, "down",
      "When there's a lullaby on the radio,\nwild POKéMON fall asleep.", LOOKS),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio2", 2, 5, "right", 3,
      "Three years we waited for this! And\nyou, all alone…"),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio3", 9, 5, "down", 2,
      "We aren't bad all day long. We do what\nwe like, that's all."),
    S.foe("OBJ_EVENT_GFX_ROCKET_M", "radio4", 5, 2, "down", 3,
      "Our EXECUTIVES have a great plan for\nthis TOWER. I'd like to know which!"),
    S.foe("OBJ_EVENT_GFX_ROCKET_F", "radio5", 11, 6, "left", 3,
      "I was so bored up to now! I won't\nforget you."),
    person("OBJ_EVENT_GFX_POLICEMAN", 2, 2, "down", S.GUARD, { name = "guard", hidden = "TOWER_GUARD_OFF" }),
    person("OBJ_EVENT_GFX_POLICEMAN", 3, 2, "down", "Go up if you like! The DIRECTOR is\nhis old self again.",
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

local third = floor(3, { { 2, "DownLeft", 1 }, { 10, "UpRightPost", 2 }, { 17, "UpRight", 4 } }, {
  gates = { { "SHUTTER_OPEN", "goldShutter", 16, 3 } },
  things = { { "down2Right", 2, 0 }, { "floorBoard", 4, 0 }, { "window2on3", 5, 0 }, { "up4Right", 9, 0 },
    { "notePoster", 10, 0 }, { "window3on3", 12, 0 }, { "flowerBox", 12, 1 }, { "up4Left", 17, 0 },
    { "keySlot", 15, 3 }, { "paperDesk", 4, 3 }, { "tapeDesk", 8, 3 },
    { "blueChair", 4, 5 }, { "blueChair", 8, 5 }, { "screenDesk", 3, 6 }, { "screenDesk", 7, 6 },
    { "screenDesk", 11, 6 }, { "blueChair", 3, 8 }, { "blueChair", 7, 8 }, { "blueChair", 11, 8 },
    { "bladesPot", 1, 7 }, { "treePot", 14, 7 } },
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

local fourth = floor(4, { { 2, "UpLeft", 1 }, { 9, "DownRight", 2 }, { 14, "UpLeft", 2 }, { 17, "DownRight", 3 } }, {
  things = { { "up5Right", 2, 0 }, { "window3on4", 4, 0 }, { "goldBox", 4, 1 }, { "floorBoard", 8, 0 },
    { "down3Left", 9, 0 }, { "up5Right", 14, 0 }, { "ballPoster", 16, 0 }, { "down3Left", 17, 0 },
    { "tapeDesk", 6, 3 }, { "blueChair", 6, 5 }, { "paperDesk", 2, 5 },
    { "blueChair", 2, 7 }, { "screenDesk", 8, 5 }, { "blueChair", 8, 7 },
    { "airGlass", 15, 4 }, { "tapeTower", 15, 4 }, { "airTable", 16, 5 }, { "roseChair", 15, 7 },
    { "roseChair", 18, 6 }, { "roseChair", 18, 7 } },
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

local fifth = floor(5, { { 5, "DownRight", 1 }, { 12, "DownLeft", 3 } }, {
  things = { { "floorBoard", 1, 0 }, { "window2on5", 3, 0 }, { "down4Left", 5, 0 }, { "treeWall", 9, 1 },
    { "bladesWall", 10, 1 }, { "down4Left", 12, 0 }, { "notePosterLeft", 14, 0 }, { "starPoster", 16, 0 },
    { "recordWall2", 17, 0 }, { "paperDesk", 2, 3 },
    { "wineChair", 2, 5 }, { "bossDesk", 4, 4 }, { "wineChair", 5, 7 },
    { "longAirGlass", 9, 4 }, { "bigSpeaker", 9, 4 }, { "tapeTower", 11, 4 }, { "bigSpeaker", 15, 4 },
    { "airTable", 12, 5 }, { "roseChair", 11, 7 }, { "roseChair", 14, 6 }, { "roseChair", 14, 7 } },
  people = S.topPeople(),
  signs = {
    { 1, 1, "5F DIRECTOR'S OFFICE" }, { 14, 1, "5F STUDIO 1" }, { 16, 1, "5F STUDIO 1\nSilence, please!" },
    { 17, 2, S.RECORDS }, { 18, 2, S.RECORDS },
  },
  scenes = S.topScenes(),
})

return { first, second, third, fourth, fifth }
