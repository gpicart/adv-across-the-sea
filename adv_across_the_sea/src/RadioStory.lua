-- What is said and done in the RADIO TOWER: on a day like any other, while
-- TEAM ROCKET has it, and afterwards.  The variable RADIO says how far it is
-- (src/JohtoStory.lua).  The shows that give prizes are in
-- src/RadioPrizes.lua.
local RadioStory = {}

local OVER = 5 -- of RADIO: the TOWER is free again

local function say(words) return { "say", words } end

-- What somebody says before, during and after.
local function byDay(before, during, after)
  return { { "ifIs", "RADIO", 0, yes = before, no = { { "ifIs", "RADIO", OVER, yes = after, no = during } } } }
end
RadioStory.byDay = byDay

function RadioStory.foe(who, name, x, y, facing, sight, says)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, hidden = "RADIO_ROCKETS_OFF",
    talk = { say(says) } }
end

RadioStory.RECORDS = "Records, tapes, and the cries of a\nlot of POKéMON."

RadioStory.RECEPTION = byDay({ say("Welcome! The offices are upstairs,\nbut today only the second floor's\\lopen.") },
  { say("Hello. I'm so sorry, but there are no\nvisits today…\\p(Help us!)") },
  { say("Welcome! Thanks to you, all is well\nagain.") })

-- The three questions, and the RADIO for whoever gets them right.
local GIVEN = {
  say("Three out of three! For you, our\nprize…"),
  { "ifSet", "RADIO_GIVEN", yes = {
    say("Oh! But you have a RADIO already. Then\nit has to be this."),
    { "item", "ITEM_NUGGET", yes = { { "set", "QUIZ_WON" }, say("We're on the air all day long. Don't\nmiss us!") },
      no = { say("And no room for it! Come back later.") } },
  }, no = {
    { "got", "{PLAYER} received the RADIO!" },
    { "set", "RADIO_GIVEN" },
    { "set", "QUIZ_WON" },
    say("It's in your POKéPAD now. PROF. OAK\ntalks at any hour of the day."),
  } },
}

local function wrong(words) return { say(words .. "\nCome and try again!") } end

local QUESTIONS = {
  { "ask", "The first one! Are there POKéMON that\nonly come out at night?", yes = {
    { "ask", "Right! Now the second one. Is FALKNER\nthe LEADER of AZALEA TOWN?",
      yes = wrong("Oh, no! He's in VIOLET CITY."), no = {
        { "ask", "Very good! And the last one. Does KURT\nmake BALLS by hand?", yes = GIVEN,
          no = wrong("But he does, one by one!") } } },
  }, no = wrong("There are! Ever heard a HOOTHOOT?") },
}

RadioStory.QUIZ = {
  { "ifSet", "RADIO_ROCKETS_OFF", yes = {
    { "ifSet", "QUIZ_WON", yes = { say("Do you like our programs? They're on\nthe air all day long!") }, no = {
      { "ask", "Welcome! Three questions, and a prize\nif you know the answers. Shall we?",
        yes = QUESTIONS, no = { say("Another day, then!") } } } },
  }, no = { say("No questions today. They're the ones\nwho ask…") } },
}

RadioStory.GUARD = { say("Only those who work here go beyond\nthis point.\\p"
  .. "It wasn't like this before. Something\nis wrong with the DIRECTOR…") }

-- The third floor.

RadioStory.WORKER = byDay({}, { say("There are POKéMON on the air day and\nnight. We never stop.\\p"
    .. "Or that's how it was, up to today…") },
  { say("We're on the air day and night. I'll\ndo what I can not to fall asleep!") })

RadioStory.SUNNY = {
  { "ifSet", "SUNNY_DAY_GIVEN", yes = {
    say("You were great. Simply great!"),
  }, no = { { "ifIs", "RADIO", OVER, yes = {
    say("You did it! You're my hero!\\pThis is to thank you."),
    { "item", "ITEM_TM11" },
    { "set", "SUNNY_DAY_GIVEN" },
    say("It's SUNNY DAY. For a while, FIRE\nmoves are stronger."),
  }, no = { { "ifSet", "SHUTTER_OPEN", yes = {
    say("Is the DIRECTOR safe?"),
  }, no = {
    say("Their leader is behind the shutter.\\p"
      .. "The DIRECTOR has the key. He's on the\nfifth floor. Please, help him!"),
  } } } } } },
}

RadioStory.CARD_SLOT = {
  { "ifSet", "SHUTTER_OPEN", yes = {
    say("It's a slot for a card."),
  }, no = { { "ifItem", "ITEM_CARD_KEY", yes = {
    say("{PLAYER} put the CARD KEY into the\nslot."),
    { "sound", "SE_BREAKABLE_DOOR" },
    { "set", "SHUTTER_OPEN" },
    { "gates" },
  }, no = { say("It's a slot for a card. The shutter\nwon't move.") } } } },
}

