-- Who the mapmaker brings, by the type of his own first POKéMON, which is the
-- one that loses to the player's.  Each party is about one weather, and one
-- from JOHTO is its star:
--
--   water  rain  KINGDRA, AMPHAROS, FORRETRESS, LUDICOLO, GENGAR
--   fire   sun   HOUNDOOM, ESPEON, HERACROSS, EXEGGUTOR, SALAMENCE
--   grass  sand  TYRANITAR, SKARMORY, AERODACTYL, METAGROSS, CLAYDOL
--
-- These are how they end.  All are as strong as the battle's `level`, and his
-- first one is added last.
local Parties = {}

-- How they begin: [1] his first battle, [2] the second.  `from` is the
-- DIFFICULTY of Advance Difficulty that brings a row; without that mod nobody
-- else comes.  `moves` are for who knows one from a TM; the rest know those of
-- their level.
Parties.early = {
  water = {
    { { "SPECIES_HORSEA" }, { "SPECIES_MAREEP", from = "hard" } },
    {
      { "SPECIES_HORSEA", moves = { "MOVE_RAIN_DANCE", "MOVE_BUBBLE", "MOVE_SMOKESCREEN", "MOVE_LEER" } },
      { "SPECIES_LOTAD", from = "hard" },
      { "SPECIES_PINECO", from = "ultra" },
      { "SPECIES_MAREEP" },
    },
  },
  fire = {
    { { "SPECIES_HOUNDOUR" }, { "SPECIES_EXEGGCUTE", from = "hard" } },
    {
      { "SPECIES_HOUNDOUR", moves = { "MOVE_SUNNY_DAY", "MOVE_EMBER", "MOVE_SMOG", "MOVE_HOWL" } },
      { "SPECIES_BAGON", from = "hard" },
      { "SPECIES_HERACROSS", from = "ultra" },
      { "SPECIES_EXEGGCUTE", moves = { "MOVE_HYPNOSIS", "MOVE_LEECH_SEED", "MOVE_BULLET_SEED", "MOVE_BARRAGE" } },
    },
  },
  grass = {
    { { "SPECIES_LARVITAR" }, { "SPECIES_BALTOY", from = "hard" } },
    {
      { "SPECIES_LARVITAR", moves = { "MOVE_SANDSTORM", "MOVE_BITE", "MOVE_ROCK_SMASH", "MOVE_LEER" } },
      { "SPECIES_BELDUM", from = "hard" },
      { "SPECIES_SKARMORY", from = "ultra" },
      { "SPECIES_BALTOY" },
    },
  },
}

-- What each one is from a level on.  He takes his time with some of them.
Parties.lines = {
  HORSEA = { { 32, "SEADRA" }, { 46, "KINGDRA" } }, MAREEP = { { 15, "FLAAFFY" }, { 30, "AMPHAROS" } },
  PINECO = { { 31, "FORRETRESS" } }, LOTAD = { { 14, "LOMBRE" }, { 36, "LUDICOLO" } },
  GASTLY = { { 25, "HAUNTER" }, { 38, "GENGAR" } },
  HOUNDOUR = { { 24, "HOUNDOOM" } }, ESPEON = {}, HERACROSS = {}, EXEGGCUTE = { { 30, "EXEGGUTOR" } },
  BAGON = { { 30, "SHELGON" }, { 50, "SALAMENCE" } },
  LARVITAR = { { 30, "PUPITAR" }, { 55, "TYRANITAR" } }, SKARMORY = {}, AERODACTYL = {},
  BELDUM = { { 20, "METANG" }, { 45, "METAGROSS" } }, BALTOY = { { 36, "CLAYDOL" } },
}

