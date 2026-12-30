-- The inside of the TIN TOWER: nine floors of boards over the dark, where
-- nobody hops back the way they came, and HO-OH on its roof.  SUICUNE waits
-- on the first one for who brings the CLEAR BELL; the folding screen before the
-- stairs opens with the RAINBOW WING.
local folder = (...):gsub("[^.]+$", "")
local RoomLetters = require(folder .. "RoomLetters")
local TinPlans = require(folder .. "TinPlans")
local SideStairs = require(folder .. "SideStairs")
local TinRoof = require(folder .. "TinRoof")

local TOWN, ROOF = "JO_ECRUTEAK_CITY", "JO_TIN_TOWER_ROOF"
local TOP, WIDE, SHAFT = 2, 16, { 7, 8 } -- rows of wall, cells, and where the shaft is
local RAN = 4 -- what GetBattleOutcome says of who left the battle

local function id(number) return ("JO_TIN_TOWER_%dF"):format(number) end

local LEAPS, DOOR = { "sound", "SE_WARP_OUT" }, { "sound", "SE_EXIT" }

local function say(words) return { "say", words } end

-- The bell brought EUSINE, too: he comes in by the door.
local EUSINES = { "song", "MUS_ENCOUNTER_INTENSE" }
local function eusineComes(words)
  return {
    { "var", "TIN_TOWER", 1 },
    { "set", "TIN_WATCHERS_OFF" },
    { "clear", "TIN_WISE_OFF" },
    { "clear", "EUSINE_OFF_TIN" },
    { "walk", "player", "look down" },
    EUSINES,
    DOOR,
    { "appear", "eusine" },
    { "walk", "eusine", "up", "look left", "!" },
    { "walk", "player", "look right" },
    words,
    say("I'll write it all down, every step.\nThank you, {PLAYER}. Farewell!"),
    { "walk", "eusine", "down" },
    DOOR,
    { "leave", "eusine" },
    { "song" },
  }
end

local FOUGHT = say("EUSINE: {PLAYER}! I ran all the way!\nThe bell called it, didn't it?\\p"
  .. "Ten years, and it was you that\nSUICUNE wanted to meet.\\p"
  .. "…I'm not even sad. I saw it stand\nand fight, as in the old stories!")

-- For who caught SUICUNE on Kanto's roads (src/OneOfEach.lua).
local ALREADY = say("EUSINE: {PLAYER}! I heard the bell!\nWhere is it? Where's SUICUNE?\\p"
  .. "…It's with you already? You met it\nacross the sea?\\p"
  .. "Ha ha ha! Ten years looking here, and\nit was travelling with you!")

local SUICUNE = {
  { "walk", "player", "look up" },
  LEAPS,
  { "walk", "suicune", "leap down", "wait", "wait" },
  say("SUICUNE looks at you.\nIt isn't going to run this time!"),
  { "cry", "SUICUNE" },
  { "wild", "SUICUNE", 40 },
  { "outcome" },
  { "ifAnswer", RAN, yes = { say("SUICUNE doesn't take its eyes off you."),
    LEAPS, { "walk", "suicune", "leap up", "look down" } },
    no = { { "leave", "suicune" }, unpack(eusineComes(FOUGHT)) } },
}

-- The three woke up in the other tower, and here they come together, but for
-- those that the player met on the roads for the last time.
local BEASTS = {
  { "walk", "player", "look up", "!" },
  { "ifSet", "RAIKOU_OFF_TIN", yes = {}, no = {
    LEAPS,
    { "walk", "raikou", "run right", "leap down" },
    { "walk", "player", "look left" },
    { "cry", "RAIKOU" },
    { "walk", "raikou", "look right", "wait", "wait" },
    LEAPS,
    { "walk", "raikou", "leap down", "leap right" },
    DOOR,
    { "leave", "raikou" },
  } },
  { "ifSet", "ENTEI_OFF_TIN", yes = {}, no = {
    LEAPS,
    { "walk", "entei", "run left", "leap down" },
    { "walk", "player", "look right" },
    { "cry", "ENTEI" },
    { "walk", "entei", "look left", "wait", "wait" },
    LEAPS,
    { "walk", "entei", "leap down", "leap left" },
    DOOR,
    { "leave", "entei" },
  } },
  { "ifSet", "SUICUNE_CAUGHT", yes = eusineComes(ALREADY), no = SUICUNE },
}