-- The fourth floor.

RadioStory.MARY = {
  { "ifSet", "MARY_GAVE", yes = {
    say("MARY: Listen to me and PROF. OAK on\nPOKéMON TALK!"),
  }, no = { { "ifIs", "RADIO", OVER, yes = {
    say("MARY: Oh! It was you who saved us!\nTake this, please!"),
    { "item", "ITEM_SILK_SCARF" },
    { "set", "MARY_GAVE" },
    say("MARY: It's for a POKéMON that uses\nNORMAL moves."),
  }, no = { say("MARY: Why me? What did I do?\nMEOWTH, help me!") } } } },
}

function RadioStory.proton(x, y)
  return { "proton", x, y, "down", name = "proton", trainer = "proton", sight = 3, hidden = "RADIO_ROCKETS_OFF",
    talk = { say("PROTON: Every great plan has its\nstones on the road.\\p"
      .. "Do you think that you can stop us? We\nare many, and you're just one.") } }
end

-- The fifth floor.

-- PETREL dressed as the DIRECTOR.
local FALSE_DIRECTOR = {
  { "walk", "falseDirector", "look up", "!", "wait" },
  { "say", "DIRECTOR: Y-you… Did you come to save\nme?" },
  { "walk", "falseDirector", "left", "left", "left", "up", "up" },
  { "walk", "player", "look down" },
  { "song", "MUS_RG_ENCOUNTER_ROCKET" },
  { "say", "DIRECTOR: …Is that what you thought?\\pWrong! It's me!" },
  { "sound", "SE_M_SELF_DESTRUCT" },
  { "clear", "PETREL_OFF_TOWER" },
  { "leave", "falseDirector" },
  { "set", "FALSE_DIRECTOR_OFF" },
  { "appear", "petrel" },
  { "walk", "petrel", "look up", "wait" },
  { "say", "PETREL: Remember me? The office in\nMAHOGANY TOWN?\\p"
    .. "I made a good DIRECTOR, didn't I? That\nis how we got in so easily!\\p"
    .. "You want to know where the real one\nis? Beat me, and I'll tell you!" },
  { "fight", "petrel2", won = {
    { "say", "PETREL: All right, all right! I'll\ntell you.\\p"
      .. "The real DIRECTOR is in the WAREHOUSE,\nat the far end of the UNDERGROUND.\\p"
      .. "Here, the key. You won't get that far\nanyway!" },
  } },
  { "song", "MUS_RG_ROCKET_HIDEOUT" }, -- the TOWER is still theirs
  { "item", "ITEM_BASEMENT_KEY" },
  { "var", "RADIO", 2 },
}

-- ARCHER, who sees the player come in by the side of the glass.
local ARCHER = {
  { "song", "MUS_RG_ENCOUNTER_ROCKET" },
  { "walk", "archer", "look right", "!", "wait" },
  { "walk", "archer", "right", "right" },
  { "walk", "player", "look left" },
  { "say", "ARCHER: So you got this far. You must\nbe quite a TRAINER.\\p"
    .. "From here we call GIOVANNI, wherever\nhe is. He'll hear us, and come back.\\p"
    .. "And TEAM ROCKET will be again what it\nwas!\\p"
    .. "I won't let you spoil it." },
  { "walk", "ariana", "!", "left", "down", "down" },
  { "walk", "player", "look up", "wait" },
  { "say", "ARIANA: {PLAYER}, isn't it? In the\nhideout I went easy on you.\\p"
    .. "Not today. ARCHER, this one is for the\ntwo of us!" },
  { "walk", "player", "look left" },
  { "fight", "archer", won = {
    { "say", "ARIANA: You'll never understand how\ngreat TEAM ROCKET is. A pity.\\pBecause you are, too." },
    { "say", "ARCHER: So it was only a dream…\\p"
      .. "I wasn't the man for it, after all.\\p"
      .. "As GIOVANNI did three years ago, today\nI put an end to TEAM ROCKET.\\p"
      .. "Farewell." },
  } },
  { "walk", "player", "wait" },
  { "set", "RADIO_ROCKETS_OFF" },
  { "set", "PETREL_OFF_TOWER" },
  { "dark", { "leave", "archer" }, { "leave", "ariana" } },
  { "clear", "CITY_AWAY" },
  { "clear", "TOWER_GUARD_ASIDE_OFF" },
  { "var", "RADIO", OVER },
  { "song" },
  { "clear", "DIRECTOR_OFF_TOWER" },
  { "appear", "director" },
  { "sound", "SE_EXIT" },
  { "walk", "director", "right", "down", "right", "right", "right", "right", "down", "down" },
  { "walk", "player", "look up" },
  { "say", "DIRECTOR: {PLAYER}! You did it! The\nTOWER is free, and all of us, too.\\p"
    .. "And the POKéMON of the whole country.\nHow can I thank you?\\p"
    .. "This is small, but take it." },
  { "item", "ITEM_CLEAR_BELL" },
  { "ifSet", "RADIO_GIVEN", no = {
    say("DIRECTOR: And you don't have a RADIO?\nHow did you know, then? Here!"),
    { "got", "{PLAYER} received the RADIO!" },
    { "set", "RADIO_GIVEN" },
  } },
  { "say", "DIRECTOR: Before this TOWER there was\nan old one here, all creaks.\\p"
    .. "We found that bell when we dug.\\p"
    .. "They say that all kinds of POKéMON\nlived here once. Maybe it has to do\\lwith the TIN TOWER of ECRUTEAK.\\p"
    .. "Ah! I heard them whisper something\nabout that one…\\p"
    .. "I'd go and have a look, if I were you.\nI'll be in my office!" },
  { "walk", "director", "up", "up", "left", "left", "left", "left", "up", "left" },
  { "sound", "SE_EXIT" },
  { "leave", "director" },
  { "set", "DIRECTOR_OFF_TOWER" },
  { "clear", "DIRECTOR_OFF_OFFICE" },
}

