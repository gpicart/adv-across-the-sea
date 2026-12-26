-- The battles of Johto on Routes 45 and 46, which go on after those of
-- src/DragonFights.lua: what a row is, is written in src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat, woman)
  return { id = id, name = id:upper(), like = like, woman = woman, party = party,
    texts = { intro = intro, defeat = defeat } }
end

return {
  fight("erik", "HIKER", { { "MACHOP", 24 }, { "GRAVELER", 27 }, { "MACHOP", 27 } },
    "Be ready for anything on a road like\nthis! Let me see if you are.", "Whoa, there!\nI wasn't ready."),
  fight("michael", "HIKER", { { "GEODUDE", 25 }, { "GRAVELER", 25 }, { "GOLEM", 25 } },
    "Yo! You're in good shape!\\pI've got food, too. Let's fight, and\nthen let's eat!",
    "You've got more in\nyou than my bag!"),
  fight("parry", "HIKER", { { "ONIX", 29 } },
    "My POKéMON are heavy, and so am I!\nTry to push us off the road!", "Ahahah!\nI rolled down!"),
  fight("timothy", "HIKER", { { "DIGLETT", 27 }, { "DUGTRIO", 27 } },
    "Why do I climb? Because it's there!\nWhy do I battle? Because you are!", "You were here,\nall right!"),
  fight("kenji", "BLACK BELT", { { "MACHOKE", 28 } },
    "I train alone on this mountain!\nCome, be a part of my training!", "Waaargh!"),
  fight("ryan", "COOLTRAINER", { { "PIDGEOT", 25 }, { "ELECTABUZZ", 27 } },
    "What do you think matters most when\nyou raise a POKéMON?", "You have won my\nrespect."),
  fight("kelly", "COOLTRAINER", { { "MARILL", 27 }, { "WARTORTLE", 24 }, { "WARTORTLE", 24 } },
    "What's your plan for a battle?\\pIt isn't wise to hit with all you have\nevery time.",
    "Fine. I lost.", true),
  fight("bailey", "HIKER", { { "GEODUDE", 13 }, { "GEODUDE", 13 }, { "GEODUDE", 13 }, { "GEODUDE", 13 },
    { "GEODUDE", 13 } }, "All right! I'll show you what a team\nfrom the mountain can do!",
    "Mercy! You showed\nme instead!"),
  fight("ted", "CAMPER", { { "MANKEY", 17 } },
    "I'm raising a POKéMON, too! Will you\nbattle me?", "I came up short…"),
  fight("erin", "PICNICKER", { { "PONYTA", 16 }, { "PONYTA", 16 } },
    "I'm raising my POKéMON for a race!\nWill you battle us first?", "Oh, rats!"),
}
