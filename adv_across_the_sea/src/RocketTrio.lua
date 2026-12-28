-- JESSIE, JAMES and MEOWTH, who turn up in every region with a scheme of their
-- own (docs/dev/anime-plan.md): who they are, where they wait and what they
-- say.  src/RocketScenes.lua plays it.  A row of `meetings`:
--
--   at        where each of the three stands; they look down
--   spots     the cells that start the scene, two below them
--   instead   the cell of who was there in the region's game, who is not
--   past      the region's flag of a save that has gone by already
--   var, hidden   numbers of our own: 0 while they wait, and the flag of
--             whoever is not on the map
--   teams     what each brings, { species, level }; three at most
local folder = (...):gsub("[^.]+$", "")
local RocketArt = require(folder .. "RocketArt")

local RocketTrio = {}

RocketTrio.MET = 0x2FF40 -- how many times the player has beaten them
RocketTrio.PERSON = { james = 142, meowth = 143, jessie = 144 } -- among the people of a map
RocketTrio.MEOWTH = "OBJ_EVENT_GFX_MEOWTH"

local function drawn(number, art)
  return { number = number, width = 32, front = art.front, views = art.walk.views, colors = art.walk.colors }
end

RocketTrio.PICTURES = { jessie = drawn(19910, RocketArt.jessie), james = drawn(19911, RocketArt.james) }

RocketTrio.NAMES = { jessie = "JESSIE", james = "JAMES" }

RocketTrio.meetings = {
  {
    id = "moon", region = "kanto", map = "FR_MT_MOON_B2F",
    at = { james = { x = 12, y = 18 }, meowth = { x = 13, y = 18 }, jessie = { x = 14, y = 18 } },
    spots = { { x = 12, y = 20 }, { x = 13, y = 20 }, { x = 14, y = 20 } },
    instead = { x = 12, y = 20 },
    past = "FLAG_GOT_FOSSIL_FROM_MT_MOON",
    var = 0x2FF41, hidden = 0x2F44,
    teams = {
      jessie = { { "EKANS", 12 }, { "MEOWTH", 12 } },
      james = { { "KOFFING", 13 } },
    },
    texts = {
      hello = "JESSIE: Lock up your POKéMON and\nbolt every door!\\p"
        .. "JAMES: Count them tonight, for\ntomorrow there's more…\\p"
        .. "JESSIE: More for us, JAMES!\nLess for them!\\p"
        .. "JAMES: Oh. It rhymed, though.\\p"
        .. "JESSIE: I'm JESSIE!\nJAMES: And I'm JAMES!\\p"
        .. "MEOWTH: And I'm MEOWTH, who carries\nthe bags. Yes, I talk. Get over it!\\p"
        .. "JESSIE: The fossils of this cave\nbelong to TEAM ROCKET!\\p"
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
}

return RocketTrio