local ELDER = {
  { "ifSet", "HO_OH_MET", yes = {
    say("The whole city saw the rainbow over\nthe tower. We'll tell it for ages."),
  }, no = { { "ifSet", "RAINBOW_WING_GIVEN", yes = {
    say("The screen is open. Whoever waits up\nthere is waiting for you."),
  }, no = { { "ifSet", "CHAMPION", yes = {
    say("You came with the bell, SUICUNE met\nyou, and all JOHTO knows your name.\\p"
      .. "This feather fell on our roof when\nthe other tower burned. It's yours."),
    { "item", "ITEM_RAINBOW_WING" },
    { "set", "RAINBOW_WING_GIVEN" },
    { "clear", "HO_OH_OFF_ROOF" },
    { "sound", "SE_EXIT" },
    { "gates" },
    say("The screen opened by itself! Go up.\nThe climb is long, and it's yours."),
  }, no = {
    say("SUICUNE went looking for you. It must\nhave seen something.\\p"
      .. "Above us are eight floors, shut since\nthe fire. They open for a CHAMPION."),
  } } } } } },
}

-- As LUGIA's under the WHIRL ISLANDS.
local HO_OH = {
  say("Shaoooh!"),
  { "cry", "HO_OH" },
  { "wild", "HO_OH", 60 },
  { "outcome" },
  { "leave", "hoOh" },
  { "ifAnswer", RAN, yes = { { "clear", "HO_OH_OFF_ROOF" } }, no = { { "set", "HO_OH_MET" } } },
}

-- For who has HO-OH from another region, before its place on the roof.
local NOBODY = { { "ifSet", "HO_OH_MET", yes = {}, no = { { "ifSet", "HO_OH_CAUGHT", yes = {
  { "walk", "player", "look up" },
  say("Nobody is here. But where a great bird\nslept, the ashes are still warm…"),
  { "item", "ITEM_SACRED_ASH" },
  { "set", "HO_OH_MET" },
}, no = {} } } } }

-- For who saw it go over the road once (src/BirdShadow.lua).
local SHADOW = {
  say("The golden one left when it saw that\npeople and POKéMON were apart.\\p"
    .. "It looks for somebody who isn't."),
  { "ifSet", "BIRD_SHADOW_SEEN", yes = {
    say("…A shadow went over you once, on the\nroad. You looked up, didn't you?\\p"
      .. "I thought so. It had found you before\nyou ever heard of this tower."),
  }, no = {} },
}

local function sage(x, y, facing, name, hidden, talk)
  return { "sage", x, y, facing, name = name, hidden = hidden, talk = type(talk) == "string" and { say(talk) } or talk }
end

