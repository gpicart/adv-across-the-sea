-- The legendary POKéMON of both regions, for the mapmaker's map
-- (src/LegendHunt.lua).
--
--   region  whose numbers `gone` has: the flag its battle leaves, won or caught
--   at      its cell on that region's own map, as src/SeaChart.lua counts them,
--           or the name of one of that sheet's isles
--   place   what the map calls it
--   weather the values of Emerald's variable that bring it out: where it is
--           then, the WEATHER INSTITUTE says
--   roams   walks from route to route; `ask` is who sets it free, and `species`
--           stands for it until then
local WEATHER = { var = "VAR_ABNORMAL_WEATHER_LOCATION", at = { 12, 5 }, place = "WEATHER INSTITUTE" }

return {
  { region = "hoenn", species = "SPECIES_REGIROCK", at = { 9, 5 }, place = "DESERT RUINS",
    gone = "FLAG_DEFEATED_REGIROCK" },
  { region = "hoenn", species = "SPECIES_REGICE", at = { 1, 12 }, place = "ISLAND CAVE",
    gone = "FLAG_DEFEATED_REGICE" },
  { region = "hoenn", species = "SPECIES_REGISTEEL", at = { 14, 4 }, place = "ANCIENT TOMB",
    gone = "FLAG_DEFEATED_REGISTEEL" },
  { region = "hoenn", species = "SPECIES_GROUDON", gone = "FLAG_DEFEATED_GROUDON", ask = WEATHER, weather = {
    { "ROUTE 114", 2, 3 }, { "ROUTE 114", 2, 3 }, { "ROUTE 115", 1, 5 }, { "ROUTE 115", 1, 5 },
    { "ROUTE 116", 4, 7 }, { "ROUTE 116", 4, 7 }, { "ROUTE 118", 11, 8 }, { "ROUTE 118", 11, 8 },
  } },
  { region = "hoenn", species = "SPECIES_KYOGRE", gone = "FLAG_DEFEATED_KYOGRE", ask = WEATHER, weather = {
    [9] = { "ROUTE 105", 1, 12 }, [10] = { "ROUTE 105", 1, 14 }, [11] = { "ROUTE 125", 25, 5 },
    [12] = { "ROUTE 125", 26, 6 }, [13] = { "ROUTE 127", 26, 8 }, [14] = { "ROUTE 127", 26, 9 },
    [15] = { "ROUTE 129", 25, 12 }, [16] = { "ROUTE 129", 25, 12 },
  } },
  { region = "hoenn", species = "SPECIES_RAYQUAZA", at = { 20, 12 }, place = "SKY PILLAR",
    gone = "FLAG_DEFEATED_RAYQUAZA" },
  { region = "hoenn", species = "SPECIES_LATIAS", roams = true, ask = { at = { 5, 13 }, place = "TV NEWS AT HOME" } },
  { region = "kanto", species = "SPECIES_ARTICUNO", at = { 12, 18 }, place = "SEAFOAM ISLANDS",
    gone = "FLAG_FOUGHT_ARTICUNO" },
  { region = "kanto", species = "SPECIES_ZAPDOS", at = { 22, 8 }, place = "POWER PLANT", gone = "FLAG_FOUGHT_ZAPDOS" },
  { region = "kanto", species = "SPECIES_MOLTRES", at = "sevii", place = "MT. EMBER", gone = "FLAG_FOUGHT_MOLTRES" },
  { region = "kanto", species = "SPECIES_MEWTWO", at = { 17, 6 }, place = "CERULEAN CAVE",
    gone = "FLAG_FOUGHT_MEWTWO" },
  { region = "kanto", species = "SPECIES_ENTEI", roams = true, ask = { at = "sevii", place = "CELIO, ONE ISLAND" } },
}
