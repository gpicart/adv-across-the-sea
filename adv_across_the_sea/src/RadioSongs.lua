-- The songs that the RADIO plays, by region: `chill` and `battle`, one after
-- another, and `march` and `lullaby`, which go on by themselves.  `song` is
-- Emerald's name for it, which has FireRed's songs too (MUS_RG_...); `name`
-- is what the screen says.  `johto`'s are Crystal's, by the names of
-- src/GscSongs.lua: one that is `crystalOnly` is not in Gold nor Silver.
-- `johtoLent` is for whoever has imported none of the three: what its places
-- have then (src/Place*.lua), and the two of Johto that Emerald keeps.
return {
  johto = {
    chill = {
      { song = "NewBarkTown", name = "NEW BARK TOWN" }, { song = "CherrygroveCity", name = "CHERRYGROVE CITY" },
      { song = "VioletCity", name = "VIOLET CITY" }, { song = "AzaleaTown", name = "AZALEA TOWN" },
      { song = "GoldenrodCity", name = "GOLDENROD CITY" }, { song = "EcruteakCity", name = "ECRUTEAK CITY" },
      { song = "NationalPark", name = "NATIONAL PARK" }, { song = "DancingHall", name = "DANCE THEATER" },
      { song = "SproutTower", name = "SPROUT TOWER" }, { song = "Lighthouse", name = "GLITTER LIGHTHOUSE" },
      { song = "Route26", name = "ROUTE 26" }, { song = "Route29", name = "ROUTE 29" },
      { song = "Route30", name = "ROUTE 30" }, { song = "Route36", name = "ROUTE 36" },
      { song = "Route37", name = "ROUTE 38" }, { song = "LakeOfRage", name = "LAKE OF RAGE" },
      { song = "Surf", name = "OVER THE WATER" }, { song = "Bicycle", name = "ON THE BICYCLE" },
    },
    battle = {
      { song = "JohtoWildBattle", name = "WILD POKéMON" }, { song = "JohtoWildBattleNight", name = "WILD, BY NIGHT" },
      { song = "JohtoTrainerBattle", name = "TRAINER" }, { song = "JohtoGymBattle", name = "GYM LEADER" },
      { song = "RivalBattle", name = "YOUR RIVAL" }, { song = "RocketBattle", name = "TEAM ROCKET" },
      { song = "SuicuneBattle", name = "SUICUNE", crystalOnly = true }, { song = "ChampionBattle", name = "CHAMPION" },
    },
    march = { song = "PokemonMarch", name = "POKéMON MARCH" },
    lullaby = { song = "PokemonLullaby", name = "POKéMON LULLABY" },
  },
  johtoLent = {
    chill = {
      { song = "MUS_LITTLEROOT", name = "NEW BARK TOWN" }, { song = "MUS_RG_VERMILLION", name = "CHERRYGROVE CITY" },
      { song = "MUS_RG_CELADON", name = "GOLDENROD CITY" }, { song = "MUS_RG_FUCHSIA", name = "AZALEA TOWN" },
      { song = "MUS_RG_CINNABAR", name = "CIANWOOD CITY" }, { song = "MUS_RG_ROUTE1", name = "ROUTE 29" },
      { song = "MUS_RG_ROUTE3", name = "ROUTE 32" }, { song = "MUS_RG_ROUTE24", name = "ROUTE 34" },
      { song = "MUS_GSC_ROUTE38", name = "ROUTE 38" }, { song = "MUS_RG_SURF", name = "OVER THE WATER" },
    },
    battle = {
      { song = "MUS_RG_VS_WILD", name = "WILD POKéMON" }, { song = "MUS_RG_VS_TRAINER", name = "TRAINER" },
      { song = "MUS_RG_VS_GYM_LEADER", name = "GYM LEADER" }, { song = "MUS_C_VS_LEGEND_BEAST", name = "SUICUNE" },
      { song = "MUS_RG_VS_CHAMPION", name = "CHAMPION" },
    },
    march = { song = "MUS_RG_FOLLOW_ME", name = "FOLLOW ME" },
    lullaby = { song = "MUS_RG_SLOW_PALLET", name = "PALLET TOWN, SLOWLY" },
  },
  kanto = {
    chill = {
      { song = "MUS_RG_PALLET", name = "PALLET TOWN" }, { song = "MUS_RG_PEWTER", name = "PEWTER CITY" },
      { song = "MUS_RG_VERMILLION", name = "VERMILION CITY" }, { song = "MUS_RG_CELADON", name = "CELADON CITY" },
      { song = "MUS_RG_FUCHSIA", name = "FUCHSIA CITY" }, { song = "MUS_RG_CINNABAR", name = "CINNABAR ISLAND" },
      { song = "MUS_RG_ROUTE1", name = "ROUTE 1" }, { song = "MUS_RG_ROUTE3", name = "ROUTE 3" },
      { song = "MUS_RG_ROUTE11", name = "ROUTE 11" }, { song = "MUS_RG_ROUTE24", name = "ROUTE 24" },
      { song = "MUS_RG_SS_ANNE", name = "S.S. ANNE" }, { song = "MUS_RG_SURF", name = "OVER THE WATER" },
      { song = "MUS_RG_SEVII_123", name = "ONE ISLAND" }, { song = "MUS_RG_SEVII_45", name = "FOUR ISLAND" },
      { song = "MUS_RG_SEVII_67", name = "SIX ISLAND" }, { song = "MUS_RG_SEVII_ROUTE", name = "SEVII ROADS" },
    },
    battle = {
      { song = "MUS_RG_VS_WILD", name = "WILD POKéMON" }, { song = "MUS_RG_VS_TRAINER", name = "TRAINER" },
      { song = "MUS_RG_VS_GYM_LEADER", name = "GYM LEADER" }, { song = "MUS_RG_VS_CHAMPION", name = "CHAMPION" },
      { song = "MUS_RG_VS_MEWTWO", name = "MEWTWO" }, { song = "MUS_RG_VS_DEOXYS", name = "DEOXYS" },
      { song = "MUS_RG_ENCOUNTER_RIVAL", name = "YOUR RIVAL" },
    },
    march = { song = "MUS_RG_FOLLOW_ME", name = "FOLLOW ME" },
    lullaby = { song = "MUS_RG_SLOW_PALLET", name = "PALLET TOWN, SLOWLY" },
  },
  hoenn = {
    chill = {
      { song = "MUS_LITTLEROOT", name = "LITTLEROOT TOWN" }, { song = "MUS_OLDALE", name = "OLDALE TOWN" },
      { song = "MUS_PETALBURG", name = "PETALBURG CITY" }, { song = "MUS_RUSTBORO", name = "RUSTBORO CITY" },
      { song = "MUS_DEWFORD", name = "DEWFORD TOWN" }, { song = "MUS_SLATEPORT", name = "SLATEPORT CITY" },
      { song = "MUS_VERDANTURF", name = "VERDANTURF TOWN" }, { song = "MUS_FALLARBOR", name = "FALLARBOR TOWN" },
      { song = "MUS_FORTREE", name = "FORTREE CITY" }, { song = "MUS_LILYCOVE", name = "LILYCOVE CITY" },
      { song = "MUS_SOOTOPOLIS", name = "SOOTOPOLIS CITY" }, { song = "MUS_ROUTE101", name = "ROUTE 101" },
      { song = "MUS_ROUTE104", name = "ROUTE 104" }, { song = "MUS_ROUTE110", name = "ROUTE 110" },
      { song = "MUS_ROUTE113", name = "ROUTE 113" }, { song = "MUS_ROUTE119", name = "ROUTE 119" },
      { song = "MUS_ROUTE120", name = "ROUTE 120" }, { song = "MUS_SURF", name = "OVER THE WATER" },
    },
    battle = {
      { song = "MUS_VS_WILD", name = "WILD POKéMON" }, { song = "MUS_VS_TRAINER", name = "TRAINER" },
      { song = "MUS_VS_RIVAL", name = "YOUR RIVAL" }, { song = "MUS_VS_GYM_LEADER", name = "GYM LEADER" },
      { song = "MUS_VS_AQUA_MAGMA", name = "AQUA AND MAGMA" },
      { song = "MUS_VS_AQUA_MAGMA_LEADER", name = "MAXIE AND ARCHIE" },
      { song = "MUS_VS_REGI", name = "THE THREE REGIS" }, { song = "MUS_VS_KYOGRE_GROUDON", name = "KYOGRE, GROUDON" },
      { song = "MUS_VS_RAYQUAZA", name = "RAYQUAZA" }, { song = "MUS_VS_ELITE_FOUR", name = "ELITE FOUR" },
      { song = "MUS_VS_CHAMPION", name = "CHAMPION" }, { song = "MUS_VS_FRONTIER_BRAIN", name = "FRONTIER BRAIN" },
    },
    march = { song = "MUS_FOLLOW_ME", name = "FOLLOW ME" },
    lullaby = { song = "MUS_VERDANTURF", name = "VERDANTURF TOWN" },
  },
}
