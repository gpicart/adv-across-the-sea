-- The rival the two regions share: a young mapmaker who draws Kanto and Hoenn
-- on one sheet.  Who he is, where he waits and what he says; the plan's PR 12
-- goes on from the last of these.
--
-- `stage` counts how far his story is, one for both regions.  A meeting of
-- `meetings` waits while the count is its own:
--
--   at          where he stands, and which way he looks
--   spots       the cells that start it: `walk` is his way to the player's
--               side, `turn` how the player looks at him then
--   leaves      his way out of the screen
--   team        his POKéMON in that region, the first one of the region last.
--               `from` is the DIFFICULTY of Advance Difficulty that brings a
--               row; without that mod nobody else comes
--
-- `landings` are where he waits for the boat's first trip to a region.
local Mapmaker = {}

Mapmaker.NAME = "NILO"
Mapmaker.CLASS = "MAPMAKER"

-- Numbers that no game and no region uses.
Mapmaker.OWN = {
  stage = 0x2FF20, landing = 0x2FF21, -- variables
  seeded = 0x2F20, hidden = { [0] = 0x2F21, [1] = 0x2F22 }, notLanded = 0x2F23, -- flags
  person = 111, lander = 112, -- among the people of a map: at a meeting, by the boat
  trainer = 15001, -- the first of his battles among the trainers
}
Mapmaker.CROSSED = 2 -- the stage from the first trip on

-- His team is to end as STARMIE, GENGAR, SALAMENCE, METAGROSS, SNORLAX and his
-- first one.  What these two know beyond their level comes from an egg.
local GHOST = { "MOVE_HYPNOSIS", "MOVE_LICK", "MOVE_WILL_O_WISP", "MOVE_MEAN_LOOK" }
local DRAGON = { "MOVE_RAGE", "MOVE_BITE", "MOVE_LEER", "MOVE_TWISTER" }

local FIRST_WORDS = "Don't move! You're standing right\non my map!\\p"
  .. "I'm {NAME}. I'm drawing KANTO and\nHOENN on one big sheet.\\p"
  .. "The two of them, and all the sea in\nbetween. Nobody has done it yet!\\p"
  .. "And you are… {PLAYER}?\nThere, I wrote it down.\\p"
  .. "A good map says how strong the\nTRAINERS of a place are, too.\\p"
  .. "Let me take your measure!"

local FIRST = {
  hello = FIRST_WORDS,
  defeat = "Oh, no! I have to draw\nthis part again!",
  victory = "That's one more line\nin my notes.",
  won = "{NAME}: {PLAYER}, you're off the scale!\nI need a bigger sheet.",
  lost = "{NAME}: Don't worry, {PLAYER}!\nI drew my first map upside down.",
}

