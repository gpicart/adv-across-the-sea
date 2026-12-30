-- JESSIE, JAMES and MEOWTH, who turn up in every region with a scheme of their
-- own (docs/dev/anime-plan.md): who they are, where they wait and what they
-- say.  src/RocketScenes.lua plays it.  A row of `meetings`:
--
--   at        where each of the three stands
--   facing    where they look and come from there; down if it is not said
--   walk      how many steps they come; one if it is not said
--   outside   under the sky, where they leave in their balloon
--   since     the region's flags that have to be set for them to be there
--   unless    the one that has not to be; without either, they always are
--   entrance  "balloon" or "disguise" (src/RocketEntrances.lua), and who
--             JAMES is dressed as; else they wait in sight
--   spots     the cells that start the scene, where they do not reach
--   instead   { x, y, trainer }: who was there in the region's game, who are
--             not; they count as beaten once these three are
--   ending    whose scene comes after, by their place in `instead`: a door
--   past      the region's flag of a save that has gone by already; one that
--             has beaten all of `instead` has too
--   var, hidden   numbers of our own: 0 while they wait, and the flag of
--             whoever is not on the map
--   teams     what each brings, { species, level }; three at most
local folder = (...):gsub("[^.]+$", "")
local RocketArt = require(folder .. "RocketArt")

local RocketTrio = {}

RocketTrio.MET = 0x2FF40 -- how many times the player has beaten them
RocketTrio.PERSON = { james = 142, meowth = 143, jessie = 144 } -- among the people of a map
RocketTrio.MEOWTH = "OBJ_EVENT_GFX_MEOWTH"

-- Somebody drawn here, as src/PersonSheets.lua takes them.
function RocketTrio.drawn(number, art)
  return { number = number, width = 32, front = art.front, views = art.walk.views, colors = art.walk.colors }
end

RocketTrio.PICTURES = { jessie = RocketTrio.drawn(19910, RocketArt.jessie),
  james = RocketTrio.drawn(19911, RocketArt.james) }

RocketTrio.NAMES = { jessie = "JESSIE", james = "JAMES" }

-- What they say first, by how many times the player has beaten them; the last
-- one from then on.  Any region can come first.
RocketTrio.greetings = {
  "JESSIE: Lock up your POKéMON and\nbolt every door!\\p"
    .. "JAMES: Count them tonight, for\ntomorrow there's more…\\p"
    .. "JESSIE: More for us, JAMES!\nLess for them!\\p"
    .. "JAMES: Oh. It rhymed, though.\\p"
    .. "JESSIE: I'm JESSIE!\nJAMES: And I'm JAMES!\\p"
    .. "MEOWTH: And I'm MEOWTH, who carries\nthe bags. Yes, I talk. Get over it!",
  "JESSIE: Lock up your POKéMON and…\nWait. I know that face.\\p"
    .. "JAMES: It's the kid who sent us\nflying! We landed on a tree.\\p"
    .. "MEOWTH: You two landed on a tree.\nI landed on a BEEDRILL.",
  "JESSIE: You again?!\nAre you following us?\\p"
    .. "JAMES: I think we're the ones who\nkeep standing in the way.\\p"
    .. "JESSIE: Whose side are you on?!",
  "JAMES: Oh, hello! We were just\ntalking about you.\\p"
    .. "JESSIE: We were NOT! We were\nplanning. In secret!\\p"
    .. "MEOWTH: The plan had your name on\nit, to be fair.",
  "MEOWTH: Hey, it's {PLAYER}!\nYou got taller.\\p"
    .. "JAMES: Are you eating well?\nYou look tired.\\p"
    .. "JESSIE: Stop asking! They're the\nenemy! …But are you?",
}

