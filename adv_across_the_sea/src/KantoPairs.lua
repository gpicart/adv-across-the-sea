-- The trainers of Kanto who fight together (src/TrainerPairs.lua), by their
-- numbers in the region's game, in the order of the road.  Nobody here has
-- more than three POKéMON: with two foes, the game takes three of each.
-- `ending`: what comes after the battle, when each has a scene of their own
-- in the game (src/PairEndings.lua).
return {
  { map = "FR_SSANNE_2F_ROOM4", 483, 127 }, -- GENTLEMAN LAMAR, LASS DAWN
  { map = "FR_SSANNE_2F_ROOM2", 223, 482 }, -- FISHERMAN DALE, GENTLEMAN BROOKS
  { map = "FR_SSANNE_B1F_ROOM1", 224, 140 }, -- FISHERMAN BARNY, SAILOR PHILLIP
  { map = "FR_ROUTE_6", 152, 146 }, -- PICNICKER ISABELLE, CAMPER JEFF
  { map = "FR_ROUTE_6", 145, 151 }, -- CAMPER RICKY, PICNICKER NANCY
  { map = "FR_ROUTE_25", 93, 184 }, -- YOUNGSTER JOEY, HIKER WAYNE
  { map = "FR_ROUTE_11", 98, 100 }, -- YOUNGSTERS DILLON and DAVE
  { map = "FR_ROUTE_8", 128, 173 }, -- LASS PAIGE, SUPER NERD LESLIE
  { map = "FR_CELADON_CITY_GYM", 267, 133 }, -- BEAUTY LORI, LASS LISA
  { map = "FR_ROCKET_HIDEOUT_B4F", 366, 367 }, -- the guards of GIOVANNI's door
  { map = "FR_POKEMON_TOWER_7F", 369, 370, -- the first two GRUNTS, who run away
    ending = { { 369, 1, 3 }, { 370, 1, 6 }, "leave" } },
  { map = "FR_ROUTE_13", 269, 268 }, -- BEAUTIES SHEILA and LOLA
  { map = "FR_ROUTE_14", 209, 196 }, -- BIKERS GERALD and MALIK
  { map = "FR_ROUTE_14", 315, 316 }, -- BIRD KEEPERS BECK and MARLON
  { map = "FR_ROUTE_15", 274, 273 }, -- BEAUTIES OLIVIA and GRACE
  { map = "FR_ROUTE_16", 199, 249 }, -- BIKER LAO, CUE BALL KOJI
  { map = "FR_ROUTE_16", 202, 251 }, -- BIKER RUBEN, CUE BALL CAMRON
  { map = "FR_ROUTE_18", 308, 307 }, -- BIRD KEEPERS RAMIRO and WILTON
  { map = "FR_ROUTE_19", 236, 235 }, -- SWIMMERS REECE and RICHARD
  { map = "FR_ROUTE_19", 277, 278 }, -- SWIMMERS ALICE and CONNIE
  { map = "FR_SAFFRON_CITY_DOJO", 321, 319 }, -- BLACK BELTS HITOSHI and HIDEKI
  { map = "FR_SAFFRON_CITY_DOJO", 320, 318 }, -- BLACK BELTS AARON and MIKE
  { map = "FR_VIRIDIAN_CITY_GYM", 322, 296 }, -- BLACK BELT ATSUSHI, TAMER JASON
  { map = "FR_FIVE_ISLAND_RESORT_GORGEOUS", 562, 564 }, -- PAINTER CELINA, LADY GILLIAN
  { map = "FR_SEVEN_ISLAND_SEVAULT_CANYON_ENTRANCE", 521, 522 }, -- RANGERS NICOLAS and MADELINE
  { map = "FR_SEVEN_ISLAND_SEVAULT_CANYON", 596, 598 }, -- RANGERS JACKSON and KATELYN
  { map = "FR_FIVE_ISLAND_ROCKET_WAREHOUSE", 541, 542 }, -- the two GRUNTS of the first room
  { map = "FR_FIVE_ISLAND_ROCKET_WAREHOUSE", 543, 544, -- the two ADMINS: their words, the way back, and all leave
    ending = { { 543, 5, 7 }, { 544, 4, 7 }, { 543, 17, 18 }, { 544, 8, 17 } } },
}
