-- The battles of Johto from Route 44 to the DRAGON'S DEN, which go on after
-- those of src/RadioFights.lua: what a row is, is written in
-- src/JohtoStory.lua.
local CLAIR = {
  id = "clair", name = "CLAIR", like = "LEADER", front = "clair", clever = true,
  party = { { "DRAGONAIR", 37, moves = { "THUNDER_WAVE", "SURF", "SLAM", "DRAGON_BREATH" } },
    { "DRAGONAIR", 37, moves = { "THUNDER_WAVE", "THUNDERBOLT", "SLAM", "DRAGON_BREATH" } },
    { "DRAGONAIR", 37, moves = { "THUNDER_WAVE", "ICE_BEAM", "SLAM", "DRAGON_BREATH" } },
    { "KINGDRA", 40, moves = { "SMOKESCREEN", "SURF", "HYPER_BEAM", "DRAGON_BREATH" } } },
  texts = { intro = "I'm CLAIR, the best in the world with\ndragons.\\p"
      .. "Not even the ELITE FOUR of the LEAGUE\nscare me!\\p"
      .. "Do you still want to battle me?\\p…All right. Let's do it!\\p"
      .. "I'm a LEADER, so I'll use all I have,\nwhoever you are!",
    defeat = "I lost? It can't be…\nThere's some mistake!" },
}

local function fight(id, like, party, intro, defeat, more)
  local row = { id = id, name = id:upper(), like = like, party = party, texts = { intro = intro, defeat = defeat } }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

return {
  fight("wilton", "FISHERMAN", { { "GOLDEEN", 23 }, { "GOLDEEN", 23 }, { "SEAKING", 25 } },
    "Aack! That POLIWAG got away because\nof you! Now what?", "Oh, forget it."),
  fight("edgar", "FISHERMAN",
    { { "REMORAID", 25, moves = { "LOCK_ON", "PSYBEAM", "AURORA_BEAM", "BUBBLE_BEAM" } },
      { "REMORAID", 25, moves = { "LOCK_ON", "PSYBEAM", "AURORA_BEAM", "BUBBLE_BEAM" } } },
    "I fish until I can't anymore, and I\nbattle until I drop!", "Hmmm…\nSomething's wrong."),
  fight("phil", "PSYCHIC", { { "NATU", 24, moves = { "LEER", "NIGHT_SHADE", "FUTURE_SIGHT", "CONFUSE_RAY" } },
      { "KADABRA", 26, moves = { "DISABLE", "PSYBEAM", "RECOVER", "FUTURE_SIGHT" } } },
    "Do you know the birds of legend?", "Whew! You're on fire."),
  fight("zach", "POKéMANIAC", { { "RHYHORN", 27 } },
    "I'd do anything for a POKéMON that\nnobody else has!", "Oooh, how I like\nyour POKéMON."),
  fight("vance", "BIRD KEEPER", { { "PIDGEOTTO", 25 }, { "PIDGEOTTO", 25 } },
    "Have you ever seen how a POKéMON\nflies when it's happy?", "Down we come…"),
  fight("allen", "COOLTRAINER", { { "CHARMELEON", 27, moves = { "FLAMETHROWER", "SMOKESCREEN", "RAGE", "SLASH" } } },
    "I can tell you're good. So am I, as\nyou're about to see!", "Tch! All of it, lost."),
  fight("cybil", "COOLTRAINER",
    { { "BUTTERFREE", 25, moves = { "CONFUSION", "SLEEP_POWDER", "WHIRLWIND", "GUST" } },
      { "BELLOSSOM", 25, moves = { "ABSORB", "STUN_SPORE", "ACID", "SOLAR_BEAM" } } },
    "You look strong. And whoever is good\nlooks for somebody strong.", "No, no!\nThis won't do.", { woman = true }),
  fight("mike", "COOLTRAINER", { { "DRAGONAIR", 37 } },
    "My chances of losing? Not even one\npercent!", "That's odd."),
  fight("paul", "COOLTRAINER", { { "DRATINI", 34 }, { "DRATINI", 34 }, { "DRATINI", 34 } },
    "Is this your first battle against\ndragons? I'll show you how tough\\lthey are!",
    "My dragon POKéMON\nlost?"),
  fight("lola", "COOLTRAINER", { { "DRATINI", 34 }, { "DRAGONAIR", 36 } },
    "Dragons are sacred. They're full of\nlife.\\pIf you aren't serious, you'll never\nbeat them.",
    "Well done!", { woman = true }),
  fight("cody", "COOLTRAINER", { { "HORSEA", 34 }, { "SEADRA", 36 } },
    "Not all of us use dragons, you know!", "Rats! If I only had\na dragon!"),
  fight("fran", "COOLTRAINER", { { "SEADRA", 37 } },
    "I can't let just anybody go by! CLAIR\nwould be furious with me!", "Oh, no… I lost…", { woman = true }),
  CLAIR,
  fight("darin", "COOLTRAINER", { { "DRAGONAIR", 37 } },
    "You! How dare you come in without\nbeing asked?", "S-strong!"),
  fight("cara", "COOLTRAINER", { { "HORSEA", 33 }, { "HORSEA", 33 }, { "SEADRA", 35 } },
    "You shouldn't be in here!", "Oh, dear! I lost!", { woman = true }),
  fight("leapia", "TWINS", { { "DRATINI", 35 }, { "DRATINI", 35 } },
    "LEA: It's somebody we don't know.\\pPIA: Who are you?", "LEA & PIA: Ouch!\nMeanie!",
    { name = "LEA & PIA", few = "LEA: One POKéMON is no fun.\\pPIA: Come back with two!" }),
}
