-- Who calls the player as the story goes on, when, and what they say.  The
-- first row that may ring is the one that does (src/Calls.lua).  The trainers
-- who call are not here (src/Rematches.lua), nor are Emerald's calls: it picks
-- its own.
--
--   id        its name in the save, never changed once it is out
--   name      who calls, as the tab of the box says it
--   region    where the player has to be: "kanto", "hoenn" or "johto"
--   anywhere  it rings in the other regions too
--   flags     flags that have to be set, by the names of the region's game or, in
--             Johto, of its story
--   without   flags that must not be
--   badges    how many of the region's, at least
--   most      and at most: a save that is further on does not hear old news
--   league    its League was won
--   days      of the week, as { "tuesday" }
--   hours     from one to the one before the other, as { 6, 18 }; { 20, 4 }
--             goes past midnight
--   map       only on this one
--   sells     the house that it tells of, by the flag that says it is bought:
--             it rings only until then (src/OwnHomes.lua)
--   tells     what it tells, when somebody else may call to say the same: only
--             the first one does
--   daily     it may ring again on another day; without it, once in a save
--   contact   who it is in the PHONE (src/PhoneContacts.lua): it rings only
--             when the player has the number
--   waits     where ATLAS has to be waiting (MapmakerVoyage:news)
--   met       whether the player has to know ATLAS, or not to know him yet
--   ashore    only until the player's first trip on the boat
--   beyond    only while the LEAGUE of another region is still to be won
--   needs     something of another mod that has to be on: "newTMs", those that
--             Advance Movesets puts in the MARTS (its src/TmShops.lua); or
--             "gsBall", that PROF. OAK has it for the player (src/GsBall.lua);
--             or "rocket", that JESSIE has lost her number (src/RocketRematch.lua);
--             or "criticals", once Advance Battle's critical captures can come out
--   radio     the call gives the RADIO, to whoever has none
--   soon      it rings as soon as the player is outside, without the steps
--             that the others wait: what a BADGE or a gift just opened
--   words     the lines, two a page, with \n, \\p and \\l as every text here
--   elsewhere what a MOM says instead when she is not the player's
--             (src/Mothers.lua)
local MORE_TMS = "Each BADGE brings more of them, so\nlook in the MARTS as you go!"