-- `spare`: who else JAMES brings when JESSIE has more (src/EvenTeams.lua).
RocketTrio.meetings = {
  {
    id = "moon", region = "kanto", map = "FR_MT_MOON_B2F",
    at = { james = { x = 12, y = 18 }, meowth = { x = 13, y = 18 }, jessie = { x = 14, y = 18 } },
    spots = { { x = 12, y = 20 }, { x = 13, y = 20 }, { x = 14, y = 20 } },
    instead = { { x = 12, y = 20, trainer = 351 } },
    past = "FLAG_GOT_FOSSIL_FROM_MT_MOON",
    var = 0x2FF41, hidden = 0x2F44,
    teams = {
      jessie = { { "EKANS", 12 }, { "MEOWTH", 12 } },
      james = { { "KOFFING", 13 } },
      spare = { "BELLSPROUT" },
    },
    texts = {
      hello = "JESSIE: The fossils of this cave\nbelong to TEAM ROCKET!\\p"
        .. "JAMES: As soon as we find them.\nWe've been going in circles…\\p"
        .. "JESSIE: You didn't have to say that!\nGet that kid!",
      defeat = { jessie = "Not the hair!\nAnything but the hair!",
        james = "I told you we should\nhave had lunch first!" },
      victory = { jessie = "Ha! Did you see that,\nJAMES? We won one!",
        james = "We won? Us?\nIs that allowed?" },
      won = "JESSIE: Beaten by a kid!\nJAMES, do something!\\p"
        .. "JAMES: KOFFING, SMOKESCREEN!\\p"
        .. "MEOWTH: Not in here, you two!\nThis cave is full of gas…",
      away = "You can hear them far away:\n“We'll be back for those fossiiils!”",
    },
  },
  {
    id = "hideout", region = "kanto", map = "FR_ROCKET_HIDEOUT_B4F",
    at = { james = { x = 16, y = 14 }, meowth = { x = 17, y = 14 }, jessie = { x = 18, y = 14 } },
    walk = 3, spots = { { x = 16, y = 19 }, { x = 17, y = 19 } },
    instead = { { x = 16, y = 14, trainer = 366 }, { x = 19, y = 14, trainer = 367 } }, ending = 1,
    past = "FLAG_HIDE_HIDEOUT_GIOVANNI",
    var = 0x2FF42, hidden = 0x2F45,
    teams = {
      jessie = { { "EKANS", 23 }, { "MEOWTH", 23 } },
      james = { { "KOFFING", 23 }, { "WEEPINBELL", 23 } },
      spare = { "GROWLITHE" },
    },
    texts = {
      hello = "JESSIE: Behind this door is the\nBOSS himself!\\p"
        .. "JAMES: We asked to guard it. The\nother two were happy to leave.\\p"
        .. "JESSIE: One good job, and he'll\nlearn our names at last!\\p"
        .. "MEOWTH: He used to call me his\nfavorite. Now he has a PERSIAN…\\p"
        .. "JESSIE: Nobody goes through! And\nyou're exactly nobody!",
      defeat = { jessie = "And the BOSS is\nlistening! Oh, no!",
        james = "Could you lose the next\none? As a favor?" },
      victory = { jessie = "BOSS! BOSS, did you\nhear that?",
        james = "He'll give us a raise!\nOr a salary!" },
      won = "JAMES: Maybe he didn't hear.\\p"
        .. "MEOWTH: The door is opening…\\p"
        .. "JESSIE: He heard! He heard!\nJAMES, get us out of here!",
      away = "You can hear them far away:\n“We quit before you fire uuus!”",
    },
  },
  {
    id = "tower", region = "kanto", map = "FR_POKEMON_TOWER_7F",
    at = { james = { x = 10, y = 10 }, meowth = { x = 11, y = 10 }, jessie = { x = 12, y = 10 } },
    spots = { { x = 10, y = 12 }, { x = 11, y = 12 }, { x = 12, y = 12 } },
    instead = { { x = 9, y = 10, trainer = 369 }, { x = 13, y = 8, trainer = 370 } },
    past = "FLAG_HIDE_TOWER_FUJI",
    var = 0x2FF43, hidden = 0x2F46,
    teams = {
      jessie = { { "ARBOK", 26 }, { "MEOWTH", 26 } },
      james = { { "WEEZING", 26 }, { "WEEPINBELL", 26 } },
      spare = { "GROWLITHE" },
    },
    texts = {
      hello = "JAMES: Shh! Not so loud. This is\na place to be quiet.\\p"
        .. "JESSIE: Our orders are that nobody\ntalks to the old man up there!\\p"
        .. "MEOWTH: He brought us tea. Twice.\nHe takes care of lost POKéMON.\\p"
        .. "JAMES: I was a lost child, too…\nIn a very big mansion.\\p"
        .. "JESSIE: No crying on duty!\nWe'll fight you. Quietly!",
      defeat = { jessie = "I want to scream, and I\ncan't! It's so unfair!",
        james = "Sorry, everybody.\nPlease go on resting." },
      victory = { jessie = "We won. Hooray.\n…Is that quiet enough?",
        james = "Shh! Celebrate\noutside, please." },
      won = "MEOWTH: Between us, kid: go and\ntake the old man home.\\p"
        .. "JESSIE: MEOWTH! Whose side…\nWhat's that cold thing on my neck?\\p"
        .. "JAMES: That's not me.\nI'm over here.",
      away = "You can hear them far away:\n“It was a GHOOOST!”",
    },
  },
  {
    id = "silph", region = "kanto", map = "FR_SILPH_CO_11F",
    at = { james = { x = 0, y = 12 }, meowth = { x = 1, y = 12 }, jessie = { x = 2, y = 12 } }, facing = "up",
    spots = { { x = 0, y = 10 }, { x = 1, y = 10 }, { x = 2, y = 10 } },
    instead = { { x = 2, y = 19, trainer = 391 } },
    past = "FLAG_HIDE_SILPH_ROCKETS",
    var = 0x2FF44, hidden = 0x2F47,
    teams = {
      jessie = { { "ARBOK", 32 }, { "LICKITUNG", 32 }, { "MEOWTH", 32 } },
      james = { { "WEEZING", 32 }, { "WEEPINBELL", 32 } },
      spare = { "GROWLITHE" },
    },
    texts = {
      hello = "JESSIE: The BOSS is in a meeting,\nand we're in charge of the hall!\\p"
        .. "JAMES: We're in charge of the\ncoffee. The hall was my idea.\\p"
        .. "JESSIE: He's about to get the ball\nthat never fails!\\p"
        .. "MEOWTH: And with one of those,\neven these two could catch one!\\p"
        .. "JESSIE: So you don't get in without\nan appointment!",
      defeat = { jessie = "Your appointment is…\nConfirmed!",
        james = "Careful! The coffee!\nIt's still hot!" },
      victory = { jessie = "The BOSS will see you\nnever!",
        james = "We take messages, if\nyou'd like to leave one." },
      won = "MEOWTH: Eleven floors up.\nWe're leaving by the lift, right?\\p"
        .. "JAMES: The coffee is on WEEZING.\nIs WEEZING meant to glow?\\p"
        .. "JESSIE: It's never the lift…",
      away = "You can hear them far away:\n“Cancel our three o'clooock!”",
    },
  },
  {
    id = "tunnel", region = "hoenn", map = "EM_ROUTE116", outside = true,
    at = { james = { x = 46, y = 12 }, meowth = { x = 47, y = 12 }, jessie = { x = 48, y = 12 } }, facing = "up",
    spots = { { x = 45, y = 10 }, { x = 46, y = 10 }, { x = 47, y = 10 }, { x = 48, y = 10 }, { x = 49, y = 10 } },
    since = { "FLAG_RECOVERED_DEVON_GOODS" }, past = "FLAG_DELIVERED_DEVON_GOODS",
    var = 0x2FF45, hidden = 0x2F48,
    teams = {
      jessie = { { "SEVIPER", 14 }, { "MEOWTH", 14 } },
      james = { { "CACNEA", 14 } },
      spare = { "CHIMECHO" },
    },
    texts = {
      hello = "JESSIE: Out of the way! We're here\nfor the famous talking WINGULL!\\p"
        .. "JAMES: PEEKO! We've walked since\nthis morning to steal her.\\p"
        .. "MEOWTH: The sailor just went by\nwith her. Somebody was faster!\\p"
        .. "JESSIE: In blue? With a bandanna?\nThey stole our robbery!\\p"
        .. "JAMES: And then you took her back,\nso that's you we should be mad at.",
      defeat = { jessie = "Robbed of a robbery and\nbeaten by a kid!",
        james = "CACNEA, no hugs now!\nOuch! Ouch!" },
      victory = { jessie = "At last, something went\nas planned!",
        james = "Good CACNEA!\n…Ouch! No hugs!" },
      won = "JESSIE: This sea air is bad for\nmy hair and for my luck.\\p"
        .. "MEOWTH: That WINGULL is looking at\nus. She's laughing.\\p"
        .. "JAMES: Is it me, or is the ground\ngetting smaller?",
      away = "You can hear them far away:\n“We'll take the next booooat!”",
    },
  },
  {
    id = "chimney", region = "hoenn", map = "EM_MT_CHIMNEY", outside = true,
    at = { james = { x = 9, y = 14 }, meowth = { x = 10, y = 14 }, jessie = { x = 11, y = 14 } }, facing = "up",
    spots = { { x = 10, y = 12 }, { x = 11, y = 12 }, { x = 12, y = 12 } },
    since = { "FLAG_DEFEATED_EVIL_TEAM_MT_CHIMNEY" }, past = "FLAG_BADGE04_GET",
    var = 0x2FF46, hidden = 0x2F49,
    teams = {
      jessie = { { "SEVIPER", 23 }, { "DUSTOX", 23 }, { "MEOWTH", 23 } },
      james = { { "CACNEA", 23 } },
      spare = { "CHIMECHO", "GYARADOS" },
    },
    texts = {
      hello = "JESSIE: Are they gone? The red\nones? The blue ones? All of them?\\p"
        .. "JAMES: We hid behind a rock until\nit was over. It was a warm rock.\\p"
        .. "MEOWTH: They left a METEORITE in\nthat machine. A star for free!\\p"
        .. "JESSIE: A rock from space! The\nBOSS will put it on his desk!\\p"
        .. "JAMES: And there you are, in the\nmiddle. As always.",
      defeat = { jessie = "I've got ash in my\nhair! ASH! In my HAIR!",
        james = "I'm melting, and it's\nnot only the volcano." },
      victory = { jessie = "Tremble, volcano!\nOh. It does. Stop!",
        james = "We won on top of a\nvolcano! Take a photo!" },
      won = "MEOWTH: The ground is shaking.\\p"
        .. "JAMES: Volcanoes do that before\nthey…\\p"
        .. "JESSIE: Don't you dare say it!",
      away = "You can hear them far away:\n“We only wanted a staaar!”",
    },
  },
  {
    id = "safari", region = "hoenn", map = "EM_ROUTE121", outside = true,
    at = { james = { x = 36, y = 7 }, meowth = { x = 37, y = 7 }, jessie = { x = 38, y = 7 } }, walk = 0,
    spots = { { x = 37, y = 8 }, { x = 38, y = 8 } },
    var = 0x2FF47, hidden = 0x2F4A,
    teams = {
      jessie = { { "SEVIPER", 32 }, { "DUSTOX", 32 }, { "MEOWTH", 32 } },
      james = { { "CACNEA", 32 }, { "CHIMECHO", 32 } },
      spare = { "GYARADOS" },
    },
    texts = {
      hello = "JAMES: ¥500 each! Who pays that\nto walk on grass?\\p"
        .. "JESSIE: Nobody pays! We'll say\nthat we're the gardeners.\\p"
        .. "MEOWTH: And me? I'm the one who\nneeds a ticket and a leash…\\p"
        .. "JESSIE: You're the lawn mower.\\p"
        .. "JAMES: Lend us ¥1,500, kid.\n…No? Then we'll have to insist!",
      defeat = { jessie = "Fine! We'll look at the\ngrass from out here!",
        james = "CHIMECHO, ring for\nsomebody. Anybody." },
      victory = { jessie = "Three for the SAFARI,\nplease!",
        james = "Keep the change!\nOh. There's no change." },
      won = "MEOWTH: The man at the door is\nlooking at us.\\p"
        .. "JAMES: He says he'll let us see\nthe park from above. For free!\\p"
        .. "JESSIE: From above?\nWhat do you mean, from abo…",
      away = "You can hear them far away:\n“What a lovely vieeew!”",
    },
  },
  {
    id = "tail", region = "johto", map = "JO_ROUTE_32", outside = true,
    at = { james = { x = 7, y = 73 }, meowth = { x = 8, y = 73 }, jessie = { x = 9, y = 73 } }, facing = "up",
    spots = { { x = 6, y = 71 }, { x = 7, y = 71 }, { x = 8, y = 71 }, { x = 9, y = 71 } },
    entrance = "disguise", disguise = "OBJ_EVENT_GFX_BALDING_MAN",
    past = "ROCKETS_GONE",
    var = 0x2FF48, hidden = 0x2F4B,
    teams = {
      jessie = { { "EKANS", 14 }, { "MEOWTH", 14 } },
      james = { { "KOFFING", 14 } },
      spare = { "BELLSPROUT" },
    },
    texts = {
      offer = "MAN: Psst! A SLOWPOKETAIL! Tasty,\nand good for you!\\p"
        .. "For you, only ¥1,000,000. Yes?",
      yes = "MAN: Yes?! JESSIE, somebody said\nyes! What do I do now?",
      no = "MAN: No? But I practised all day!\nJESSIE, it isn't working!",
      caught = "VOICE: JAMES! No real names when\nwe're in disguise, you fool!",
      behind = "MAN: Not from behind! The shop is on\nthe other side.",
      hello = "JESSIE: The finest tail in JOHTO,\nand you want to think about it?\\p"
        .. "JAMES: It's a carrot painted pink.\nBut it's a very good carrot.\\p"
        .. "MEOWTH: I painted it. With my paws!\nThat's worth half a million.\\p"
        .. "JESSIE: If this kid won't pay, we'll\ntake the POKéMON instead!",
      defeat = { jessie = "My finest work, chewed\nby somebody's POKéMON!",
        james = "KOFFING, no! You've\neaten the carrot!" },
      victory = { jessie = "Sold! And we keep\nthe tail!",
        james = "Would you like it\ngift-wrapped?" },
      won = "MEOWTH: In AZALEA the SLOWPOKE do\nlose their tails. It's not us!\\p"
        .. "JAMES: We'd never. Go and look, will\nyou? They have such nice faces.\\p"
        .. "JESSIE: Since when do we help?!\nTo the balloon!",
      away = "You can hear them far away:\n“No refuuunds!”",
    },
  },
  {
    id = "lake", region = "johto", map = "JO_LAKE_OF_RAGE", outside = true,
    at = { james = { x = 18, y = 37 }, meowth = { x = 19, y = 37 }, jessie = { x = 20, y = 37 } }, facing = "up",
    spots = { { x = 18, y = 35 }, { x = 19, y = 35 }, { x = 20, y = 35 }, { x = 21, y = 35 } },
    entrance = "balloon",
    since = { "RED_GYARADOS_GONE", "LANCE_OFF_LAKE" }, past = "HIDEOUT_GONE",
    var = 0x2FF49, hidden = 0x2F4C,
    teams = {
      jessie = { { "ARBOK", 34 }, { "MEOWTH", 34 }, { "WOBBUFFET", 34 } },
      james = { { "WEEZING", 34 }, { "WEEPINBELL", 34 } },
      spare = { "GROWLITHE" },
    },
    texts = {
      hello = "JESSIE: Is the one with the cape\ngone? And his DRAGONITE?\\p"
        .. "JAMES: I counted to a hundred, to\nbe sure. Twice.\\p"
        .. "MEOWTH: A red GYARADOS! The BOSS\nwould forgive us everything!\\p"
        .. "JAMES: There was only one, and that\nkid looks like they've met it.\\p"
        .. "JESSIE: Then we'll fish for another.\nAnd you're standing on our spot!",
      defeat = { jessie = "WOBBUFFET! Who told\nyou to come out?!",
        james = "WEEPINBELL! Not me!\nBite THEM, not me!" },
      victory = { jessie = "Red would suit me,\ndon't you think?",
        james = "We won by a lake!\nLet's have a picnic!" },
      won = "MEOWTH: Something is moving in the\nwater.\\p"
        .. "JAMES: Is it red?\\p"
        .. "JESSIE: It's blue. It's enormous.\nAnd it's looking at US!",
      away = "You can hear them far away:\n“It wasn't even reeed!”",
    },
  },
  {
    id = "radio", region = "johto", map = "JO_GOLDENROD_CITY", outside = true,
    at = { james = { x = 13, y = 20 }, meowth = { x = 14, y = 20 }, jessie = { x = 15, y = 20 } }, walk = 0,
    spots = { { x = 12, y = 21 }, { x = 13, y = 21 }, { x = 14, y = 21 }, { x = 15, y = 21 }, { x = 16, y = 21 } },
    unless = "RADIO_ROCKETS_OFF", past = "BASEMENT_OPEN",
    var = 0x2FF4A, hidden = 0x2F4D,
    teams = {
      jessie = { { "ARBOK", 38 }, { "MEOWTH", 38 }, { "WOBBUFFET", 38 } },
      james = { { "WEEZING", 38 }, { "VICTREEBEL", 38 } },
      spare = { "GROWLITHE" },
    },
    texts = {
      hello = "JESSIE: Tonight, on every radio of\nJOHTO: me!\\p"
        .. "JAMES: And me! We told them that\nwe're famous, and expected inside.\\p"
        .. "MEOWTH: And our own TEAM said that\nthere's no JESSIE on the list.\\p"
        .. "JESSIE: They don't know a star when\nthey're robbing with one!\\p"
        .. "JAMES: You can be our first fan. Or\nour first battle, live!",
      defeat = { jessie = "And now, some words\nfrom our sponsors…",
        james = "Cut! Cut! Can we do\nthat one again?" },
      victory = { jessie = "Thank you, JOHTO!\nGood night!",
        james = "Do you want it signed?\nI've got a pen." },
      won = "MEOWTH: That guard had his mike on.\nAll of JOHTO heard it!\\p"
        .. "JAMES: So GIOVANNI heard us lose?\\p"
        .. "JESSIE: He heard my VOICE! Quick,\nbefore they ask for more!",
      away = "You can hear them far away:\n“We're on the aiiir!”",
    },
  },
}

return RocketTrio
