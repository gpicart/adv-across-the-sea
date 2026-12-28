-- The battles of Johto under Union Cave and in the RUINS OF ALPH, which go on
-- after those of src/LeagueFights.lua: what a row is, is written in
-- src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat, woman)
  return { id = id, name = id:upper(), like = like, woman = woman, party = party,
    texts = { intro = intro, defeat = defeat } }
end

return {
  fight("phillip", "HIKER", { { "GRAVELER", 29 }, { "GRAVELER", 29 }, { "GRAVELER", 29 } },
    "It's been a while since I saw anybody\ndown here! Come, don't be shy!", "Not shy at all,\nI see."),
  fight("leonard", "HIKER", { { "GRAVELER", 29 }, { "MACHOKE", 30 } },
    "What do you know! Somebody to laugh\nwith! Ha, ha, ha!", "Ha, ha…\nI lost."),
  fight("andrew", "POKéMANIAC", { { "MAROWAK", 29 }, { "MAROWAK", 29 } },
    "Shh! Who's there? I've been waiting\nfor something rare to come out!", "You scared it\naway for sure."),
  fight("calvin", "POKéMANIAC", { { "KANGASKHAN", 31 } },
    "I came all this way to do research.\nLet me study your POKéMON, too!", "So those are your\nresults."),
  fight("nick", "COOLTRAINER", { { "CHARMANDER", 31 }, { "SQUIRTLE", 31 }, { "BULBASAUR", 31 } },
    "Everybody battles in a way of their\nown. Let's see yours!", "I'd like to\nlearn yours."),
  fight("gwen", "COOLTRAINER", { { "EEVEE", 31 }, { "FLAREON", 28 }, { "VAPOREON", 28 }, { "JOLTEON", 28 } },
    "I train here on my own. Shall I show\nyou where it got me?", "It got me nowhere!\nWell, for now.", true),
  fight("emma", "COOLTRAINER", { { "POLIWHIRL", 32 } },
    "You came over the water? Then your\nPOKéMON must be good swimmers!", "Mine still has to\npractice.", true),
  fight("nathan", "PSYCHIC", { { "GIRAFARIG", 31 } },
    "The ruins are full of thoughts. And\nnow I hear yours, too.", "I didn't hear\nthat one coming."),
}
