-- The battles of Johto on Routes 45 and 46, which go on after those of
-- src/DragonFights.lua: what a row is, is written in src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat, woman)
  return { id = id, name = id:upper(), like = like, woman = woman, party = party,
    texts = { intro = intro, defeat = defeat } }
end

return {
  fight("erik", "HIKER", { { "MACHOKE", 40 }, { "GRAVELER", 41 }, { "MACHOKE", 41 } },
    "Be ready for anything on a road like\nthis! Let me see if you are.", "Whoa, there!\nI wasn't ready."),
  fight("michael", "HIKER", { { "GEODUDE", 40 }, { "GRAVELER", 40 }, { "GOLEM", 40 } },
    "Yo! You're in good shape!\\pI've got food, too. Let's fight, and\nthen let's eat!",
    "You've got more in\nyou than my bag!"),
  fight("parry", "HIKER", { { "ONIX", 42 } },
    "My POKéMON are heavy, and so am I!\nTry to push us off the road!", "Ahahah!\nI rolled down!"),
  fight("timothy", "HIKER", { { "DIGLETT", 41 }, { "DUGTRIO", 41 } },
    "Why do I climb? Because it's there!\nWhy do I battle? Because you are!", "You were here,\nall right!"),
  fight("kenji", "BLACK BELT", { { "MACHOKE", 42 } },
    "I train alone on this mountain!\nCome, be a part of my training!", "Waaargh!"),
  fight("ryan", "COOLTRAINER", { { "PIDGEOT", 40 }, { "ELECTABUZZ", 41 } },
    "What do you think matters most when\nyou raise a POKéMON?", "You have won my\nrespect."),
  fight("kelly", "COOLTRAINER", { { "MARILL", 41 }, { "BLASTOISE", 40 }, { "BLASTOISE", 40 } },
    "What's your plan for a battle?\\pIt isn't wise to hit with all you have\nevery time.",
    "Fine. I lost.", true),
  fight("bailey", "HIKER", { { "GRAVELER", 25 }, { "GRAVELER", 25 }, { "GRAVELER", 25 }, { "GRAVELER", 25 },
    { "GRAVELER", 25 } }, "All right! I'll show you what a team\nfrom the mountain can do!",
    "Mercy! You showed\nme instead!"),
  fight("ted", "CAMPER", { { "PRIMEAPE", 28 } },
    "I'm raising a POKéMON, too! Will you\nbattle me?", "I came up short…"),
  fight("erin", "PICNICKER", { { "PONYTA", 27 }, { "PONYTA", 27 } },
    "I'm raising my POKéMON for a race!\nWill you battle us first?", "Oh, rats!"),
}