return {
  -- The boat, above the rest: it is what a third BADGE is for (src/Voyage.lua).
  -- Whoever has not met ATLAS hears it from the professor, as everybody does in
  -- JOHTO, where the odd tree of ROUTE 36 closes the way to the pier.
  { id = "kanto.atlas.boat", soon = true, name = "ATLAS", contact = "atlas",
    region = "kanto", badges = 3, ashore = true,
    words = "{PLAYER}! It's me, ATLAS! Good news:\nyou can take the boat now!\\p"
      .. "The captain sails with whoever has\nthree BADGES, and you have them!\\p"
      .. "He's on the pier of VERMILION CITY.\nHOENN is on the other side!" },
  { id = "kanto.oak.boat", soon = true, name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 3,
    met = false, ashore = true,
    words = "{PLAYER}, did you know that a boat\nsails from VERMILION CITY to HOENN?\\p"
      .. "Its captain takes whoever has three\nBADGES, and you have them!\\p"
      .. "He's waiting on the pier. Give my\nregards to PROF. BIRCH!" },
  { id = "hoenn.atlas.boat", soon = true, name = "ATLAS", region = "hoenn", badges = 3, met = true, ashore = true,
    flags = { "FLAG_HAS_MATCH_CALL" },
    words = "{PLAYER}! It's me, ATLAS! PROF. BIRCH\ngave me your number.\\p"
      .. "You can take the boat now! You have\nthe three BADGES it takes.\\p"
      .. "The captain is on SLATEPORT CITY's\npier. KANTO is on the other side!" },
  { id = "hoenn.birch.boat", soon = true, name = "PROF. BIRCH",
    region = "hoenn", badges = 3, met = false, ashore = true,
    flags = { "FLAG_HAS_MATCH_CALL" },
    words = "Hello, {PLAYER}? It's PROF. BIRCH!\\pA boat sails from SLATEPORT CITY\nto KANTO, did you know?\\p"
      .. "Its captain takes whoever has three\nBADGES, and you have them!\\p"
      .. "He's waiting on the pier. Give my\nregards to PROF. OAK!" },
  { id = "johto.elm.boat", soon = true, name = "PROF. ELM", contact = "johto.professor", region = "johto", badges = 3,
    flags = { "TREE_FELL" }, ashore = true,
    words = "{PLAYER}! With three BADGES, you can\ntake the boat of OLIVINE CITY!\\p"
      .. "It sails to KANTO and to HOENN. Just\nthinking of it makes me seasick!\\p"
      .. "The captain is waiting on the pier,\nby the LIGHTHOUSE." },
  -- For a save that was past those who give it (src/RadioGivers.lua).
  { id = "kanto.oak.radio", soon = true, radio = true, name = "PROF. OAK", contact = "kanto.professor",
    region = "kanto",
    words = "{PLAYER}! Do you know what I forgot\nto give you? A RADIO!\\p"
      .. "I'm sending it to your POKéPAD.\nThere! Do you see it?\\p"
      .. "Each region has its own stations.\nTurn it on, and see what's on!" },
  { id = "hoenn.stone.radio", soon = true, radio = true, name = "MR. STONE", region = "hoenn",
    flags = { "FLAG_HAS_MATCH_CALL" },
    words = "{PLAYER}! MR. STONE, of DEVON. We've\nmade a RADIO for your POKéPAD!\\p"
      .. "I'm sending it to you. There! Do you\nsee it?\\p"
      .. "Each region has its own stations.\nTurn it on, and see what's on!" },
  -- A LEAGUE was won, and the other regions know: with Advance Difficulty their
  -- TRAINERS are at their best from the first route.  Each region's own.
  { id = "kanto.oak.fame", soon = true, name = "PROF. OAK", contact = "kanto.professor", region = "kanto",
    league = true, beyond = true,
    words = "{PLAYER}! The CHAMPION of KANTO!\nI'm so proud of you!\\p"
      .. "Word of it has crossed the sea.\nOver there they all know your name!\\p"
      .. "So be careful. Their TRAINERS won't\ngive a CHAMPION any quarter!" },
  { id = "hoenn.birch.fame", soon = true, name = "PROF. BIRCH", region = "hoenn", league = true, beyond = true,
    flags = { "FLAG_HAS_MATCH_CALL" },
    words = "Hello, {PLAYER}? It's PROF. BIRCH!\nThe CHAMPION of HOENN! Fantastic!\\p"
      .. "A sailor told me that they talk of\nyou on the other side of the sea!\\p"
      .. "The TRAINERS there are waiting for\nyou, and they'll show no mercy!" },
  { id = "johto.elm.fame", soon = true, name = "PROF. ELM", contact = "johto.professor", region = "johto",
    league = true, beyond = true,
    words = "{PLAYER}! The CHAMPION of JOHTO!\nI've been telling everybody!\\p"
      .. "And they told everybody else. Now\nthey know it across the sea, too!\\p"
      .. "The TRAINERS there won't go easy on\nyou now. Was that my fault?" },
  -- Critical captures, as soon as the player has caught enough for one.
  { id = "kanto.oak.criticals", tells = "criticals", soon = true, name = "PROF. OAK", contact = "kanto.professor",
    region = "kanto", needs = "criticals",
    words = "{PLAYER}! Your POKéDEX is filling\nup, so there's something to know.\\p"
      .. "Now and then a BALL flies with a\ntrail of gold. Watch it closely!\\p"
      .. "That's a critical capture! It shakes\nonly once, and it never fails.\\p"
      .. "The more kinds of POKéMON you catch,\nthe more often you'll see one!" },
  { id = "hoenn.birch.criticals", tells = "criticals", soon = true, name = "PROF. BIRCH", region = "hoenn",
    flags = { "FLAG_HAS_MATCH_CALL" }, needs = "criticals",
    words = "Hello, {PLAYER}? It's PROF. BIRCH!\nI saw it! A critical capture!\\p"
      .. "I threw a BALL, it left a trail of\ngold, and it shook only once!\\p"
      .. "A BALL like that never fails. And it\ncan happen to you too, now!\\p"
      .. "The more kinds of POKéMON you catch,\nthe more often it comes out!" },
  { id = "johto.elm.criticals", tells = "criticals", soon = true, name = "PROF. ELM", contact = "johto.professor",
    region = "johto", needs = "criticals",
    words = "{PLAYER}! I've been studying BALLS,\nand I counted every shake!\\p"
      .. "Some fly with a trail of gold and\nshake only once. They never fail!\\p"
      .. "It's called a critical capture. You\nhave caught enough to see one!\\p"
      .. "And the more kinds of POKéMON you\ncatch, the more often it happens." },
  -- The houses for sale (src/Homes.lua), the first time the player is there.
  { id = "kanto.atlas.house", tells = "kanto.house", soon = true, name = "ATLAS", contact = "atlas",
    region = "kanto", map = "FR_CELADON_CITY", sells = "CELADON_HOUSE",
    words = "{PLAYER}! It's me, ATLAS! I was\ndrawing CELADON CITY, and look!\\p"
      .. "The house beside the POKéMON CENTER\nhas nobody in it. It's for sale!\\p"
      .. "The owner is at the door, and asks\nfor ¥10,000.\\p"
      .. "Buy it, and I'll write your name on\nthat little square!" },
  { id = "kanto.oak.house", tells = "kanto.house", soon = true, name = "PROF. OAK", contact = "kanto.professor",
    region = "kanto", map = "FR_CELADON_CITY", sells = "CELADON_HOUSE", met = false,
    words = "{PLAYER}! You're in CELADON CITY,\naren't you?\\p"
      .. "The house beside the POKéMON CENTER\nis for sale, for ¥10,000.\\p"
      .. "The owner is at the door. A TRAINER\nneeds somewhere to rest, too!" },
  { id = "johto.atlas.house", tells = "johto.house", soon = true, name = "ATLAS", contact = "atlas",
    region = "johto", map = "JO_ROUTE_40", sells = "ROUTE_40_HOUSE",
    words = "{PLAYER}! It's me, ATLAS! Are you on\nROUTE 40?\\p"
      .. "There's a house there, by the sea. I\nput it on my map, and it's for sale!\\p"
      .. "The sailor at the door sells it, for\n¥10,000.\\p"
      .. "Buy it, and I'll write your name on\nit. In blue, like the sea!" },
  { id = "johto.elm.house", tells = "johto.house", soon = true, name = "PROF. ELM", contact = "johto.professor",
    region = "johto", map = "JO_ROUTE_40", sells = "ROUTE_40_HOUSE", met = false,
    words = "{PLAYER}? It's ELM! Is that the sea\nthat I hear?\\p"
      .. "There's a house for sale there, on\nROUTE 40. A sailor asks ¥10,000.\\p"
      .. "You could look at the POKéMON of the\nsea all day! …I would, at least." },
  -- He is not in the PHONE this early: he has the player's number, and gives
  -- his own on ROUTE 110.
  { id = "hoenn.birch.shops", soon = true, name = "PROF. BIRCH", region = "hoenn", badges = 1, needs = "newTMs",
    flags = { "FLAG_HAS_MATCH_CALL" },
    words = "Hello, {PLAYER}? It's PROF. BIRCH!\nThis POKéNAV of yours is handy!\\p"
      .. "With ROXANNE's BADGE, the MART of\nRUSTBORO CITY sells you new TMs.\\p" .. MORE_TMS },
  { id = "kanto.mom.first", name = "MOM", contact = "kanto.mom", region = "kanto", most = 0,
    flags = { "FLAG_SYS_POKEDEX_GET" },
    words = "{PLAYER}! It works! I can hear you!\\pPROF. OAK gave me your number. I'll\ncall now and then.\\p"
      .. "Not too often, I promise!",
    elsewhere = "{PLAYER}? This is {MOM},\nfrom PALLET TOWN.\\p"
      .. "PROF. OAK gave me your number. My\n{KID} never calls, you see.\\p"
      .. "So I'll call you now and then. Not\ntoo often, I promise!" },
  { id = "kanto.oak.shops", soon = true, name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 1,
    needs = "newTMs",
    words = "{PLAYER}, do you know what BROCK's\nBADGE is good for?\\p"
      .. "The MART of PEWTER CITY sells new\nTMs to whoever has it!\\p" .. MORE_TMS },
  { id = "kanto.oak.caves", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 1, most = 1,
    without = { "FLAG_WORLD_MAP_CERULEAN_CITY" }, -- it is behind them by then
    words = "{PLAYER}! With BROCK's BADGE, MT.\nMOON is your next stop.\\p"
      .. "It has POKéMON that never come out\ninto the sun.\\pFill a page of your POKéDEX there!" },
  { id = "kanto.oak.flash", soon = true, name = "PROF. OAK", contact = "kanto.professor",
    region = "kanto", badges = 2, most = 4,
    flags = { "FLAG_GOT_HM01" }, -- small trees close the way to him
    without = { "FLAG_GOT_HM05", "FLAG_WORLD_MAP_LAVENDER_TOWN" }, -- and the tunnel ends there
    words = "One of my AIDES is on ROUTE 2, by\nDIGLETT'S CAVE.\\pShow him ten kinds of POKéMON, and\n"
      .. "he'll give you FLASH.\\pYou'll want it in ROCK TUNNEL. It's\nas dark as it gets in there!" },
  { id = "kanto.mom.ship", name = "MOM", contact = "kanto.mom", region = "kanto", badges = 3, most = 3,
    words = "The S.S. ANNE was on TV today!\\pI looked for you on the deck. I\nwaved, just in case.\\p"
      .. "Did you see me?",
    elsewhere = "The S.S. ANNE was on TV today!\\pI looked for you on the deck, and\nfor {KID}, too.\\p"
      .. "So many people! Were you there?" },
  { id = "kanto.atlas.pier", soon = true, name = "ATLAS", contact = "atlas",
    region = "kanto", badges = 4, waits = "route12",
    words = "{PLAYER}! It's me, ATLAS! I'm on\nROUTE 12, over the water.\\pMy map needs someone to battle right\n"
      .. "here. I drew a little X.\\pCome and stand on it!" },
  { id = "kanto.mom.rocket", name = "MOM", contact = "kanto.mom", region = "kanto", badges = 4, most = 5,
    without = { "FLAG_HIDE_SILPH_ROCKETS" },
    words = "TEAM ROCKET was on the news again!\nAre they anywhere near you?\\p"
      .. "If you meet them, walk away!\\p…You won't, will you? At least eat\nsomething first." },
  { id = "kanto.oak.share", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 5, most = 7,
    without = { "FLAG_GOT_EXP_SHARE_FROM_OAKS_AIDE" },
    words = "My AIDE on ROUTE 15 is waiting for\nyou, {PLAYER}.\\pCatch fifty kinds of POKéMON, and\n"
      .. "he'll give you an EXP. SHARE.\\pIt's worth the walk!" },
  { id = "kanto.mom.island", name = "MOM", contact = "kanto.mom", region = "kanto", badges = 6, most = 6,
    words = "I can see CINNABAR ISLAND's smoke\nfrom the beach today.\\pIf you SURF by, stop at home!\n"
      .. "Your bed is made.",
    elsewhere = "I can see CINNABAR ISLAND's smoke\nfrom the beach today.\\p"
      .. "If you SURF by, come and see me!\nThere's always a bed for you." },
  { id = "kanto.atlas.league", soon = true, name = "ATLAS", contact = "atlas",
    region = "kanto", badges = 8, waits = "route23",
    words = "Eight BADGES! I counted them on my\nmap, {PLAYER}!\\pI'm on ROUTE 23. You have to walk\n"
      .. "past me to get to the LEAGUE.\\pAnd I'm not going to move!" },
  { id = "kanto.oak.league", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 8,
    without = { "FLAG_SYS_GAME_CLEAR" },
    words = "All eight BADGES! I remember the day\nyou chose your first POKéMON.\\p"
      .. "Take a good look at your team. They\n"
      .. "came all this way with you.\\pThe LEAGUE is next. Good luck!" },
  { id = "kanto.mom.champion", name = "MOM", contact = "kanto.mom", region = "kanto", league = true,
    words = "CHAMPION! My {PLAYER}, the\nCHAMPION!\\pPeople ring the bell all day to ask\nabout you.\\p"
      .. "I show them your baby pictures.",
    elsewhere = "The CHAMPION! And I have your\nnumber!\\p"
      .. "People ring the bell all day to ask\nabout you.\\p"
      .. "So I show them pictures of {KID}.\nThey're the ones I have!" },
  { id = "kanto.oak.national", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", league = true,
    without = { "FLAG_SYS_NATIONAL_DEX" },
    words = "{PLAYER}, CHAMPION or not, there's\nstill work to do!\\pWhen you have caught sixty kinds of\n"
      .. "POKéMON, come to my LAB.\\pI have something new for you." },
  { id = "johto.mom.first", name = "MOM", contact = "johto.mom", region = "johto",
    most = 0, flags = { "OAK_LEFT" },
    words = "{PLAYER}! PROF. ELM put my number\nin your phone.\\p"
      .. "He tried it out first. Six times!\\p"
      .. "Call me when you get to VIOLET\nCITY, or before, or after!",
    elsewhere = "{PLAYER}? This is {MOM},\nfrom NEW BARK TOWN.\\p"
      .. "PROF. ELM gave me your number. He\ntried it out first. Six times!\\p"
      .. "Call me whenever you like! {KID}\nis away, and it's so quiet here." },
  { id = "johto.elm.egg", soon = true, name = "PROF. ELM", contact = "johto.professor", region = "johto",
    badges = 1, most = 1, without = { "AIDE_AWAY" },
    words = "Your first BADGE! And I have a\nfavor to ask, {PLAYER}.\\p"
      .. "MR. POKéMON's EGG needs somebody\nwho walks a lot.\\p"
      .. "My AIDE has it with him. He's in\nthe POKéMON CENTER of VIOLET CITY!" },
  { id = "johto.elm.shops", soon = true, name = "PROF. ELM", contact = "johto.professor", region = "johto", badges = 1,
    needs = "newTMs",
    words = "{PLAYER}, it's about TMs! The MART\nof VIOLET CITY has new ones.\\p"
      .. "They only sell them to whoever has\nFALKNER's BADGE. And you have it!\\p" .. MORE_TMS },
  { id = "johto.mom.slowpoke", name = "MOM", contact = "johto.mom", region = "johto",
    flags = { "ROCKETS_GONE" }, most = 2,
    words = "The SLOWPOKE of AZALEA TOWN are\nhome again! It was in the paper.\\p"
      .. "It says that a child from NEW BARK\nTOWN helped them.\\p"
      .. "I cut it out. It's on the fridge.",
    elsewhere = "The SLOWPOKE of AZALEA TOWN are\nhome again! It was in the paper.\\p"
      .. "It says that a TRAINER from across\nthe sea helped them.\\p"
      .. "I cut it out. It's on my fridge!" },
  { id = "johto.elm.tree", name = "PROF. ELM", contact = "johto.professor", region = "johto",
    badges = 3, most = 3, without = { "TREE_FELL" },
    words = "{PLAYER}, have you seen the odd\ntree on ROUTE 36?\\p"
      .. "It moves when there is no wind. A\ntree that hates rain!\\p"
      .. "Ask at the FLOWER SHOP in GOLDENROD\nCITY. They know about watering." },
  { id = "johto.mom.milk", name = "MOM", contact = "johto.mom", region = "johto",
    badges = 4, most = 4,
    words = "There's a farm on ROUTE 39, dear,\nnear OLIVINE CITY.\\p"
      .. "They have the best milk in JOHTO!\\p"
      .. "Drink some. And a MILTANK is not a\nhorse. Please don't ride it." },
  { id = "johto.elm.lake", name = "PROF. ELM", contact = "johto.professor", region = "johto",
    badges = 6, most = 6, without = { "RED_GYARADOS_GONE" },
    words = "{PLAYER}! People talk about a red\nGYARADOS in the LAKE OF RAGE.\\p"
      .. "GYARADOS are blue. I looked it up\nthree times!\\p"
      .. "It's north of MAHOGANY TOWN. Would\nyou go and see?" },
  { id = "johto.elm.radio", soon = true, name = "PROF. ELM", contact = "johto.professor", region = "johto",
    badges = 7, most = 7, without = { "RADIO_ROCKETS_OFF" },
    words = "{PLAYER}! Turn on the radio! No,\nwait, don't!\\p"
      .. "TEAM ROCKET has taken the RADIO\nTOWER of GOLDENROD CITY!\\p"
      .. "They want GIOVANNI back. Somebody\nhas to stop them!" },
  { id = "johto.mom.radio", name = "MOM", contact = "johto.mom", region = "johto",
    badges = 7, most = 7, flags = { "CARD_KEY_GIVEN", "RADIO_ROCKETS_OFF" },
    words = "My favorite program is on the radio\nagain!\\p"
      .. "They thanked somebody called\n{PLAYER} before the music.\\p"
      .. "I turned it up so that the whole\nstreet could hear." },
  { id = "johto.elm.master", soon = true, name = "PROF. ELM", contact = "johto.professor", region = "johto",
    badges = 8, without = { "MASTER_BALL_GIVEN" },
    words = "CLAIR's BADGE! You have all eight\nof them, {PLAYER}!\\p"
      .. "Come to my LAB when you can. I kept\nsomething for you.\\p"
      .. "It's a BALL. I'm not saying which.\nIt's… No, I'm not saying!" },
  { id = "johto.mom.eight", name = "MOM", contact = "johto.mom", region = "johto",
    badges = 8, flags = { "MASTER_BALL_GIVEN" },
    words = "Eight BADGES, {PLAYER}! I told all\nof NEW BARK TOWN, door by door.\\p"
      .. "They knew already. I had told them\nabout the other seven, too!\\p"
      .. "Go and win that LEAGUE! I'll watch\nit on TV, standing up.",
    elsewhere = "Eight BADGES, {PLAYER}! Wait until\n{KID} hears about this!\\p"
      .. "I told all of NEW BARK TOWN, door by\ndoor. They all know who you are!\\p"
      .. "Go and win that LEAGUE! I'll watch\nit on TV, standing up." },
  -- To whoever knows him from KANTO, and then to whoever does not.
  { id = "oak.gsBall.known", tells = "oak.gsBall", soon = true, name = "PROF. OAK", contact = "kanto.professor",
    region = "kanto", anywhere = true, needs = "gsBall",
    words = "{PLAYER}! It's PROF. OAK! A CHAMPION\nis just who I need.\\p"
      .. "Something odd came to my PC. It's a\nBALL, and nobody can open it.\\p"
      .. "I thought of you at once. Come to my\nLAB in PALLET TOWN when you can!" },
  { id = "oak.gsBall", soon = true, name = "PROF. OAK", region = "kanto", anywhere = true, needs = "gsBall",
    words = "{PLAYER}? It's PROF. OAK! Another\nprofessor gave me your number.\\p"
      .. "You're a CHAMPION! Then you may help\nme. Something odd came to my PC.\\p"
      .. "It's a BALL, and nobody can open it.\\p"
      .. "I thought of you at once. Come to my\nLAB in PALLET TOWN when you can!" },
  { id = "rocket.wrong", soon = true, name = "JESSIE", region = "kanto", anywhere = true, needs = "rocket",
    words = "JESSIE: BOSS? It's us! We've got\nsome wonderful news for you!\\p"
      .. "We took a map with every legend in\nit, and… gave it back. Right away.\\p"
      .. "MEOWTH: JESSIE, that's not the\nnumber of the BOSS.\\p"
      .. "JESSIE: …Forget you heard us, kid!\nWe'll be at VIRIDIAN's GYM. Waiting!" },
}
