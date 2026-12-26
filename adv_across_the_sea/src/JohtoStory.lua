-- What Johto's story keeps in the save, and its battles.
--
--   flags   counted from the region's first one.  Up to 0x4FF: from 0x500 on
--           they are those of its trainers (src/RegionStory.lua)
--   vars    counted from the region's first one
--   start   the flags a save that has not met Johto yet begins with
--   fights  { name, class, front = <in src/JohtoCast.lua>, texts, party }:
--           the order is their number among the region's trainers, so new ones
--           go last.  `party` is a row { species, level } for each POKéMON;
--           `starter` is the one that beats the player's first
local JohtoStory = {}

JohtoStory.MET = 0 -- the flag of a save that has met Johto

JohtoStory.flags = {
  SILVER_GONE = 1, -- from the window of the laboratory
  SILVER_OFF_ROAD = 2,
  GRASS_TAKEN = 3, FIRE_TAKEN = 4, WATER_TAKEN = 5, -- from Elm's table
  FRIEND_INSIDE = 6, FRIEND_OUTSIDE = 7,
  AIDE_GAVE = 8,
}
JohtoStory.start = { "SILVER_OFF_ROAD", "FRIEND_OUTSIDE" }

JohtoStory.vars = {
  ELM = 0x20, -- 0 never met, 1 asked for help, 2 a POKéMON was chosen, 3 Silver has shown up
  STARTER = 0x21, -- the type chosen: the order is below
}
JohtoStory.TYPES = { [0] = "grass", "fire", "water" }

JohtoStory.fights = {
  {
    id = "silverRoad", name = "???", class = "TRAINER_CLASS_RIVAL", front = "silver",
    texts = {
      defeat = "Tch… You were lucky.\nThat's all it was.",
      victory = "Just as I thought.\nA waste of time.",
    },
    party = { { "starter", 5 } },
  },
}

return JohtoStory
