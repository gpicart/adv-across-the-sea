-- The battles of Johto on Routes 27 and 26, which go on after those of
-- src/HillFights.lua: what a row is, is written in src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat, woman)
  return { id = id, name = id:upper(), like = like, woman = woman, party = party,
    texts = { intro = intro, defeat = defeat } }
end

return {
  fight("blake", "COOLTRAINER", { { "MAGNETON", 44 }, { "QUAGSIRE", 44 }, { "EXEGGCUTE", 44 } },
    "You look strong. That's reason enough\nfor a battle!", "Yow!"),
  fight("brian", "COOLTRAINER", { { "SANDSLASH", 46 } },
    "Hm? You're good, aren't you? I can\nsmell it.", "I knew it!"),
  fight("reena", "COOLTRAINER", { { "STARMIE", 44 }, { "NIDOQUEEN", 44 }, { "STARMIE", 44 } },
    "The wild POKéMON here are no joke. And\nneither am I!", "You're much too\nstrong!", true),
  fight("megan", "COOLTRAINER", { { "BULBASAUR", 44 }, { "IVYSAUR", 44 }, { "VENUSAUR", 44 } },
    "Hardly anybody comes this way. Are you\ntraining all alone?", "Oh! You really are\nstrong!", true),
  fight("gilbert", "PSYCHIC", { { "STARMIE", 43 }, { "EXEGGCUTE", 43 }, { "GIRAFARIG", 45 } },
    "Don't speak! Let me guess…\\pHmmm… You're on your way to the\nLEAGUE!", "You're too much for\nmy mind!"),
  fight("jose", "BIRD KEEPER", { { "FARFETCHD", 45 } },
    "Tweet, tweet! Tweeeet!", "Tweet…"),
  fight("jake", "COOLTRAINER", { { "PARASECT", 44 }, { "GOLDUCK", 46 } },
    "I'm getting ready for the LEAGUE. You\nwill do to warm up!", "I blew it!"),
  fight("gaven", "COOLTRAINER", { { "VICTREEBEL", 44 }, { "KINGLER", 44 }, { "FLAREON", 44 } },
    "A hard battle makes you strong. So\nlet's make it hard!", "Life is harder\nstill!"),
  fight("joyce", "COOLTRAINER", { { "PIKACHU", 46 }, { "BLASTOISE", 44 } },
    "Nobody gets this far by luck. I'll\nfight with all I have!", "No! I can't believe\nit!", true),
  fight("beth", "COOLTRAINER", { { "RAPIDASH", 46 } },
    "POKéMON aren't weapons. They're\nfriends for life.\\pI'll show you!", "My friend, you did\nyour best.", true),
  fight("richard", "PSYCHIC", { { "ESPEON", 46 } },
    "So many BADGES! But that's not what\nyou're after, is it?", "A good battle!"),
  fight("scott", "FISHERMAN", { { "QWILFISH", 43 }, { "QWILFISH", 43 }, { "SEAKING", 45 } },
    "I feel great today! I could beat the\nCHAMPION himself!", "No! Not now that I\nfelt so good!"),
}
