-- The battles of Johto when TEAM ROCKET takes the RADIO TOWER, and those of
-- the tunnel under Goldenrod City.  They go on after those of
-- src/RocketFights.lua: what a row is, is written in src/JohtoStory.lua.
local function fight(id, like, party, intro, defeat, more)
  local row = { id = id, name = id:upper(), like = like, party = party, texts = { intro = intro, defeat = defeat } }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

local MAN, WOMAN = { name = "GRUNT" }, { name = "GRUNT", woman = true }

local function rocket(id, party, intro, defeat, who)
  return fight(id, "TEAM ROCKET", party, intro, defeat, who or MAN)
end

local function chief(id, name, party, texts)
  return { id = id, name = name, like = "TEAM ROCKET", title = "EXECUTIVE", front = name:lower(), clever = true,
    party = party, texts = texts }
end

return {
  -- The tower, from the entrance to the fourth floor.
  rocket("radio1", { { "RATICATE", 24 }, { "RATICATE", 24 } },
    "GIOVANNI is going to hear us! Nobody\ngets in the way today!", "Ugh! Who are you?"),
  rocket("radio2", { { "GRIMER", 23 }, { "GRIMER", 23 }, { "MUK", 25 } },
    "We got ready for three years. We\naren't who we were!", "You're not from here,\nare you?"),
  rocket("radio3", { { "RATTATA", 21 }, { "RATTATA", 21 }, { "RATTATA", 23 }, { "RATTATA", 23 }, { "RATTATA", 23 } },
    "What fun it is to have a whole TOWER!\nAnd now you come to spoil it.", "Fun's over…"),
  rocket("radio4", { { "ZUBAT", 26 }, { "ZUBAT", 26 } },
    "Hey! Visits are over. For years, I\nthink!", "Then come in,\nif you must…"),
  rocket("radio5", { { "ARBOK", 26 } },
    "A kid? At last something to do!", "That was over quickly.", WOMAN),
  rocket("radio6", { { "KOFFING", 23 }, { "GRIMER", 23 }, { "ZUBAT", 23 }, { "RATTATA", 23 } },
    "Nobody goes past me. Those are my\norders!", "I let one past!"),
  rocket("radio7", { { "WEEZING", 26 } },
    "They laughed at us for three years.\nNow it's our turn!", "They'll go on laughing…"),
  rocket("radio8", { { "RATICATE", 24 }, { "KOFFING", 26 } },
    "The shutter opened? Then you have the\nKEY! Who gave it to you?", "He got away?\nImpossible!"),
  fight("marc", "SCIENTIST", { { "MAGNEMITE", 27 }, { "MAGNEMITE", 27 }, { "MAGNEMITE", 27 } },
    "Don't touch those buttons! The signal\ncan drive POKéMON mad, you know.", "Somebody turned me off!"),
  rocket("radio9", { { "ZUBAT", 22 }, { "GOLBAT", 24 }, { "GRIMER", 22 } },
    "They call me the wall of TEAM ROCKET.\nTry to get through!", "I crumbled!"),
  rocket("radio10", { { "EKANS", 21 }, { "ODDISH", 23 }, { "EKANS", 21 }, { "GLOOM", 24 } },
    "Isn't my face lovely? Look at it well.\nIt's the last thing you'll see!", "Oh! What a nerve!", WOMAN),
  fight("rich", "SCIENTIST", { { "PORYGON", 30 } },
    "With this TOWER our signal will reach\nevery POKéMON in the country!", "An error in my sums!"),
  chief("proton", "PROTON", { { "GOLBAT", 36 } }, {
    intro = "Stop! They call me the hardest one of\nTEAM ROCKET.\\pI won't let you take another step!",
    defeat = "Humph. You're good,\nfor a kid." }),
  chief("petrel2", "PETREL", { { "KOFFING", 30 }, { "KOFFING", 30 }, { "KOFFING", 30 }, { "WEEZING", 32 },
    { "KOFFING", 30 }, { "KOFFING", 30 } }, {
    defeat = "I… I got lost\nin my part!", victory = "What a performance!\nBravo, me!" }),
  chief("ariana2", "ARIANA", { { "ARBOK", 32 }, { "VILEPLUME", 32 }, { "MURKROW", 32 } }, {
    intro = "Do you remember me? In the hideout I\nwasn't alone, and I went easy on you.\\p"
      .. "Today it's me against you. Get ready!", defeat = "No! After all\nI've trained!" }),
  chief("archer", "ARCHER", { { "HOUNDOUR", 33 }, { "KOFFING", 33 }, { "HOUNDOOM", 35 } }, {
    defeat = "GIOVANNI… Forgive me.", victory = "Nobody can stop\nTEAM ROCKET now." }),
  -- The switch room and the warehouse.
  rocket("switch1", { { "RATTATA", 27 } },
    "Do you want to open the shutters? You\nwon't, unless you know the order!", "And I don't\nknow it myself!"),
  rocket("switch2", { { "MUK", 23 }, { "KOFFING", 23 }, { "RATTATA", 25 } },
    "Beat me, and I'll give you a hint\nabout those switches!", "All right, all right!"),
  rocket("switch3", { { "KOFFING", 24 }, { "MUK", 24 } },
    "Are you lost? There's no way out for\nyou here!", "You found one!"),
  rocket("switch4", { { "GLOOM", 25 }, { "GLOOM", 25 } },
    "How did you get as far as this? I'll\nhave to see to it myself!", "This can't be!", WOMAN),
  fight("duncan", "BURGLAR", { { "KOFFING", 23 }, { "MAGMAR", 25 }, { "KOFFING", 23 } },
    "Everything I can steal is mine! And\nI'll begin with you!", "Mercy!"),
  fight("eddie", "BURGLAR", { { "GROWLITHE", 26 }, { "KOFFING", 24 } },
    "They stopped building here. It's the\nbest place to look for treasure!", "Over there,\nthere's nothing!"),
  rocket("store1", { { "KOFFING", 25 }, { "KOFFING", 25 } },
    "You opened that door? And what about\nthose who were outside?", "They're all beaten?"),
  rocket("store2", { { "RATICATE", 24 }, { "GOLBAT", 24 } },
    "I've sworn it on GIOVANNI's name. You\nwon't come any closer!", "I broke my word!"),
  rocket("store3", { { "GRIMER", 26 }, { "WEEZING", 23 } },
    "Hyuck hyuck! I know you! You beat me\nin the hideout!", "Blast! Twice!"),
  -- The tunnel, on any day.
  fight("eric", "POKéMANIAC", { { "GRIMER", 11 }, { "GRIMER", 11 } },
    "They threw me out of the GAME CORNER,\nso I'm looking for somebody to beat!", "…Grumble…"),
  fight("teru", "POKéMANIAC", { { "MAGNEMITE", 7 }, { "VOLTORB", 11 }, { "MAGNEMITE", 7 }, { "MAGNEMITE", 9 } },
    "Do you think of the types when you\nfight? Without them you won't win!", "Did I get\nmy types wrong?"),
  fight("issac", "POKéMANIAC", { { "LICKITUNG", 12 } },
    "My POKéMON just had its hair cut!\nLook how strong it is now!", "Aiyee!"),
  fight("donald", "POKéMANIAC", { { "SLOWPOKE", 10 }, { "SLOWPOKE", 10 } },
    "I love all that's rare. And you, do\nyou like it too?", "That was rare, yes…"),
  {
    id = "silver4", name = "SILVER", class = "TRAINER_CLASS_RIVAL", front = "silver", clever = true,
    party = { { "GOLBAT", 30 }, { "MAGNEMITE", 28 }, { "HAUNTER", 30 }, { "SNEASEL", 32 },
      { "starter", 32, grown = { grass = 2, fire = 1, water = 2 } } },
    texts = { defeat = "…Why do I lose?", victory = "Now we're even." },
  },
}