local GLAD = { say("DIRECTOR: {PLAYER}! It's always good to\nsee you.\\pBe careful in the TIN TOWER.") }

-- Behind his desk he keeps something for Johto's CHAMPION.
local DIRECTOR = {
  { "ifSet", "LUGIA_MET", yes = {
    say("DIRECTOR: The sea around the WHIRL\nISLANDS is calm again. Was that you?"),
  }, no = { { "ifSet", "SILVER_WING_GIVEN", yes = {
    say("DIRECTOR: The sea around the WHIRL\nISLANDS has been noisy these days.\\p"
      .. "As if somebody down there were\nwaiting for you…"),
  }, no = { { "ifSet", "CHAMPION", yes = {
    say("DIRECTOR: {PLAYER}, our CHAMPION! We\nbroadcast every one of your battles.\\p"
      .. "A listener found this on the beach of\nOLIVINE, after a storm. She wants you\\lto have it."),
    { "item", "ITEM_SILVER_WING" },
    { "set", "SILVER_WING_GIVEN" },
    { "clear", "LUGIA_OFF_ISLANDS" },
    say("DIRECTOR: It shines like silver, and\nit hums when it's near the sea.\\p"
      .. "Sailors tell of a great POKéMON that\nsleeps under the WHIRL ISLANDS."),
  }, no = GLAD } } } } },
}

function RadioStory.topPeople()
  return {
    { "OBJ_EVENT_GFX_GENTLEMAN", 4, 7, "up", name = "falseDirector", hidden = "FALSE_DIRECTOR_OFF",
      talk = { say("DIRECTOR: …") } },
    { "petrel", 1, 5, "up", name = "petrel", hidden = "PETREL_OFF_TOWER", talk = {
      say("PETREL: They told me I was born for\nthe stage. And to lose…"),
    } },
    { "archer", 14, 6, "left", name = "archer", hidden = "RADIO_ROCKETS_OFF", talk = { say("ARCHER: …") } },
    { "ariana", 18, 3, "left", name = "ariana", hidden = "RADIO_ROCKETS_OFF", talk = {
      say("ARIANA: ARCHER is waiting for you.\nAnd so am I."),
    } },
    { "OBJ_EVENT_GFX_ROCKER", 14, 7, "left", name = "ben", hidden = "CITY_AWAY", talk = {
      say("BEN: Do you like our music?"),
    } },
    { "OBJ_EVENT_GFX_GENTLEMAN", 4, 7, "up", name = "directorSeated", hidden = "DIRECTOR_OFF_OFFICE", talk = DIRECTOR },
    { "OBJ_EVENT_GFX_GENTLEMAN", 12, 2, "down", name = "director", hidden = "DIRECTOR_OFF_TOWER",
      talk = { say("DIRECTOR: …") } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 9, 6, "down", name = "ball", hidden = "TOWER_ULTRA_BALL", found = "ITEM_ULTRA_BALL" },
  }
end

function RadioStory.topScenes()
  return {
    { cells = { { 1, 4 } }, var = "RADIO", is = 1, steps = FALSE_DIRECTOR },
    { cells = { { 17, 6 } }, var = "RADIO", is = 4, steps = ARCHER },
  }
end

return RadioStory
