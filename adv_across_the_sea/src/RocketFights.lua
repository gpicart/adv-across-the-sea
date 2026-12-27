-- The battles of Johto around Mahogany Town, which go on after those of
-- src/SeaFights.lua: what a row is, is written in src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat, title, woman)
  return { id = id, name = id:upper(), like = like, title = title, party = party, woman = woman,
    texts = { intro = intro, defeat = defeat } }
end

-- `boast` is what one says who has beaten the player, in a battle of a scene.
local function grunt(id, party, intro, defeat, woman, boast)
  local row = fight(id, "TEAM ROCKET", party, intro, defeat, nil, woman)
  row.name, row.texts.victory = "GRUNT", boast
  return row
end

local MANIAC, ANGLER, COOL = "POKéMANIAC", "FISHERMAN", "COOLTRAINER"
local SKIER, BOARDER = "SKIER", "BOARDER"

local PRYCE = {
  id = "pryce", name = "PRYCE", like = "LEADER", front = "pryce", clever = true,
  party = { { "SEEL", 27, moves = { "SCREECH", "ICY_WIND", "HEADBUTT", "REST" } },
    { "DEWGONG", 29, moves = { "HEADBUTT", "ICY_WIND", "REST", "AURORA_BEAM" } },
    { "PILOSWINE", 31, moves = { "ICY_WIND", "FURY_ATTACK", "MIST", "BLIZZARD" } } },
  texts = { intro = "POKéMON go through a lot in their\nlives, just as people do.\\p"
      .. "I'm old, and I've seen much, and\nsuffered much.\\p"
      .. "I was with POKéMON long before you\nwere born, so I don't lose easily.\\p"
      .. "I'm PRYCE, the TRAINER of winter.\nLet me show you what I mean!",
    defeat = "Ah… You impress me,\nyoung one." },
}

local PETREL = {
  id = "petrel", name = "PETREL", like = "TEAM ROCKET", title = "EXECUTIVE", front = "petrel", clever = true,
  party = { { "ZUBAT", 22 }, { "RATICATE", 24 }, { "KOFFING", 22 } },
  texts = { defeat = "I… I couldn't do\na thing…", victory = "GIOVANNI would be\nproud of me!" },
}

local ARIANA = {
  id = "ariana", name = "ARIANA", like = "TEAM ROCKET", title = "EXECUTIVE", front = "ariana", clever = true,
  beside = "helper", ally = "lanceBeside", -- src/DuoFights.lua
  party = { { "ARBOK", 23 }, { "GLOOM", 23 }, { "MURKROW", 25 } },
  texts = { defeat = "Tch… So you really\nare strong.", victory = "Did you learn your\nlesson, kid?" },
}

