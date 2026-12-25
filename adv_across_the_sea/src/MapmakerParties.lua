-- Who the mapmaker brings, by the type of his own first POKéMON, which is the
-- one that loses to the player's.  Each party is about one weather, and one
-- from JOHTO is its star:
--
--   water  rain  KINGDRA, AMPHAROS, FORRETRESS, LUDICOLO, GENGAR
--   fire   sun   HOUNDOOM, ESPEON, HERACROSS, EXEGGUTOR, SALAMENCE
--   grass  sand  TYRANITAR, SKARMORY, AERODACTYL, METAGROSS, CLAYDOL
--
-- These are how they end.  Below, how they begin: [1] his first battle, [2]
-- the second.  All are as strong as the battle's `level`, and his first one is
-- added last.  `from` is the DIFFICULTY of Advance Difficulty that brings a
-- row; without that mod nobody else comes.  `moves` are for who knows one
-- from a TM; the rest know those of their level.
return {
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
