-- The places of Johto as its map tells them.  Their squares are those of
-- Emerald's map, 28 by 15 counted from 0, and are arranged as in Johto's own
-- games.
--
--   name    as the game writes it
--   maps    how the names of its maps start, after "JO_"
--   at      its squares: { x, y }, or { x, y, wide, high }
--   under   the square a cave or a tower is in, told apart from what is there
--   town    where Fly lands: in front of the door to this map
--   known   what a save has when the player was there before the places were
--           kept (src/OwnTravel.lua)
--
-- A Pokémon keeps the number of the place where it was met, which is the row
-- here: new ones go at the end, and none is moved or taken out.
return {
  { name = "NEW BARK TOWN", maps = { "NEW_BARK", "ELMS", "PLAYERS_HOUSE", "FRIENDS_HOUSE" }, at = { { 20, 10 } },
    town = "PLAYERS_HOUSE_1F", known = "AIDE_GAVE" },
  { name = "CHERRYGROVE CITY", maps = { "CHERRYGROVE" }, at = { { 15, 10 } }, town = "CHERRYGROVE_CENTER",
    known = "BALLS_GIVEN" },
  { name = "VIOLET CITY", maps = { "VIOLET" }, at = { { 12, 5 } }, town = "VIOLET_CENTER", known = "ZEPHYR_BADGE" },
  { name = "AZALEA TOWN", maps = { "AZALEA", "KURTS", "CHARCOAL" }, at = { { 9, 13 } }, town = "AZALEA_CENTER",
    known = "HIVE_BADGE" },
  { name = "GOLDENROD CITY", maps = { "GOLDENROD", "RADIO_TOWER" }, at = { { 8, 9 } }, town = "GOLDENROD_CENTER",
    known = "PLAIN_BADGE" },
  { name = "ECRUTEAK CITY", maps = { "ECRUTEAK", "SAGES_HALL", "DANCE_THEATER" }, at = { { 10, 3 } },
    town = "ECRUTEAK_CENTER", known = "FOG_BADGE" },
  { name = "OLIVINE CITY", maps = { "OLIVINE" }, at = { { 5, 5 } }, town = "OLIVINE_CENTER", known = "MINERAL_BADGE" },
  { name = "CIANWOOD CITY", maps = { "CIANWOOD", "MANIACS", "PHOTO_STUDIO", "SEERS" }, at = { { 1, 9 } },
    town = "CIANWOOD_CENTER", known = "STORM_BADGE" },
  { name = "MAHOGANY TOWN", maps = { "MAHOGANY", "ROCKET_HIDEOUT" }, at = { { 15, 3 } }, town = "MAHOGANY_CENTER",
    known = "GLACIER_BADGE" },
  { name = "BLACKTHORN CITY", maps = { "BLACKTHORN" }, at = { { 19, 3 } }, town = "BLACKTHORN_CENTER",
    known = "RISING_BADGE" },
  { name = "INDIGO PLATEAU", maps = { "LEAGUE", "WILLS", "KOGAS", "BRUNOS", "KARENS", "LANCES" }, at = { { 24, 5 } },
    town = "LEAGUE_CENTER", known = "CHAMPION" },
  { name = "ROUTE 26", maps = { "ROUTE_26", "LEAGUE_GATE" }, at = { { 24, 6, 1, 5 } } },
  { name = "ROUTE 27", maps = { "ROUTE_27" }, at = { { 21, 10, 3, 1 } } },
  { name = "ROUTE 29", maps = { "ROUTE_29" }, at = { { 16, 10, 4, 1 } } },
  { name = "ROUTE 30", maps = { "ROUTE_30", "BERRY_HOUSE", "MR_POKEMONS" }, at = { { 15, 6, 1, 4 } } },
  { name = "ROUTE 31", maps = { "ROUTE_31" }, at = { { 13, 5, 3, 1 } } },
  { name = "ROUTE 32", maps = { "ROUTE_32" }, at = { { 12, 6, 1, 7 } } },
  { name = "ROUTE 33", maps = { "ROUTE_33" }, at = { { 10, 13, 3, 1 } } },
  { name = "ROUTE 34", maps = { "ROUTE_34", "DAY_CARE" }, at = { { 8, 10, 1, 3 } } },
  { name = "ROUTE 35", maps = { "ROUTE_35" }, at = { { 8, 6, 1, 3 } } },
  { name = "ROUTE 36", maps = { "ROUTE_36" }, at = { { 9, 5, 3, 1 } } },
  { name = "ROUTE 37", maps = { "ROUTE_37" }, at = { { 10, 4 } } },
  { name = "ROUTE 38", maps = { "ROUTE_38" }, at = { { 6, 3, 4, 1 } } },
  { name = "ROUTE 39", maps = { "ROUTE_39", "MOOMOO" }, at = { { 5, 3, 1, 2 } } },
  { name = "ROUTE 40", maps = { "ROUTE_40" }, at = { { 4, 5, 1, 2 } }, sea = true },
  { name = "ROUTE 41", maps = { "ROUTE_41" }, at = { { 4, 7, 1, 3 }, { 2, 9, 2, 1 } }, sea = true },
  { name = "ROUTE 42", maps = { "ROUTE_42" }, at = { { 11, 3, 4, 1 } } },
  { name = "ROUTE 43", maps = { "ROUTE_43" }, at = { { 15, 2 } } },
  { name = "ROUTE 44", maps = { "ROUTE_44" }, at = { { 16, 3, 3, 1 } } },
  { name = "ROUTE 45", maps = { "ROUTE_45" }, at = { { 19, 4, 1, 4 } } },
  { name = "ROUTE 46", maps = { "ROUTE_46" }, at = { { 18, 7, 1, 3 } } },
  { name = "ILEX FOREST", maps = { "ILEX" }, at = { { 8, 13 } } },
  { name = "LAKE OF RAGE", maps = { "LAKE" }, at = { { 15, 1 } } },
  { name = "NATIONAL PARK", maps = { "NATIONAL_PARK" }, at = { { 8, 5 } } },
  { name = "RUINS OF ALPH", maps = { "RUINS" }, at = { { 11, 6 } } },
  { name = "SPROUT TOWER", maps = { "SPROUT" }, under = { 12, 5 } },
  { name = "TIN TOWER", maps = { "TIN_TOWER" }, under = { 10, 3 } },
  { name = "BURNED TOWER", maps = { "BURNED" }, under = { 9, 3 } },
  { name = "OLIVINE LIGHTHOUSE", maps = { "LIGHTHOUSE" }, under = { 5, 5 } },
  { name = "UNION CAVE", maps = { "UNION" }, under = { 12, 12 } },
  { name = "SLOWPOKE WELL", maps = { "SLOWPOKE" }, under = { 9, 13 } },
  { name = "WHIRL ISLANDS", maps = { "WHIRL" }, under = { 4, 8 } },
  { name = "MT. MORTAR", maps = { "MT_MORTAR" }, under = { 12, 3 } },
  { name = "ICE PATH", maps = { "ICE_PATH" }, under = { 17, 3 } },
  { name = "DRAGON'S DEN", maps = { "DRAGON" }, under = { 19, 3 } },
  { name = "DARK CAVE", maps = { "DARK_CAVE" }, under = { 14, 5 } },
  { name = "TOHJO FALLS", maps = { "TOHJO" }, under = { 22, 10 } },
  { name = "VICTORY ROAD", maps = { "VICTORY" }, under = { 24, 6 } },
  { name = "ROUTE 28", maps = { "ROUTE_28" }, at = { { 22, 6, 2, 1 } } },
  { name = "MT. SILVER", maps = { "MT_SILVER" }, at = { { 21, 6 } }, town = "MT_SILVER_CENTER" },
}