Mapmaker.meetings = {
  {
    id = "route2", region = "kanto", map = "FR_ROUTE_2", stage = 0,
    at = { x = 8, y = 67, facing = "left" },
    spots = {
      { x = 9, y = 69, walk = { "right", "down" }, turn = "up" },
      { x = 10, y = 69, walk = { "right", "right", "down" }, turn = "up" },
    },
    leaves = { "left", "left", "left", "left", "left", "up", "up", "up", "up", "up" },
    team = {
      { "SPECIES_STARYU", 6 }, { "SPECIES_BAGON", 6, from = "hard" }, { "first", 8, item = "ITEM_ORAN_BERRY" },
    },
    texts = FIRST,
    bye = "The path goes on through VIRIDIAN\nFOREST, up to PEWTER CITY.\\p"
      .. "I'll go ahead and draw it.\nSee you on the next page!",
  },
  {
    id = "route104", region = "hoenn", map = "EM_ROUTE104", stage = 0,
    at = { x = 26, y = 71, facing = "left" },
    spots = {
      { x = 28, y = 71, walk = { "right" }, turn = "left" },
      { x = 29, y = 71, walk = { "right", "right" }, turn = "left" },
    },
    leaves = { "left", "left", "left", "left", "left", "left", "left", "left" },
    team = {
      { "SPECIES_STARYU", 5 }, { "SPECIES_BAGON", 5, from = "hard" }, { "first", 7, item = "ITEM_ORAN_BERRY" },
    },
    texts = FIRST,
    bye = "Follow the beach to get to PETALBURG\nWOODS. RUSTBORO CITY is behind it.\\p"
      .. "I'll go ahead and draw it.\nSee you on the next page!",
  },
  {
    id = "route4", region = "kanto", map = "FR_ROUTE_4", stage = 1,
    at = { x = 17, y = 6, facing = "right" },
    spots = { { x = 19, y = 6, walk = { "right" }, turn = "left" } },
    leaves = { "left", "left", "left", "left", "left", "left", "left", "left" },
    team = {
      { "SPECIES_STARYU", 13 }, { "SPECIES_BAGON", 13, from = "hard", moves = DRAGON },
      { "SPECIES_BELDUM", 13, from = "ultra" }, { "SPECIES_GASTLY", 13, moves = GHOST },
      { "first", 15, item = "ITEM_ORAN_BERRY" },
    },
    texts = {
      hello = "{NAME}: {PLAYER}! There you are!\\p"
        .. "PEWTER CITY, done. ROUTE 3, done.\nAnd now, MT. MOON!\\p"
        .. "No sun and no stars in there…\nBut my STARYU shines like one.\\p"
        .. "Have you grown as much as my map?\nLet's see!",
      defeat = "You did! My map is\nfalling behind!",
      victory = "We know the way,\ndon't we?",
      won = "{NAME}: I'll write your name in\ncapital letters, {PLAYER}.",
      lost = "{NAME}: Almost! You're only a\nfinger away, on my map.",
    },
    bye = "Do you know what comes after\nVERMILION CITY? The sea!\\p"
      .. "A captain sails from its pier with\nwhoever has three BADGES.\\p"
      .. "On the other side is HOENN.\nI can't wait to draw it!",
  },
  {
    id = "slateport", region = "hoenn", map = "EM_SLATEPORT_CITY", stage = 1,
    at = { x = 16, y = 54, facing = "down" },
    spots = {
      { x = 17, y = 56, walk = { "right", "down" }, turn = "up" },
      { x = 18, y = 56, walk = { "right", "right", "down" }, turn = "up" },
      { x = 19, y = 56, walk = { "right", "right", "right", "down" }, turn = "up" },
    },
    leaves = { "up", "up", "up", "up", "up", "up" },
    team = {
      { "SPECIES_STARYU", 16 }, { "SPECIES_BAGON", 16, from = "hard", moves = DRAGON },
      { "SPECIES_BELDUM", 16, from = "ultra" }, { "SPECIES_GASTLY", 16, moves = GHOST },
      { "first", 18, item = "ITEM_ORAN_BERRY" },
    },
    texts = {
      hello = "{NAME}: {PLAYER}! There you are!\\p"
        .. "RUSTBORO, done. DEWFORD, done.\nI've got sand in all my pens…\\p"
        .. "But my STARYU shines in the dark,\nso I never got lost.\\p"
        .. "Have you grown as much as my map?\nLet's see!",
      defeat = "You did! My map is\nfalling behind!",
      victory = "We know the way,\ndon't we?",
      won = "{NAME}: I'll write your name in\ncapital letters, {PLAYER}.",
      lost = "{NAME}: Almost! You're only a\nfinger away, on my map.",
    },
    bye = "Do you see all that water?\nIt's still blank on my map!\\p"
      .. "A captain sails from the pier here\nwith whoever has three BADGES.\\p"
      .. "On the other side is KANTO.\nI can't wait to draw it!",
  },
}

-- What he does after a battle, wherever it is.
Mapmaker.REST = "Sit down on my blanket for a while.\nYour POKéMON need a rest."

Mapmaker.landings = {
  {
    region = "kanto", map = "FR_PALLET_TOWN",
    at = { x = 12, y = 16, facing = "left" },
    walk = { "left", "left" }, turn = "right",
    leaves = { "up", "up", "up", "up", "up", "up" },
    bye = "One day the two shores will be on\nthe same sheet.\\p"
      .. "There are eight BADGES here, too.\nI'll see you on the road!",
  },
  {
    region = "hoenn", map = "EM_ROUTE104",
    at = { x = 18, y = 60, facing = "up" },
    walk = { "up", "up", "up", "left" }, turn = "right",
    leaves = { "right", "down", "down", "down", "down", "down", "down" },
    bye = "One day the two shores will be on\nthe same sheet.\\p"
      .. "There are eight BADGES here, too.\nI'll see you on the road!",
  },
}

-- On the beach: `friend` when they have met before.
Mapmaker.LANDED = {
  friend = "{NAME}: {PLAYER}! I knew that boat\nwould bring you!",
  stranger = "Hi! You came on that boat, too?\nI'm {NAME}. I'm a mapmaker.",
  show = "I've been here for some days.\nLook at how much I've drawn!",
}

return Mapmaker
