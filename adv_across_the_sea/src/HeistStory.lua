-- How the story of JESSIE, JAMES and MEOWTH ends (docs/dev/anime-plan.md):
-- they steal the SEA MAP of the three regions as the player leaves the boat,
-- BUTCH and CASSIDY take it from them, and JESSIE battles at the player's
-- side to get it back.  src/HeistScenes.lua plays it.
--
--   state     0 before the map is finished, READY while they wait, OVER
--   ports     where the player may come back with the map.  `at`: where the
--             three come down and then the other two stand; `spots`: the cells
--             that start it, and `falls`, by how far each is from the player,
--             where the three land; `comes`: how the other two come, from `from`
--   teams     three POKéMON at most, { species, level }
local folder = (...):gsub("[^.]+$", "")
local JessieBack = require(folder .. "JessieBack")
local RocketArt = require(folder .. "RocketArt")
local RocketTrio = require(folder .. "RocketTrio")

local HeistStory = {}

HeistStory.STATE = 0x2FF4B
HeistStory.READY, HeistStory.OVER = 1, 2
HeistStory.PERSON = { butch = 145, cassidy = 146 } -- after those of src/RocketTrio.lua
HeistStory.NAMES = { butch = "BUTCH", cassidy = "CASSIDY" }

HeistStory.PICTURES = {
  butch = RocketTrio.drawn(19912, RocketArt.butch),
  cassidy = RocketTrio.drawn(19913, RocketArt.cassidy),
}
-- JESSIE from behind, in the order of the frames of each game.
HeistStory.BACK = { emerald = 19920, firered = 19921 }
HeistStory.BACKS = {
  { number = HeistStory.BACK.emerald, back = JessieBack.emerald },
  { number = HeistStory.BACK.firered, back = JessieBack.firered },
}

local function times(way, count)
  local out = {}
  for i = 1, count do out[i] = way end
  return out
end

HeistStory.ports = {
  {
    id = "vermilion", map = "FR_VERMILION_CITY", facing = "down",
    at = { james = { x = 35, y = 25 }, meowth = { x = 36, y = 25 }, jessie = { x = 37, y = 25 } },
    spots = {
      { x = 35, y = 27, falls = { jessie = { 1, 0 }, james = { 0, 1 }, meowth = { 1, 1 } } },
      { x = 36, y = 27, falls = { jessie = { 1, 0 }, james = { -1, 0 }, meowth = { 0, 1 } } },
      { x = 37, y = 27, falls = { jessie = { -1, 0 }, james = { 0, 1 }, meowth = { -1, 1 } } },
    },
    from = { butch = { x = 35, y = 21 }, cassidy = { x = 37, y = 21 } }, comes = times("down", 4),
  },
  {
    id = "slateport", map = "EM_SLATEPORT_CITY", facing = "right",
    at = { james = { x = 31, y = 39 }, meowth = { x = 31, y = 40 }, jessie = { x = 31, y = 41 } },
    spots = {
      { x = 33, y = 40, falls = { jessie = { 0, 1 }, james = { 1, 0 }, meowth = { 1, 1 } } },
      { x = 33, y = 41, falls = { jessie = { 0, -1 }, james = { 1, 0 }, meowth = { 1, -1 } } },
    },
    from = { butch = { x = 23, y = 40 }, cassidy = { x = 23, y = 41 } }, comes = times("right", 8),
  },
  {
    id = "olivine", map = "JO_OLIVINE_CITY", facing = "right",
    at = { james = { x = 20, y = 23 }, meowth = { x = 20, y = 24 }, jessie = { x = 20, y = 25 } },
    spots = {
      { x = 23, y = 24, falls = { jessie = { 0, 1 }, james = { 0, -1 }, meowth = { 1, 1 } } },
      { x = 23, y = 25, falls = { jessie = { 0, -1 }, james = { 1, 0 }, meowth = { 1, -1 } } },
    },
    from = { butch = { x = 12, y = 24 }, cassidy = { x = 12, y = 25 } }, comes = times("right", 8),
  },
}

HeistStory.teams = {
  butch = { { "MIGHTYENA", 66 }, { "HITMONTOP", 66 }, { "PRIMEAPE", 68 } },
  cassidy = { { "RATICATE", 66 }, { "GRANBULL", 66 }, { "HOUNDOOM", 68 } },
}
-- At the player's side; their levels go with those of the battle.
HeistStory.teams.jessie = { { "ARBOK", 73 }, { "SEVIPER", 71 }, { "LICKITUNG", 71 } }

HeistStory.texts = {
  hello = "JESSIE: Hold it right there!\\p"
    .. "JAMES: Three regions, three LEAGUES,\nand one map with every legend on it!\\p"
    .. "MEOWTH: You drew it, you signed it,\nand you even folded it nicely.\\p"
    .. "JESSIE: So THANK YOU very much!",
  robbed = "MEOWTH took the SEA MAP!\\p"
    .. "JAMES: It worked? It never works!\nWhat do we do now?\\p"
    .. "JESSIE: We LEAVE! Up, up, up!",
  burst = "???: Nice balloon.\\p"
    .. "???: It was, wasn't it?",
  pair = "CASSIDY: Look at them. They finally\nsteal something, and drop it.\\p"
    .. "JAMES: It's CASSIDY! And… BUZZ?\\p"
    .. "BUTCH: BUTCH!\\p"
    .. "MEOWTH: That's what he said. BUNCH.\\p"
    .. "CASSIDY: With this map we'll find\nevery legend there is.\\p"
    .. "BUTCH: And TEAM ROCKET will be born\nagain. With no room for you three!",
  beside = "JESSIE: Now you listen to me!\\p"
    .. "We've chased this kid over THREE\nregions. We fell on every tree!\\p"
    .. "Nobody robs {PLAYER} but US!\\p"
    .. "Move over, kid. Today I'm standing\non your side!",
  defeat = { butch = "It's BUTCH!\nB, U, T…", cassidy = "Beaten by JESSIE?\nTell NOBODY!" },
  victory = { butch = "Remember the name!\nIt's BUTCH!", cassidy = "And that's how a\nprofessional does it." },
  won = "BUTCH: This isn't over! You'll hear\nof BUTCH and CASSIDY!\\p"
    .. "JAMES: Of who and CASSIDY?",
  lost = "CASSIDY: Too easy. Hand me the map,\nBUTCH. …BUTCH?\\p"
    .. "MEOWTH: Looking for this? He put it\ndown to spell his name.\\p"
    .. "JESSIE: ARBOK! One more time, for\nevery tree we ever fell on!",
  back = "JESSIE: …Here. It's yours. Take it\nbefore I think about it.\\p"
    .. "{PLAYER} got the SEA MAP back!",
  regret = "JAMES: That felt nice. Strange, but\nnice.\\p"
    .. "MEOWTH: Hold on. We HAD the map. And\nwe gave it BACK?!\\p"
    .. "JESSIE: …Give it here again, kid!\\p"
    .. "WOBBUFFET came out on its own, and\ngot ready to COUNTER!\\p"
    .. "JAMES: Whose side is IT on?!",
  away = "You can hear them far away:\n“It was worth iiit!”\\p"
    .. "Something fell from the sky: a card\nwith a phone number, and a paw.\\p"
    .. "The PHONE has a new number: JESSIE!",
}

return HeistStory
