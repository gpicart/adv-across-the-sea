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
  party = { { "SEEL", 37, moves = { "SCREECH", "ICY_WIND", "HEADBUTT", "REST" } },
    { "DEWGONG", 38, moves = { "HEADBUTT", "ICY_WIND", "REST", "AURORA_BEAM" } },
    { "PILOSWINE", 40, moves = { "ICY_WIND", "FURY_ATTACK", "MIST", "BLIZZARD" } } },
  texts = { intro = "POKéMON go through a lot in their\nlives, just as people do.\\p"
      .. "I'm old, and I've seen much, and\nsuffered much.\\p"
      .. "I was with POKéMON long before you\nwere born, so I don't lose easily.\\p"
      .. "I'm PRYCE, the TRAINER of winter.\nLet me show you what I mean!",
    defeat = "Ah… You impress me,\nyoung one." },
}

local PETREL = {
  id = "petrel", name = "PETREL", like = "TEAM ROCKET", title = "EXECUTIVE", front = "petrel", clever = true,
  party = { { "ZUBAT", 33 }, { "RATICATE", 34 }, { "KOFFING", 33 } },
  texts = { defeat = "I… I couldn't do\na thing…", victory = "GIOVANNI would be\nproud of me!" },
}

local ARIANA = {
  id = "ariana", name = "ARIANA", like = "TEAM ROCKET", title = "EXECUTIVE", front = "ariana", clever = true,
  beside = "helper", ally = "lanceBeside", -- src/DuoFights.lua
  party = { { "ARBOK", 33 }, { "GLOOM", 33 }, { "MURKROW", 35 } },
  texts = { defeat = "Tch… So you really\nare strong.", victory = "Did you learn your\nlesson, kid?" },
}

