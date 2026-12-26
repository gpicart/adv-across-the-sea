-- The battles of Johto on Routes 27 and 26, which go on after those of
-- src/HillFights.lua: what a row is, is written in src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat, woman)
  return { id = id, name = id:upper(), like = like, woman = woman, party = party,
    texts = { intro = intro, defeat = defeat } }
end

return {
  fight("blake", "COOLTRAINER", { { "MAGNETON", 33 }, { "QUAGSIRE", 31 }, { "EXEGGCUTE", 31 } },
    "You look strong. That's reason enough\nfor a battle!", "Yow!"),
  fight("brian", "COOLTRAINER", { { "SANDSLASH", 35 } },
    "Hm? You're good, aren't you? I can\nsmell it.", "I knew it!"),
  fight("reena", "COOLTRAINER", { { "STARMIE", 31 }, { "NIDOQUEEN", 33 }, { "STARMIE", 31 } },
    "The wild POKéMON here are no joke. And\nneither am I!", "You're much too\nstrong!", true),
  fight("megan", "COOLTRAINER", { { "BULBASAUR", 32 }, { "IVYSAUR", 32 }, { "VENUSAUR", 32 } },
    "Hardly anybody comes this way. Are you\ntraining all alone?", "Oh! You really are\nstrong!", true),
  fight("gilbert", "PSYCHIC", { { "STARMIE", 30 }, { "EXEGGCUTE", 30 }, { "GIRAFARIG", 34 } },
    "Don't speak! Let me guess…\\pHmmm… You're on your way to the\nLEAGUE!", "You're too much for\nmy mind!"),
  fight("jose", "BIRD KEEPER", { { "FARFETCHD", 34 } },
    "Tweet, tweet! Tweeeet!", "Tweet…"),
  fight("jake", "COOLTRAINER", { { "PARASECT", 33 }, { "GOLDUCK", 35 } },
    "I'm getting ready for the LEAGUE. You\nwill do to warm up!", "I blew it!"),
  fight("gaven", "COOLTRAINER", { { "VICTREEBEL", 32 }, { "KINGLER", 32 }, { "FLAREON", 32 } },
    "A hard battle makes you strong. So\nlet's make it hard!", "Life is harder\nstill!"),
  fight("joyce", "COOLTRAINER", { { "PIKACHU", 36 }, { "BLASTOISE", 32 } },
    "Nobody gets this far by luck. I'll\nfight with all I have!", "No! I can't believe\nit!", true),
  fight("beth", "COOLTRAINER", { { "RAPIDASH", 36 } },
    "POKéMON aren't weapons. They're\nfriends for life.\\pI'll show you!", "My friend, you did\nyour best.", true),
  fight("richard", "PSYCHIC", { { "ESPEON", 36 } },
    "So many BADGES! But that's not what\nyou're after, is it?", "A good battle!"),
  fight("scott", "FISHERMAN", { { "QWILFISH", 30 }, { "QWILFISH", 30 }, { "SEAKING", 34 } },
    "I feel great today! I could beat the\nCHAMPION himself!", "No! Not now that I\nfelt so good!"),
}
