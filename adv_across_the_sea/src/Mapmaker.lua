-- The rival the two regions share: a young mapmaker who draws Kanto and Hoenn
-- on one sheet.  Who he is, where he waits and what he says until the first
-- trip; MapmakerRoad.lua goes on, and MapmakerFinale.lua is the end.
-- MapmakerJohto.lua adds the third region.
--
-- `stage` counts how far his story is, one for both regions.  A meeting of
-- `meetings` waits while the count is its own:
--
--   at          where he stands, and which way he looks
--   spots       the cells that start it: `walk` is his way to the player's
--               side, `turn` how the player looks at him then
--   leaves      his way out of the screen
--   rest        what he says before he heals the team, when it is not REST
--   level       of his POKéMON (src/MapmakerParties.lua)
--
-- `landings` are where he waits for the boat's first trip to a region; `words`, what
-- he says there when it is not LANDED.
local folder = (...):gsub("[^.]+$", "")
local Mapmaker = {
  parties = require(folder .. "MapmakerParties"), road = require(folder .. "MapmakerRoad"),
  finale = require(folder .. "MapmakerFinale"),
}

Mapmaker.NAME = "ATLAS"
Mapmaker.CLASS = "MAPMAKER"

-- Numbers that no game and no region uses.
Mapmaker.OWN = {
  stage = 0x2FF20, landing = 0x2FF21, -- variables
  seeded = 0x2F20, hidden = { [0] = 0x2F21, [1] = 0x2F22 }, notLanded = 0x2F23, -- flags
  person = 111, lander = 112, -- among the people of a map: at a meeting, by the boat
  trainer = 15001, -- the first of his battles among the trainers
}
Mapmaker.CROSSED = 2 -- the stage from the first trip on

-- `plan`: what he is drawing.
function Mapmaker.firstWords(plan)
  return "Don't move! You're standing right\non my map!\\p" .. plan
    .. "And you are… {PLAYER}?\nThere, I wrote it down.\\p"
    .. "A good map says how strong the\nTRAINERS of a place are, too.\\p"
    .. "Let me take your measure!"
end
local PLAN = "I'm {NAME}. I'm drawing KANTO and\nHOENN on one big sheet.\\p"
  .. "The two of them, and all the sea in\nbetween. Nobody has done it yet!\\p"

local FIRST = {
  hello = Mapmaker.firstWords(PLAN),
  defeat = "Oh, no! I have to draw\nthis part again!",
  victory = "That's one more line\nin my notes.",
  won = "{NAME}: You're off the scale!\nI need a bigger sheet, {PLAYER}.",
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
    level = 6,
    texts = FIRST,
    bye = "The path goes on through VIRIDIAN\nFOREST, up to PEWTER CITY.\\p"
      .. "I'll go ahead and draw it.\nSee you on the next page!",
  },
  {
    id = "route104", region = "hoenn", map = "EM_ROUTE104", stage = 0,
    at = { x = 34, y = 62, facing = "right" },
    spots = {
      { x = 36, y = 61, walk = { "up", "right" }, turn = "left" },
      { x = 36, y = 62, walk = { "right" }, turn = "left" },
      { x = 36, y = 63, walk = { "down", "right" }, turn = "left" },
    },
    leaves = { "left", "left", "left", "left", "up", "left", "left", "left", "left" },
    level = 5,
    texts = FIRST,
    bye = "Follow the beach to get to PETALBURG\nWOODS. RUSTBORO CITY is behind it.\\p"
      .. "I'll go ahead and draw it.\nSee you on the next page!",
  },
  {
    id = "route4", region = "kanto", map = "FR_ROUTE_4", stage = 1,
    at = { x = 17, y = 6, facing = "right" },
    spots = { { x = 19, y = 6, walk = { "right" }, turn = "left" } },
    leaves = { "left", "left", "left", "left", "left", "left", "left", "left" },
    level = 13,
    texts = {
      hello = "{NAME}: {PLAYER}! There you are!\\p"
        .. "PEWTER CITY, done. ROUTE 3, done.\nAnd now, MT. MOON!\\p"
        .. "No sun and no stars in there…\nBut my POKéMON bring the weather!\\p"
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
    -- North of the banner over the way out, which hides who is under it.
    at = { x = 18, y = 3, facing = "down" },
    spots = {
      { x = 16, y = 5, walk = { "left", "left", "down" }, turn = "up" },
      { x = 17, y = 5, walk = { "left", "down" }, turn = "up" },
      { x = 18, y = 5, walk = { "down" }, turn = "up" },
      { x = 19, y = 5, walk = { "right", "down" }, turn = "up" },
      { x = 20, y = 5, walk = { "right", "right", "down" }, turn = "up" },
    },
    leaves = { "up", "up", "up", "up", "up", "up" },
    level = 16,
    texts = {
      hello = "{NAME}: {PLAYER}! There you are!\\p"
        .. "RUSTBORO, done. DEWFORD, done.\nI've got sand in all my pens…\\p"
        .. "A map never shows the weather,\nbut my POKéMON bring their own!\\p"
        .. "Have you grown as much as my map?\nLet's see!",
      defeat = "You did! My map is\nfalling behind!",
      victory = "We know the way,\ndon't we?",
      won = "{NAME}: I'll write your name in\ncapital letters, {PLAYER}.",
      lost = "{NAME}: Almost! You're only a\nfinger away, on my map.",
    },
    bye = "Did you see all that water?\nIt's still blank on my map!\\p"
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

-- All of his battles: their order is their number among the game's trainers.
Mapmaker.battles = {}
for _, list in ipairs({ Mapmaker.meetings, Mapmaker.road, Mapmaker.finale.piers }) do
  for _, meeting in ipairs(list) do Mapmaker.battles[#Mapmaker.battles + 1] = meeting end
end

return Mapmaker
