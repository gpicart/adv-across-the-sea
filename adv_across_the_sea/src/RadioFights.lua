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

local function chief(id, name, party, texts, beside)
  return { id = id, name = name, like = "TEAM ROCKET", title = "EXECUTIVE", front = name:lower(), clever = true,
    party = party, texts = texts, beside = beside }
end

return {
  -- The tower, from the entrance to the fourth floor.
  rocket("radio1", { { "RATICATE", 35 }, { "RATICATE", 35 } },
    "GIOVANNI is going to hear us! Nobody\ngets in the way today!", "Ugh! Who are you?"),
  rocket("radio2", { { "GRIMER", 35 }, { "GRIMER", 35 }, { "MUK", 36 } },
    "We got ready for three years. We\naren't who we were!", "You're not from here,\nare you?"),
  rocket("radio3", { { "RATTATA", 34 }, { "RATTATA", 34 }, { "RATTATA", 35 }, { "RATTATA", 35 }, { "RATTATA", 35 } },
    "What fun it is to have a whole TOWER!\nAnd now you come to spoil it.", "Fun's over…"),
  rocket("radio4", { { "ZUBAT", 36 }, { "ZUBAT", 36 } },
    "Hey! Visits are over. For years, I\nthink!", "Then come in,\nif you must…"),
  rocket("radio5", { { "ARBOK", 36 } },
    "A kid? At last something to do!", "That was over quickly.", WOMAN),
  rocket("radio6", { { "WEEZING", 35 }, { "GRIMER", 35 }, { "ZUBAT", 35 }, { "RATTATA", 35 } },
    "Nobody goes past me. Those are my\norders!", "I let one past!"),
  rocket("radio7", { { "WEEZING", 36 } },
    "They laughed at us for three years.\nNow it's our turn!", "They'll go on laughing…"),
  rocket("radio8", { { "RATICATE", 35 }, { "WEEZING", 36 } },
    "The shutter opened? Then you have the\nKEY! Who gave it to you?", "He got away?\nImpossible!"),
  fight("marc", "SCIENTIST", { { "MAGNETON", 37 }, { "MAGNETON", 37 }, { "MAGNETON", 37 } },
    "Don't touch those buttons! The signal\ncan drive POKéMON mad, you know.", "Somebody turned me off!"),
  rocket("radio9", { { "ZUBAT", 34 }, { "GOLBAT", 35 }, { "GRIMER", 34 } },
    "They call me the wall of TEAM ROCKET.\nTry to get through!", "I crumbled!"),
  rocket("radio10", { { "ARBOK", 34 }, { "ODDISH", 35 }, { "ARBOK", 34 }, { "GLOOM", 35 } },
    "Isn't my face lovely? Look at it well.\nIt's the last thing you'll see!", "Oh! What a nerve!", WOMAN),
  fight("rich", "SCIENTIST", { { "PORYGON", 38 } },
    "With this TOWER our signal will reach\nevery POKéMON in the country!", "An error in my sums!"),
  chief("proton", "PROTON", { { "GOLBAT", 40 } }, {
    intro = "You! The one from the SLOWPOKE WELL!\nI told you I wouldn't forget.\\p"
      .. "There's no KURT to help you here. You\nwon't take another step!",
    defeat = "Humph. Twice…\nand by a kid!" }),
  chief("petrel2", "PETREL", { { "WEEZING", 37 }, { "WEEZING", 37 }, { "WEEZING", 37 }, { "WEEZING", 39 },
    { "WEEZING", 37 }, { "WEEZING", 37 } }, {
    defeat = "I… I got lost\nin my part!", victory = "What a performance!\nBravo, me!" }),
  chief("ariana2", "ARIANA", { { "ARBOK", 39 }, { "VILEPLUME", 39 }, { "MURKROW", 39 } }, {
    defeat = "No! After all\nI've trained!", victory = "Now you know what\nTEAM ROCKET is!" }),
  chief("archer", "ARCHER", { { "HOUNDOUR", 39 }, { "WEEZING", 39 }, { "HOUNDOOM", 41 } }, {
    defeat = "GIOVANNI… Forgive me.", victory = "Nobody can stop\nTEAM ROCKET now." }, "ariana2"),
  -- The switch room and the warehouse.
  rocket("switch1", { { "RATTATA", 37 } },
    "Do you want to open the shutters? You\nwon't, unless you know the order!", "And I don't\nknow it myself!"),
  rocket("switch2", { { "MUK", 34 }, { "KOFFING", 34 }, { "RATTATA", 36 } },
    "Beat me, and I'll give you a hint\nabout those switches!", "All right, all right!"),
  rocket("switch3", { { "WEEZING", 35 }, { "MUK", 35 } },
    "Are you lost? There's no way out for\nyou here!", "You found one!"),
  rocket("switch4", { { "GLOOM", 36 }, { "GLOOM", 36 } },
    "How did you get as far as this? I'll\nhave to see to it myself!", "This can't be!", WOMAN),
  fight("duncan", "BURGLAR", { { "KOFFING", 34 }, { "MAGMAR", 36 }, { "KOFFING", 34 } },
    "Everything I can steal is mine! And\nI'll begin with you!", "Mercy!"),
  fight("eddie", "BURGLAR", { { "GROWLITHE", 36 }, { "WEEZING", 35 } },
    "They stopped building here. It's the\nbest place to look for treasure!", "Over there,\nthere's nothing!"),
  rocket("store1", { { "WEEZING", 36 }, { "WEEZING", 36 } },
    "You opened that door? And what about\nthose who were outside?", "They're all beaten?"),
  rocket("store2", { { "RATICATE", 35 }, { "GOLBAT", 35 } },
    "I've sworn it on GIOVANNI's name. You\nwon't come any closer!", "I broke my word!"),
  rocket("store3", { { "GRIMER", 36 }, { "WEEZING", 34 } },
    "Hyuck hyuck! I know you! You beat me\nin the hideout!", "Blast! Twice!"),
  -- The tunnel, on any day.
  fight("eric", "POKéMANIAC", { { "GRIMER", 19 }, { "GRIMER", 19 } },
    "They threw me out of the GAME CORNER,\nso I'm looking for somebody to beat!", "…Grumble…"),
  fight("teru", "POKéMANIAC", { { "MAGNEMITE", 17 }, { "VOLTORB", 19 }, { "MAGNEMITE", 17 }, { "MAGNEMITE", 18 } },
    "Do you think of the types when you\nfight? Without them you won't win!", "Did I get\nmy types wrong?"),
  fight("issac", "POKéMANIAC", { { "LICKITUNG", 20 } },
    "My POKéMON just had its hair cut!\nLook how strong it is now!", "Aiyee!"),
  fight("donald", "POKéMANIAC", { { "SLOWPOKE", 19 }, { "SLOWPOKE", 19 } },
    "I love all that's rare. And you, do\nyou like it too?", "That was rare, yes…"),
  {
    id = "silver4", name = "SILVER", class = "TRAINER_CLASS_RIVAL", front = "silver", clever = true,
    party = { { "GOLBAT", 38 }, { "MAGNETON", 37 }, { "HAUNTER", 38 }, { "SNEASEL", 40 },
      { "starter", 40, grown = 2 } },
    texts = { defeat = "…Why do I lose?", victory = "Now we're even." },
  },
}