return {
  -- Route 42.
  fight("tully", ANGLER, { { "QWILFISH", 18 } },
    "Let me show you how strong the ones\nI've fished are!", "What?\nThat's not right!"),
  fight("benjamin", "HIKER", { { "DIGLETT", 14 }, { "GEODUDE", 14 }, { "DUGTRIO", 16 } },
    "Aaah! It's good to be outside!\nI feel free!", "Gahahaha!"),
  fight("shane", MANIAC, { { "NIDORINA", 16 }, { "NIDORINO", 16 } },
    "Hey! This is my secret place!\nGet out of here!", "I should have used\nmy MOON STONE…"),
  -- Route 43.
  fight("ben", MANIAC, { { "SLOWBRO", 19 } },
    "I love POKéMON! That's why I have\nthem, and why I look for more!", "How could you do\nthis to me?"),
  fight("brent", MANIAC, { { "LICKITUNG", 19 } },
    "Hey! Have you got any rare POKéMON?", "Oh, my poor darlings!"),
  fight("ron", MANIAC, { { "NIDOKING", 19 } },
    "Can you believe it? Some guy with red\nhair laughed at my POKéMON!\\pMine are great!",
    "My NIDOKING was really\ngood out there!"),
  fight("marvin", ANGLER, { { "MAGIKARP", 10 }, { "GYARADOS", 10 }, { "MAGIKARP", 15 }, { "GYARADOS", 15 } },
    "Nothing's going right. Is it my rod?\nA battle, for a change!", "I lost, but I feel\nbetter already."),
  fight("tiffany", "PICNICKER", { { "CLEFAIRY", 31 } },
    "Are you going to the LAKE, too? Let's\nplay for a while!", "I played too much!"),
  fight("spencer", "CAMPER", { { "SANDSHREW", 17 }, { "SANDSLASH", 19 } },
    "There's so much to do with POKéMON!\nIt's super fun!", "Losing isn't fun\nat all…"),
  -- The LAKE OF RAGE.
  fight("andre", ANGLER, { { "GYARADOS", 27 } },
    "Let me battle with the one that I've\njust fished!", "I'm good with a rod,\nand only with a rod…"),
  fight("raymond", ANGLER, { { "MAGIKARP", 22 }, { "MAGIKARP", 22 }, { "MAGIKARP", 22 }, { "MAGIKARP", 22 } },
    "Whatever I do, I always catch the\nsame POKéMON…", "My line is\nall in knots…"),
  fight("aaron", COOL, { { "IVYSAUR", 24 }, { "CHARMELEON", 24 }, { "WARTORTLE", 24 } },
    "When two TRAINERS see each other,\nthey battle. That's our fate!", "Phew…\nThat was a good one."),
  fight("lois", COOL, { { "SKIPLOOM", 25 }, { "NINETALES", 25 } },
    "The red GYARADOS isn't here anymore?\nThen I came for nothing!\\pI know! Let's battle!",
    "Good for you!", nil, true),
  -- TEAM ROCKET's hideout.
  grunt("guard1", { { "RATTATA", 16 }, { "RATTATA", 16 }, { "RATTATA", 16 }, { "RATTATA", 16 } }, "", "I missed you!",
    nil, "Out! And don't\ncome back!"),
  grunt("guard2", { { "GOLBAT", 18 } }, "", "Again?!", nil, "I told you!\nThere's no way out!"),
  fight("jed", "SCIENTIST", { { "MAGNEMITE", 20 }, { "MAGNEMITE", 20 }, { "MAGNEMITE", 20 } },
    "This was a house of NINJA once. It's\nfull of tricks for people like you!", "I see…"),
  grunt("trapper", { { "VENONAT", 18 }, { "VENONAT", 18 } },
    "Are you feeling lucky? Go on, take\nanother step.\\pThe floor is full of TRAPS!", "KABOOM!"),
  grunt("sentry", { { "DROWZEE", 17 }, { "ZUBAT", 19 } },
    "Doesn't the door open? Of course not!", "What? I lost?"),
  grunt("recruit", { { "ZUBAT", 16 }, { "GRIMER", 17 }, { "RATTATA", 18 } },
    "Oh, it's a kid. I don't like it, but\nyou've got to go.", "I knew I'd lose…", true),
  grunt("patrol", { { "GRIMER", 17 }, { "KOFFING", 18 } },
    "Halt! Who are you? Have you seen the\nstairs to the boss's room?", "Now I'll never\nget there…"),
  grunt("keeper1", { { "RATICATE", 19 } },
    "Do I know a password? Maybe I do. But\nI won't tell a weakling!", "All right! All right!"),
  grunt("keeper2", { { "EKANS", 18 }, { "GLOOM", 18 } },
    "Hee hee hee! You want to fight me?\nYou're mad! But I like it.\\p"
      .. "Beat me, and I'll tell you one of the\npasswords!", "Hee hee hee!\nWell done!", true),
  fight("ross", "SCIENTIST", { { "KOFFING", 22 }, { "KOFFING", 22 } },
    "I was with SILPH, and now I do\nresearch for TEAM ROCKET.\\pA nosy kid like you needs a lesson!",
    "A small mistake of\nmine. That's all."),
  fight("mitch", "SCIENTIST", { { "DITTO", 24 } },
    "If POKéMON get hurt by our test, I\ndon't care at all.", "I'm good at thinking.\nNot at this."),
  PETREL,
  ARIANA,
  -- The GYM of Mahogany Town.
  fight("roxanne", COOL, { { "JYNX", 28 } },
    "Nobody slides like me! I won't lose!", "You slide better\nthan I do!", SKIER, true),
  fight("clarissa", COOL, { { "DEWGONG", 28 } },
    "Look how well I turn!", "No! You made me fall!", SKIER, true),
  fight("ronald", COOL, { { "SEEL", 24 }, { "DEWGONG", 25 }, { "SEEL", 24 } },
    "I'll freeze your POKéMON, and you\nwon't be able to do a thing!", "I'm the one who\ncouldn't do a thing.",
    BOARDER),
  fight("brad", COOL, { { "SWINUB", 26 }, { "SWINUB", 26 } },
    "The floor is slippery. Fun, isn't it?\nBut we aren't here to play!", "You see how serious\nwe are?", BOARDER),
  fight("douglas", COOL, { { "SHELLDER", 24 }, { "CLOYSTER", 25 }, { "SHELLDER", 24 } },
    "Do you want to know PRYCE's secret?\nBeat me first!", "All right,\nI'll tell you!", BOARDER),
  PRYCE,
}