-- The later battles, from the middle of a region on.  `half` are the moves
-- halfway, when they are others; `final`, once it has grown up; `isLate`, who
-- joins just before the LEAGUE.
Parties.late = {
  water = {
    { "HORSEA", moves = "RAIN_DANCE SURF ICE_BEAM SMOKESCREEN", final = "RAIN_DANCE SURF ICE_BEAM DRAGON_BREATH",
      item = "LEFTOVERS" },
    { "MAREEP", moves = "THUNDER THUNDER_WAVE BODY_SLAM LIGHT_SCREEN" },
    { "LOTAD", moves = "RAIN_DANCE SURF GIGA_DRAIN ICE_BEAM" },
    { "PINECO", moves = "SPIKES EARTHQUAKE EXPLOSION RAPID_SPIN", isLate = true },
    { "GASTLY", moves = "HYPNOSIS SHADOW_BALL PSYCHIC THUNDERBOLT", final = "HYPNOSIS SHADOW_BALL PSYCHIC THUNDER" },
  },
  fire = {
    { "HOUNDOUR", half = "SUNNY_DAY FLAMETHROWER BITE SOLAR_BEAM", moves = "SUNNY_DAY FLAMETHROWER CRUNCH SOLAR_BEAM",
      item = "LEFTOVERS" },
    { "ESPEON", half = "PSYCHIC CALM_MIND QUICK_ATTACK SHADOW_BALL",
      moves = "PSYCHIC CALM_MIND MORNING_SUN SHADOW_BALL" },
    { "HERACROSS", half = "HORN_ATTACK BRICK_BREAK EARTHQUAKE ROCK_TOMB",
      moves = "MEGAHORN BRICK_BREAK EARTHQUAKE ROCK_TOMB" },
    { "EXEGGCUTE", moves = "SUNNY_DAY SOLAR_BEAM PSYCHIC SLEEP_POWDER", isLate = true },
    { "BAGON", moves = "DRAGON_DANCE DRAGON_CLAW AERIAL_ACE FLAMETHROWER",
      final = "DRAGON_DANCE AERIAL_ACE EARTHQUAKE FLAMETHROWER" },
  },
  grass = {
    { "LARVITAR", half = "SANDSTORM ROCK_SLIDE BITE EARTHQUAKE", moves = "SANDSTORM ROCK_SLIDE CRUNCH EARTHQUAKE",
      final = "DRAGON_DANCE ROCK_SLIDE CRUNCH EARTHQUAKE", item = "LEFTOVERS" },
    { "SKARMORY", half = "STEEL_WING DRILL_PECK ROAR TOXIC", moves = "SPIKES DRILL_PECK ROAR TOXIC" },
    { "BELDUM", half = "METAL_CLAW EARTHQUAKE PSYCHIC ROCK_TOMB", moves = "METEOR_MASH EARTHQUAKE PSYCHIC EXPLOSION" },
    { "AERODACTYL", moves = "ROCK_SLIDE EARTHQUAKE AERIAL_ACE TOXIC", isLate = true },
    { "BALTOY", half = "SANDSTORM EARTHQUAKE PSYCHIC ANCIENT_POWER", moves = "SANDSTORM EARTHQUAKE PSYCHIC EXPLOSION" },
  },
}

-- What his first one knows when it has grown up, by the region of its trio.
Parties.firsts = {
  kanto = {
    grass = "SLEEP_POWDER SLUDGE_BOMB EARTHQUAKE GIGA_DRAIN", fire = "DRAGON_DANCE AERIAL_ACE EARTHQUAKE FLAMETHROWER",
    water = "YAWN SURF ICE_BEAM EARTHQUAKE",
  },
  johto = {
    grass = "LEECH_SEED GIGA_DRAIN BODY_SLAM EARTHQUAKE", fire = "FLAMETHROWER EARTHQUAKE BRICK_BREAK AERIAL_ACE",
    water = "SURF CRUNCH ICE_BEAM EARTHQUAKE",
  },
  hoenn = {
    grass = "LEAF_BLADE DRAGON_CLAW EARTHQUAKE LEECH_SEED", fire = "BLAZE_KICK BRICK_BREAK EARTHQUAKE ROCK_SLIDE",
    water = "SURF EARTHQUAKE ICE_BEAM ROCK_TOMB",
  },
}
Parties.GROWN = 36 -- the level every trio has grown up by

return Parties