local function ball(x, y, flag, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", hidden = flag, found = item }
end

-- `ways`: { column, row, floor or map, which of its doors, way }.  Without a
-- `way` it is a plate; with one, stairs (src/SideStairs.lua).
local function floor(number, ways, more)
  local rows, doors = TinPlans[number], more.doors or {}
  local things = RoomLetters.of(rows, TOP, "boards", more.things or {})
  things[#things + 1] = { "shaft", SHAFT[1], SHAFT[2] }
  for _, way in ipairs(ways) do
    local kind = "pad"
    if way[5] then things[#things + 1], kind = SideStairs.at("tin", way[5], way[1], way[2]) end
    doors[#doors + 1] = { way[1], way[2], kind, to = type(way[3]) == "number" and id(way[3]) or way[3],
      at = way[4] }
  end
  return { id = id(number), mapType = 8, song = "MUS_RG_POKE_TOWER",
    room = { walls = "dojo", width = WIDE, height = #rows + TOP, tint = "tin" }, things = things, doors = doors,
    people = more.people or {}, signs = {}, buried = more.buried, scenes = more.scenes or {}, gates = more.gates,
    arrives = more.arrives }
end

local roofStairs, roofDoor = SideStairs.at("tin", "DownRight", 10, 12)

return {
  floor(1, { { 13, 5, 2, 2, "UpRightPost" } }, {
    things = { { "gymMat", 7, 17 } },
    doors = { { 7, 17, "down", to = TOWN, at = 12 }, { 8, 17, "down", to = TOWN, at = 12, aside = true } },
    gates = { { "RAINBOW_WING_GIVEN", "foldingScreen", 13, 4 } },
    people = {
      { "raikou", 5, 13, "down", name = "raikou", hidden = "RAIKOU_OFF_TIN" },
      { "suicune", 7, 13, "down", name = "suicune", hidden = "SUICUNE_OFF_TIN" },
      { "entei", 10, 13, "down", name = "entei", hidden = "ENTEI_OFF_TIN" },
      { "eusine", 8, 17, "up", name = "eusine", hidden = "EUSINE_OFF_TIN" },
      sage(3, 11, "down", "watcher1", "TIN_WATCHERS_OFF", "That bell… They heard it, all three!"),
      sage(12, 13, "left", "watcher2", "TIN_WATCHERS_OFF",
        "I've swept this floor for forty years.\nI never thought I'd see them."),
      sage(12, 8, "down", "watcher3", "TIN_WATCHERS_OFF", "Stand still, and let them choose."),
      sage(2, 4, "right", "wise1", "TIN_WISE_OFF",
        "There were two towers, and a bird on\neach. The silver one went to the sea."),
      sage(7, 3, "down", "elder", "TIN_WISE_OFF", ELDER),
      sage(12, 4, "left", "wise2", "TIN_WISE_OFF", SHADOW),
    },
    arrives = { { "ifSet", "SUICUNE_CAUGHT", yes = { { "set", "SUICUNE_OFF_TIN" } }, no = {} } },
    scenes = { { cells = { { 7, 16 } }, var = "TIN_TOWER", is = 0, steps = BEASTS },
      { cells = { { 8, 16 } }, var = "TIN_TOWER", is = 0, steps = { { "walk", "player", "left" }, unpack(BEASTS) } } },
  }),
  floor(2, { { 11, 16, 3, 1, "UpRight" }, { 8, 5, 1, 3, "DownLeft" } }, {}),
  floor(3, { { 8, 15, 2, 1, "DownLeft" }, { 14, 5, 4, 2, "UpRight" } }, {
    people = { ball(1, 16, "TIN_FULL_HEAL", "ITEM_FULL_HEAL") },
  }),
  floor(4, { { 1, 5, 5, 2, "UpLeft" }, { 14, 4, 3, 2, "DownRight" },
    { 1, 16, 5, 3, "UpLeft" }, { 14, 16, 5, 4, "UpRight" } }, {
    people = { ball(12, 12, "TIN_ULTRA_BALL", "ITEM_ULTRA_BALL"), ball(13, 16, "TIN_PP_UP", "ITEM_PP_UP"),
      ball(0, 14, "TIN_ESCAPE_ROPE", "ITEM_ESCAPE_ROPE") },
    buried = { { 9, 8, "ITEM_MAX_POTION", hidden = "TIN_HIDDEN_MAX_POTION" } },
  }),
  floor(5, { { 8, 16, 6, 2, "UpRightPost" }, { 1, 6, 4, 1, "DownLeft" }, { 1, 16, 4, 3, "DownLeft" },
    { 14, 16, 4, 4, "DownRight" } }, {
    people = { ball(7, 11, "TIN_RARE_CANDY", "ITEM_RARE_CANDY") },
    buried = { { 14, 17, "ITEM_FULL_RESTORE", hidden = "TIN_HIDDEN_FULL_RESTORE" },
      { 1, 17, "ITEM_CARBOS", hidden = "TIN_HIDDEN_CARBOS" } },
  }),
  floor(6, { { 0, 12, 7, 1, "UpRightPost" }, { 8, 16, 5, 1, "DownRight" } }, {
    people = { ball(6, 10, "TIN_MAX_POTION", "ITEM_MAX_POTION") },
  }),
  floor(7, { { 1, 11, 6, 1, "DownLeft" }, { 8, 17, 8, 1 }, { 10, 9, 7, 4 }, { 6, 5, 7, 3 }, { 4, 11, 9, 5 } }, {
    people = { ball(14, 3, "TIN_MAX_REVIVE", "ITEM_MAX_REVIVE") },
  }),
  floor(8, { { 0, 7, 7, 2 }, { 0, 13, 9, 1 }, { 14, 9, 9, 2 }, { 8, 5, 9, 3 }, { 12, 17, 9, 6 }, { 4, 11, 9, 7 } }, {
    people = { ball(5, 15, "TIN_NUGGET", "ITEM_NUGGET"), ball(9, 8, "TIN_MAX_ELIXIR", "ITEM_MAX_ELIXIR"),
      ball(1, 3, "TIN_FULL_RESTORE", "ITEM_FULL_RESTORE") },
  }),
  floor(9, { { 10, 5, 8, 2 }, { 0, 7, 8, 3 }, { 10, 9, 8, 4 }, { 5, 10, ROOF, 1, "UpLeftPost" }, { 14, 9, 7, 5 },
    { 4, 15, 8, 5 }, { 6, 15, 8, 6 } }, { people = { ball(7, 3, "TIN_HP_UP", "ITEM_HP_UP") } }),
  {
    id = ROOF, mapType = 8, song = "MUS_RG_POKE_TOWER",
    room = { walls = "dojo", width = TinRoof.WIDE, height = TinRoof.HIGH },
    things = { { "tinRoof", 0, 0 }, roofStairs },
    doors = { { 10, 12, roofDoor, to = id(9), at = 4 } },
    people = { { "OBJ_EVENT_GFX_HO_OH", 11, 5, "down", name = "hoOh", hidden = "HO_OH_OFF_ROOF", talk = HO_OH } },
    signs = {},
    arrives = { { "ifSet", "HO_OH_CAUGHT", yes = { { "set", "HO_OH_OFF_ROOF" } }, no = {} } },
    scenes = { { cells = { { 10, 7 }, { 11, 7 } }, var = "GYM_FLOOR", is = 0, steps = NOBODY } },
  },
}