return {
  -- Route 42.
  fight("tully", ANGLER, { { "QWILFISH", 29 } },
    "Let me show you how strong the ones\nI've fished are!", "What?\nThat's not right!"),
  fight("benjamin", "HIKER", { { "DUGTRIO", 27 }, { "GRAVELER", 27 }, { "DUGTRIO", 28 } },
    "Aaah! It's good to be outside!\nI feel free!", "Gahahaha!"),
  fight("shane", MANIAC, { { "NIDORINA", 28 }, { "NIDORINO", 28 } },
    "Hey! This is my secret place!\nGet out of here!", "I should have used\nmy MOON STONE…"),
  -- Route 43.
  fight("ben", MANIAC, { { "SLOWBRO", 31 } },
    "I love POKéMON! That's why I have\nthem, and why I look for more!", "How could you do\nthis to me?"),
  fight("brent", MANIAC, { { "LICKITUNG", 31 } },
    "Hey! Have you got any rare POKéMON?", "Oh, my poor darlings!"),
  fight("ron", MANIAC, { { "NIDOKING", 31 } },
    "Can you believe it? Some guy with red\nhair laughed at my POKéMON!\\pMine are great!",
    "My NIDOKING was really\ngood out there!"),
  fight("marvin", ANGLER, { { "GYARADOS", 27 }, { "GYARADOS", 27 }, { "GYARADOS", 29 }, { "GYARADOS", 29 } },
    "Nothing's going right. Is it my rod?\nA battle, for a change!", "I lost, but I feel\nbetter already."),
  fight("tiffany", "PICNICKER", { { "CLEFAIRY", 31 } },
    "Are you going to the LAKE, too? Let's\nplay for a while!", "I played too much!"),
  fight("spencer", "CAMPER", { { "SANDSLASH", 30 }, { "SANDSLASH", 31 } },
    "There's so much to do with POKéMON!\nIt's super fun!", "Losing isn't fun\nat all…"),
  -- The LAKE OF RAGE.
  fight("andre", ANGLER, { { "GYARADOS", 33 } },
    "Let me battle with the one that I've\njust fished!", "I'm good with a rod,\nand only with a rod…"),
  fight("raymond", ANGLER, { { "MAGIKARP", 31 }, { "MAGIKARP", 31 }, { "MAGIKARP", 31 }, { "MAGIKARP", 31 } },
    "Whatever I do, I always catch the\nsame POKéMON…", "My line is\nall in knots…"),
  fight("aaron", COOL, { { "VENUSAUR", 32 }, { "CHARMELEON", 32 }, { "WARTORTLE", 32 } },
    "When two TRAINERS see each other,\nthey battle. That's our fate!", "Phew…\nThat was a good one."),
  fight("lois", COOL, { { "JUMPLUFF", 32 }, { "NINETALES", 32 } },
    "The red GYARADOS isn't here anymore?\nThen I came for nothing!\\pI know! Let's battle!",
    "Good for you!", nil, true),
  -- TEAM ROCKET's hideout.
  grunt("guard1", { { "RATICATE", 29 }, { "RATICATE", 29 }, { "RATICATE", 29 }, { "RATICATE", 29 } }, "",
    "I missed you!", nil, "Out! And don't\ncome back!"),
  grunt("guard2", { { "GOLBAT", 30 } }, "", "Both of us?!", nil, "I told you!\nThere's no way out!"),
  fight("jed", "SCIENTIST", { { "MAGNETON", 31 }, { "MAGNETON", 31 }, { "MAGNETON", 31 } },
    "This was a house of NINJA once. It's\nfull of tricks for people like you!", "I see…"),
  grunt("trapper", { { "VENONAT", 30 }, { "VENONAT", 30 } },
    "Are you feeling lucky? Go on, take\nanother step.\\pThe floor is full of TRAPS!", "KABOOM!"),
  grunt("sentry", { { "HYPNO", 30 }, { "GOLBAT", 30 } },
    "Doesn't the door open? Of course not!", "What? I lost?"),
  grunt("recruit", { { "GOLBAT", 29 }, { "GRIMER", 30 }, { "RATICATE", 30 } },
    "Oh, it's a kid. I don't like it, but\nyou've got to go.", "I knew I'd lose…", true),
  grunt("patrol", { { "GRIMER", 30 }, { "KOFFING", 30 } },
    "Halt! Who are you? Have you seen the\nstairs to the boss's room?", "Now I'll never\nget there…"),
  grunt("keeper1", { { "RATICATE", 30 } },
    "Do I know a password? Maybe I do. But\nI won't tell a weakling!", "All right! All right!"),
  grunt("keeper2", { { "ARBOK", 30 }, { "GLOOM", 30 } },
    "Hee hee hee! You want to fight me?\nYou're mad! But I like it.\\p"
      .. "Beat me, and I'll tell you one of the\npasswords!", "Hee hee hee!\nWell done!", true),
  fight("ross", "SCIENTIST", { { "KOFFING", 32 }, { "KOFFING", 32 } },
    "I was with SILPH, and now I do\nresearch for TEAM ROCKET.\\pA nosy kid like you needs a lesson!",
    "A small mistake of\nmine. That's all."),
  fight("mitch", "SCIENTIST", { { "DITTO", 33 } },
    "If POKéMON get hurt by our test, I\ndon't care at all.", "I'm good at thinking.\nNot at this."),
  PETREL,
  ARIANA,
  -- The GYM of Mahogany Town.
  fight("roxanne", COOL, { { "JYNX", 37 } },
    "Nobody slides like me! I won't lose!", "You slide better\nthan I do!", SKIER, true),
  fight("clarissa", COOL, { { "DEWGONG", 37 } },
    "Look how well I turn!", "No! You made me fall!", SKIER, true),
  fight("ronald", COOL, { { "DEWGONG", 34 }, { "DEWGONG", 35 }, { "DEWGONG", 34 } },
    "I'll freeze your POKéMON, and you\nwon't be able to do a thing!", "I'm the one who\ncouldn't do a thing.",
    BOARDER),
  fight("brad", COOL, { { "PILOSWINE", 36 }, { "PILOSWINE", 36 } },
    "The floor is slippery. Fun, isn't it?\nBut we aren't here to play!", "You see how serious\nwe are?", BOARDER),
  fight("douglas", COOL, { { "SHELLDER", 34 }, { "CLOYSTER", 35 }, { "SHELLDER", 34 } },
    "Do you want to know PRYCE's secret?\nBeat me first!", "All right,\nI'll tell you!", BOARDER),
  PRYCE,
}
