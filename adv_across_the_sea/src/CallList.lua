-- Who calls the player as the story goes on, when, and what they say.  The
-- first row that may ring is the one that does (src/Calls.lua).  Johto's are
-- a later pull request of docs/dev/pokepad-plan.md.  The trainers who call are
-- not here (src/Rematches.lua), nor are Emerald's calls: it picks its own.
--
--   id        its name in the save, never changed once it is out
--   name      who calls, as the tab of the box says it
--   region    where the player has to be: "kanto", "hoenn" or "johto"
--   anywhere  it rings in the other regions too
--   flags     flags that have to be set, by the names of the region's game
--   without   flags that must not be
--   badges    how many of the region's, at least
--   most      and at most: a save that is further on does not hear old news
--   league    its League was won
--   days      of the week, as { "tuesday" }
--   hours     from one to the one before the other, as { 6, 18 }; { 20, 4 }
--             goes past midnight
--   daily     it may ring again on another day; without it, once in a save
--   contact   who it is in the PHONE (src/PhoneContacts.lua): it rings only
--             when the player has the number
--   waits     where ATLAS has to be waiting (MapmakerVoyage:news)
--   words     the lines, two a page, with \n, \\p and \\l as every text here
return {
  { id = "kanto.mom.first", name = "MOM", contact = "kanto.mom", region = "kanto", most = 0,
    flags = { "FLAG_SYS_POKEDEX_GET" },
    words = "{PLAYER}! It works! I can hear you!\\pPROF. OAK gave me your number. I'll\ncall now and then.\\p"
      .. "Not too often, I promise!" },
  { id = "kanto.oak.caves", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 1, most = 1,
    words = "{PLAYER}! I heard about your BADGE.\nCongratulations!\\pMT. MOON has POKéMON that never\n"
      .. "come out into the sun.\\pFill a page of your POKéDEX there!" },
  { id = "kanto.oak.flash", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 2, most = 4,
    without = { "FLAG_GOT_HM05" },
    words = "One of my AIDES is on ROUTE 2, by\nDIGLETT'S CAVE.\\pShow him ten kinds of POKéMON, and\n"
      .. "he'll give you FLASH.\\pYou'll want it in ROCK TUNNEL. It's\nas dark as it gets in there!" },
  { id = "kanto.mom.ship", name = "MOM", contact = "kanto.mom", region = "kanto", badges = 3, most = 3,
    words = "The S.S. ANNE was on TV today!\\pI looked for you on the deck. I\nwaved, just in case.\\p"
      .. "Did you see me?" },
  { id = "kanto.atlas.pier", name = "ATLAS", contact = "atlas", region = "kanto", badges = 4, waits = "route12",
    words = "{PLAYER}! It's me, ATLAS! I'm on\nROUTE 12, over the water.\\pMy map needs someone to battle right\n"
      .. "here. I drew a little X.\\pCome and stand on it!" },
  { id = "kanto.mom.rocket", name = "MOM", contact = "kanto.mom", region = "kanto", badges = 4, most = 5,
    words = "Is there a TEAM ROCKET over there?\nThey were on the news again.\\p"
      .. "If you meet them, walk away!\\p…You won't, will you? At least eat\nsomething first." },
  { id = "kanto.oak.share", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 5, most = 7,
    without = { "FLAG_GOT_EXP_SHARE_FROM_OAKS_AIDE" },
    words = "My AIDE on ROUTE 15 is waiting for\nyou, {PLAYER}.\\pCatch fifty kinds of POKéMON, and\n"
      .. "he'll give you an EXP. SHARE.\\pIt's worth the walk!" },
  { id = "kanto.mom.island", name = "MOM", contact = "kanto.mom", region = "kanto", badges = 6, most = 6,
    words = "I can see CINNABAR ISLAND's smoke\nfrom the beach today.\\pIf you SURF by, stop at home!\n"
      .. "Your bed is made." },
  { id = "kanto.atlas.league", name = "ATLAS", contact = "atlas", region = "kanto", badges = 8, waits = "route23",
    words = "Eight BADGES! I counted them on my\nmap, {PLAYER}!\\pI'm on ROUTE 23. You have to walk\n"
      .. "past me to get to the LEAGUE.\\pAnd I'm not going to move!" },
  { id = "kanto.oak.league", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", badges = 8,
    without = { "FLAG_SYS_GAME_CLEAR" },
    words = "All eight BADGES! I remember the day\nyou chose your first POKéMON.\\p"
      .. "Take a good look at your team. They\n"
      .. "came all this way with you.\\pThe LEAGUE is next. Good luck!" },
  { id = "kanto.mom.champion", name = "MOM", contact = "kanto.mom", region = "kanto", league = true,
    words = "CHAMPION! My {PLAYER}, the\nCHAMPION!\\pPeople ring the bell all day to ask\nabout you.\\p"
      .. "I show them your baby pictures." },
  { id = "kanto.oak.national", name = "PROF. OAK", contact = "kanto.professor", region = "kanto", league = true,
    without = { "FLAG_SYS_NATIONAL_DEX" },
    words = "{PLAYER}, CHAMPION or not, there's\nstill work to do!\\pWhen you have caught sixty kinds of\n"
      .. "POKéMON, come to my LAB.\\pI have something new for you." },
}
