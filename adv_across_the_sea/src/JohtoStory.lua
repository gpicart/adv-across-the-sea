-- What Johto's story keeps in the save, and its battles.
--
--   flags   counted from the region's first one.  Up to 0x4FF: from 0x500 on
--           they are those of its trainers (src/RegionStory.lua)
--   vars    counted from the region's first one
--   start   the flags a save that has not met Johto yet begins with
--   fieldMoves  the badge that each move out of battle asks for
--   marts   what is sold, by the name of each list
--   fights  { name, class, front = <in src/JohtoPortraits.lua>, texts, party },
--           or `like`, a kind of trainer of the region across the sea, in
--           place of class and front; `title` is another name for the
--           kind, `woman` the first woman of it, and `clever` who chooses
--           well; `face` is whose picture of that region it is, by their
--           name, `seen` the picture that Emerald itself has under that name,
--           and `league` a battle of the LEAGUE, that begins again
--           from the first when it is lost (src/OwnTrainers.lua); `boss`
--           who is one for the other mods though their kind is not
--           (src/DrawnRegion.lua):
--           the order is their number among the region's trainers, so new ones
--           go last.  `party` is a row { species, level } for each POKéMON;
--           `starter` is the one that beats the player's first, `grown` so
--           many times.  `few` is what TWINS say to who has not got two
--           POKéMON for them; `beside` the battle of who fights together with
--           this one, and `ally` who helps the player then (src/OwnDuos.lua)
local folder = (...):gsub("[^.]+$", "")
local BeachFights = require(folder .. "BeachFights")
local CoupleFights = require(folder .. "CoupleFights")
local DragonFights = require(folder .. "DragonFights")
local DuoFights = require(folder .. "DuoFights")
local HillFights = require(folder .. "HillFights")
local LeagueFights = require(folder .. "LeagueFights")
local LeagueRoadFights = require(folder .. "LeagueRoadFights")
local MortarFights = require(folder .. "MortarFights")
local RuinFights = require(folder .. "RuinFights")
local RadioFights = require(folder .. "RadioFights")
local RocketFights = require(folder .. "RocketFights")
local SeaFights = require(folder .. "SeaFights")
local SilverFights = require(folder .. "SilverFights")
local SilverRematches = require(folder .. "SilverRematches")

local JohtoStory = {}

JohtoStory.MET = 0 -- the flag of a save that has met Johto

JohtoStory.flags = {
  SILVER_GONE = 1, -- from the window of the laboratory
  SILVER_OFF_ROAD = 2,
  GRASS_TAKEN = 3, FIRE_TAKEN = 4, WATER_TAKEN = 5, -- from Elm's table
  FRIEND_INSIDE = 6, FRIEND_OUTSIDE = 7,
  AIDE_GAVE = 8, -- the potions
  BALLS_GIVEN = 9, -- by the aide: from then on they are sold, too
  GUIDE_INSIDE = 10, GUIDE_OUTSIDE = 11, -- of his home in Cherrygrove
  MYSTIC_WATER_GIVEN = 12, TUSCANY_GAVE = 13, BERRY_GIVEN = 14,
  OAK_LEFT = 15, -- MR. POKéMON's
  ROAD_QUIET = 16, ROAD_BUSY = 17, -- the fight in the middle of Route 30
  ROUTE_29_POTION = 18, ROUTE_30_ANTIDOTE = 19, ROUTE_30_HIDDEN_POTION = 20,
  OFFICER_GONE = 21, -- from the laboratory
  ROUTE_31_POTION = 22, ROUTE_31_BALL = 23,
  EARL_INSIDE = 24, EARL_OUTSIDE = 25, -- of his academy
  VIOLET_BALL = 26, VIOLET_CANDY = 27, VIOLET_HIDDEN_POTION = 28,
  TOWER_1F_ITEM = 29, TOWER_2F_ITEM = 30, TOWER_3F_POTION = 31, TOWER_3F_ROPE = 32,
  SILVER_LEFT_TOWER = 33, FLASH_GIVEN = 34,
  FALKNER_TM = 35,
  AIDE_AWAY = 36, -- from Violet's CENTER, where he brings the EGG
  SEED_GIVEN = 37,
  ROUTE_32_BALL = 38, ROUTE_32_REPEL = 39, ROUTE_32_HIDDEN_BALL = 40, ROUTE_32_HIDDEN_POTION = 41,
  OLD_ROD_GIVEN = 42,
  UNION_BALL = 43, UNION_X_ATTACK = 44, UNION_POTION = 45, UNION_AWAKENING = 46,
  KURT_OUT = 47, KURT_IN_WELL = 48, -- where he is not seen
  WELL_OPEN = 49, ROCKETS_GONE = 50, SLOWPOKE_AWAY = 51, -- from the town
  WELL_POTION = 52, SILVER_OFF_AZALEA = 53, AZALEA_HIDDEN_HEAL = 54, BUGSY_TM = 55,
  DUCK_AWAY = 56, -- the FARFETCH'D; 57 to 59 are free
  COLLIER_AWAY = 60, CUT_GIVEN = 61, CHARCOAL_GIVEN = 62, GREAT_BALLS_GIVEN = 63,
  ILEX_REVIVE = 64, ILEX_X_ATTACK = 65, ILEX_ANTIDOTE = 66, ILEX_ETHER = 67,
  ILEX_HIDDEN_ETHER = 68, ILEX_HIDDEN_POTION = 69, ILEX_HIDDEN_HEAL = 70,
  ROUTE_34_HIDDEN_CANDY = 71, ROUTE_34_HIDDEN_POTION = 72, ROUTE_34_NUGGET = 73,
  BICYCLE_GIVEN = 74, WHITNEY_TM = 75, STORE_GIFT_GIVEN = 76,
  FLORIA_OFF_ROAD = 77, FLORIA_OFF_SHOP = 78, -- of the FLOWER SHOP
  TREE_FELL = 79, -- the odd one of Route 36
  KENYA_GIVEN = 80, KENYA_READ = 81, KENYA_THANKED = 82, -- a letter and who carries it
  ROUTE_35_BALL = 83, SOOTHE_BELL_GIVEN = 84, PARK_HEAL = 85, PARK_DIG = 86, PARK_HIDDEN_HEAL = 87,
  ROCK_SMASH_GIVEN = 88, ARTHUR_GAVE = 89, SUNNY_GAVE = 90, ROUTE_37_HIDDEN_ETHER = 91,
  ECRUTEAK_HIDDEN_POTION = 92, ITEMFINDER_GIVEN = 93, BILL_AWAY = 94,
  NAOKO_DANCED = 95, SAYO_DANCED = 96, ZUKI_DANCED = 97, KUNI_DANCED = 98, MIKI_DANCED = 99, -- the KIMONO GIRLS
  SURF_GIVEN = 104,
  SILVER_LEFT_BURNED = 105, SEARCHERS_OFF_TOWER = 106, BEASTS_GONE = 107, EUSINE_OFF_CELLAR = 108,
  BURNED_HP_UP = 109, BURNED_HIDDEN_ETHER = 110, BURNED_HIDDEN_BALL = 111, BURNED_ETHER = 112,
  MORTY_OFF_GYM = 113, MORTY_TM = 114,
  -- Who does not take part today in the BUG-CATCHING CONTEST.
  CONTEST_DON = 115, CONTEST_ED = 116, CONTEST_NICK = 117, CONTEST_WILLIAM = 118, CONTEST_BENNY = 119,
  CONTEST_BARRY = 120, CONTEST_CINDY = 121, CONTEST_JOSH = 122, CONTEST_SAMUEL = 123, CONTEST_KIPP = 124,
  -- From Route 38 to the sea.
  FACADE_GIVEN = 125, ROUTE_39_HIDDEN_NUGGET = 126,
  SILVER_LEFT_OLIVINE = 127, GOOD_ROD_GIVEN = 128, STRENGTH_GIVEN = 129,
  LIGHTHOUSE_ETHER = 130, LIGHTHOUSE_CANDY = 131, LIGHTHOUSE_REPEL = 132, LIGHTHOUSE_BALL = 133,
  LIGHTHOUSE_POTION = 134, LIGHTHOUSE_HIDDEN_POTION = 135,
  JASMINE_OFF_TOWER = 136, JASMINE_OFF_GYM = 137, JASMINE_TM = 138,
  MONICA_GAVE = 139, ROUTE_40_HIDDEN_POTION = 140, ROUTE_41_HIDDEN_ETHER = 141,
  FLY_GIVEN = 142, SECRETPOTION_GIVEN = 143, SHUCKLE_GIVEN = 144, CHUCK_TM = 145,
  CIANWOOD_HIDDEN_REVIVE = 146, CIANWOOD_HIDDEN_ETHER = 147,
  SUICUNE_OFF_CIANWOOD = 148, EUSINE_OFF_CIANWOOD = 149,
  -- From Route 42 to the LAKE OF RAGE.
  ROUTE_42_ULTRA_BALL = 150, ROUTE_42_SUPER_POTION = 151, ROUTE_42_HIDDEN_POTION = 152, SUICUNE_OFF_ROUTE_42 = 153,
  GYM_GUARD_GONE = 154, ROUTE_43_ETHER = 155, SLUDGE_BOMB_GIVEN = 156, TOLL_OFFICER_AWAY = 157,
  LAKE_ELIXIR = 158, LAKE_TORMENT = 159, LAKE_HIDDEN_RESTORE = 160, LAKE_HIDDEN_CANDY = 161, LAKE_HIDDEN_POTION = 162,
  RED_GYARADOS_GONE = 163, LANCE_ASKED = 164, LANCE_OFF_LAKE = 165, WESLEY_GAVE = 166, HIDDEN_POWER_GIVEN = 167,
  -- TEAM ROCKET's hideout.  HIDEOUT_GONE: nobody is left in it.
  LANCE_OFF_SHOP = 168, CABINET_GONE = 169, GRANNY_AWAY = 170, HIDEOUT_GONE = 171,
  GUARD_1_AWAY = 172, GUARD_2_AWAY = 173,
  B1F_HYPER_POTION = 174, B1F_NUGGET = 175, B1F_GUARD_SPEC = 176, B1F_HIDDEN_REVIVE = 177,
  B2F_THIEF = 178, B2F_HIDDEN_HEAL = 179,
  B3F_PROTEIN = 180, B3F_X_SPECIAL = 181, B3F_FULL_HEAL = 182, B3F_ICE_HEAL = 183, B3F_ULTRA_BALL = 184,
  LANCE_OFF_B3F = 185, SILVER_OFF_B3F = 186, FIRST_PASSWORD = 187, SECOND_PASSWORD = 188, OFFICE_OPEN = 189,
  PETREL_GONE = 190, MACHINE_OPEN = 191, ARIANA_GONE = 192, LANCE_OFF_B2F = 193,
  ELECTRODE_1 = 194, ELECTRODE_2 = 195, ELECTRODE_3 = 196, ELECTRODE_4 = 197, ELECTRODE_5 = 198, ELECTRODE_6 = 199,
  PRYCE_TM = 200, SAGE_ASIDE = 201,
  GUARD_3_AWAY = 202, GUARD_4_AWAY = 203, GUARD_5_AWAY = 204, LANCE_OFF_STAIRS = 205,
  -- The RADIO TOWER in the hands of TEAM ROCKET, and what is under the city.
  RADIO_ROCKETS_OFF = 206, CITY_AWAY = 207, TOWER_GUARD_OFF = 208, TOWER_GUARD_ASIDE_OFF = 209,
  FALSE_DIRECTOR_OFF = 210, PETREL_OFF_TOWER = 211, SHUTTER_OPEN = 212, CARD_KEY_GIVEN = 213, BASEMENT_OPEN = 214,
  SILVER_OFF_UNDERGROUND = 215, DIRECTOR_OFF_TOWER = 216, DIRECTOR_OFF_OFFICE = 217, SUNNY_DAY_GIVEN = 218,
  MARY_GAVE = 219, SCOUT_GONE = 220, BARGAIN_TAKEN = 221, TOWER_ULTRA_BALL = 222,
  DOOR_1 = 223, DOOR_2 = 224, DOOR_3 = 225, DOOR_4 = 226, DOOR_5 = 227, DOOR_6 = 228, DOOR_7 = 229, DOOR_8 = 230,
  DOOR_9 = 231, DOOR_10 = 232, DOOR_11 = 233, SWITCH_1 = 234, SWITCH_2 = 235, SWITCH_3 = 236, EMERGENCY = 237,
  SWITCH_SMOKE_BALL = 238, SWITCH_FULL_HEAL = 239, SWITCH_HIDDEN_POTION = 240, SWITCH_HIDDEN_REVIVE = 241,
  WAREHOUSE_ETHER = 242, WAREHOUSE_TAUNT = 243, WAREHOUSE_ULTRA_BALL = 244,
  CELLAR_ETHER = 245, CELLAR_COIN = 246, CELLAR_HEAL = 247,
  -- The boulders of the ICE PATH: gone from where they were, and not yet seen
  -- on the floor below.
  ICE_BOULDER_1 = 248, ICE_BOULDER_2 = 249, ICE_BOULDER_3 = 250, ICE_BOULDER_4 = 251,
  ICE_STONE_1 = 252, ICE_STONE_2 = 253, ICE_STONE_3 = 254, ICE_STONE_4 = 255,
  -- The badges of Johto, in their order.
  ZEPHYR_BADGE = 0x100, HIVE_BADGE = 0x101, PLAIN_BADGE = 0x102, FOG_BADGE = 0x103,
  STORM_BADGE = 0x104, MINERAL_BADGE = 0x105, GLACIER_BADGE = 0x106, RISING_BADGE = 0x107,
  -- After the badges.
  CELLAR_ULTRA_BALL = 0x108, UNDERGROUND_COIN_CASE = 0x109, UNDERGROUND_HIDDEN_HEAL = 0x10a,
  UNDERGROUND_HIDDEN_POTION = 0x10b, UNDERGROUND_HIDDEN_ANTIDOTE = 0x10c,
  -- Route 44 and the ICE PATH.
  ROUTE_44_REVIVE = 0x10d, ROUTE_44_ULTRA_BALL = 0x10e, ROUTE_44_REPEL = 0x10f, ROUTE_44_HIDDEN_ELIXIR = 0x110,
  ICE_WATERFALL = 0x111, ICE_PP_UP = 0x112, ICE_PROTEIN = 0x113, ICE_IRON = 0x114, ICE_HIDDEN_POTION = 0x115,
  ICE_FULL_HEAL = 0x116, ICE_MAX_POTION = 0x117, ICE_HIDDEN_CARBOS = 0x118, ICE_REST = 0x119, ICE_HIDDEN_HEAL = 0x11a,
  ICE_NEVER_MELT_ICE = 0x11b,
  -- Blackthorn City: the boulders of its GYM, and the steps they are in the
  -- lava, not seen while the flag is set.
  GYM_BOULDER_1 = 0x11c, GYM_BOULDER_2 = 0x11d, GYM_BOULDER_3 = 0x11e, GYM_BOULDER_4 = 0x11f, GYM_BOULDER_5 = 0x120,
  GYM_BOULDER_6 = 0x121, GYM_STEP_1 = 0x122, GYM_STEP_2 = 0x123, GYM_STEP_3 = 0x124,
  CLAIR_OFF_GYM = 0x125, CLAIR_OFF_SHRINE = 0x126, CLAIR_OFF_DEN = 0x127, DEN_OPEN = 0x128, DEN_GUARD_ASIDE_OFF = 0x129,
  SANTOS_GAVE = 0x12a, DEN_FANG = 0x12b, DEN_CALCIUM = 0x12c, DEN_ELIXIR = 0x12d, DEN_HIDDEN_REVIVE = 0x12e,
  DEN_HIDDEN_POTION = 0x12f, DEN_HIDDEN_ELIXIR = 0x130, DEN_WHIRLPOOL_CALM = 0x131, MASTER_BALL_GIVEN = 0x132,
  -- Routes 45 and 46, and the DARK CAVE.
  ROUTE_45_NUGGET = 0x133, ROUTE_45_REVIVE = 0x134, ROUTE_45_ELIXIR = 0x135, ROUTE_45_MAX_POTION = 0x136,
  ROUTE_45_HIDDEN_PP_UP = 0x137, ROUTE_46_X_SPEED = 0x138,
  DARK_CAVE_POTION = 0x139, DARK_CAVE_FULL_HEAL = 0x13a, DARK_CAVE_HYPER_POTION = 0x13b, DARK_CAVE_DIRE_HIT = 0x13c,
  DARK_CAVE_HIDDEN_ELIXIR = 0x13d, BLACK_GLASSES_GIVEN = 0x13e, DARK_CAVE_REVIVE = 0x13f, DARK_CAVE_TM = 0x140,
  -- Routes 27 and 26, and the TOHJO FALLS.
  ROUTE_27_RARE_CANDY = 0x141, ROUTE_27_TM = 0x142, SANDSTORM_GIVEN = 0x143, TOHJO_MOON_STONE = 0x144,
  ROUTE_26_MAX_ELIXIR = 0x145,
  -- VICTORY ROAD.
  SILVER_OFF_VICTORY_ROAD = 0x146, VICTORY_ROAD_TM = 0x147, VICTORY_ROAD_MAX_REVIVE = 0x148,
  VICTORY_ROAD_FULL_RESTORE = 0x149, VICTORY_ROAD_FULL_HEAL = 0x14A, VICTORY_ROAD_HP_UP = 0x14B,
  VICTORY_ROAD_HIDDEN_MAX_POTION = 0x14C, VICTORY_ROAD_HIDDEN_FULL_HEAL = 0x14D,
  -- The LEAGUE: who lost and who still waits for the player, in this try
  -- (src/OwnLeague.lua), and CHAMPION for good.
  WILL_BEATEN = 0x14E, KOGA_BEATEN = 0x14F, BRUNO_BEATEN = 0x150, KAREN_BEATEN = 0x151, LANCE_BEATEN = 0x152,
  WILL_WAITS = 0x153, KOGA_WAITS = 0x154, BRUNO_WAITS = 0x155, KAREN_WAITS = 0x156, LANCE_WAITS = 0x157,
  OAK_OFF_LEAGUE = 0x158, MARY_OFF_LEAGUE = 0x159, CHAMPION = 0x15A,
  LEAGUE_GATE_OPEN = 0x15B, LEAGUE_GUARD_ASIDE_OFF = 0x15C,
  -- The WHIRL ISLANDS, and LUGIA under them.
  ROUTE_41_CALM_1 = 0x15D, ROUTE_41_CALM_2 = 0x15E, ROUTE_41_CALM_3 = 0x15F, ROUTE_41_CALM_4 = 0x160,
  WHIRL_NE_ULTRA_BALL = 0x161, WHIRL_SW_ULTRA_BALL = 0x162, WHIRL_B1F_FULL_RESTORE = 0x163, WHIRL_B1F_CARBOS = 0x164,
  WHIRL_B1F_CALCIUM = 0x165, WHIRL_B1F_NUGGET = 0x166, WHIRL_B1F_ESCAPE_ROPE = 0x167,
  WHIRL_HIDDEN_RARE_CANDY = 0x168, WHIRL_HIDDEN_ULTRA_BALL = 0x169, WHIRL_HIDDEN_FULL_RESTORE = 0x16A,
  WHIRL_B2F_FULL_RESTORE = 0x16B, WHIRL_B2F_MAX_REVIVE = 0x16C, WHIRL_B2F_MAX_ELIXIR = 0x16D,
  SILVER_WING_GIVEN = 0x16E, LUGIA_OFF_ISLANDS = 0x16F, LUGIA_MET = 0x170,
  -- The TIN TOWER: SUICUNE on its first floor, and HO-OH on its roof.
  TIN_KEEPER_ASIDE = 0x171, RAIKOU_OFF_TIN = 0x172, SUICUNE_OFF_TIN = 0x173, EUSINE_OFF_TIN = 0x174,
  TIN_WATCHERS_OFF = 0x175, TIN_WISE_OFF = 0x176, RAINBOW_WING_GIVEN = 0x177, HO_OH_OFF_ROOF = 0x178,
  HO_OH_MET = 0x179, TIN_FULL_HEAL = 0x17A, TIN_ULTRA_BALL = 0x17B, TIN_PP_UP = 0x17C, TIN_ESCAPE_ROPE = 0x17D,
  TIN_HIDDEN_MAX_POTION = 0x17E, TIN_RARE_CANDY = 0x17F, TIN_HIDDEN_FULL_RESTORE = 0x180,
  TIN_HIDDEN_CARBOS = 0x181, TIN_MAX_POTION = 0x182, TIN_MAX_REVIVE = 0x183, TIN_NUGGET = 0x184,
  TIN_MAX_ELIXIR = 0x185, TIN_FULL_RESTORE = 0x186, TIN_HP_UP = 0x187,
  -- Under Union Cave.
  UNION_TM = 0x188, UNION_X_DEFEND = 0x189, UNION_ELIXIR = 0x18A, UNION_HYPER_POTION = 0x18B, LAPRAS_AWAY = 0x18C,
  -- In the RUINS OF ALPH: the pictures that are whole, the walls that are open.
  RUINS_SOLVED_KABUTO = 0x18D, RUINS_SOLVED_OMANYTE = 0x18E, RUINS_SOLVED_AERODACTYL = 0x18F,
  RUINS_SOLVED_HO_OH = 0x190, RUINS_WALL_KABUTO = 0x191, RUINS_WALL_OMANYTE = 0x192,
  RUINS_WALL_AERODACTYL = 0x193, RUINS_WALL_HO_OH = 0x194, RUINS_KABUTO_1 = 0x195, RUINS_KABUTO_2 = 0x196,
  RUINS_KABUTO_3 = 0x197, RUINS_KABUTO_4 = 0x198, RUINS_OMANYTE_1 = 0x199, RUINS_OMANYTE_2 = 0x19A,
  RUINS_OMANYTE_3 = 0x19B, RUINS_OMANYTE_4 = 0x19C, RUINS_AERODACTYL_1 = 0x19D, RUINS_AERODACTYL_2 = 0x19E,
  RUINS_AERODACTYL_3 = 0x19F, RUINS_AERODACTYL_4 = 0x1A0, RUINS_HO_OH_1 = 0x1A1, RUINS_HO_OH_2 = 0x1A2,
  RUINS_HO_OH_3 = 0x1A3, RUINS_HO_OH_4 = 0x1A4, RUINS_PRIZE = 0x1A5, RUINS_VISITORS_OFF = 0x1A6,
  RUINS_SCHOLAR_OFF = 0x1A7,
  SAW_GOLDENROD_STATION = 0x1A8, DOLL_GIVEN = 0x1A9, PASS_GIVEN = 0x1AA, -- for the MAGNET TRAIN
  ENTEI_OFF_TIN = 0x1AB,
  -- Caught in any region (src/OneOfEach.lua).
  SUICUNE_CAUGHT = 0x1AC, HO_OH_CAUGHT = 0x1AD, LUGIA_CAUGHT = 0x1AE,
  -- MT. MORTAR, from its hall to the bottom.
  MORTAR_1F_ETHER = 0x1AF, MORTAR_1F_REVIVE = 0x1B0, MORTAR_1F_HIDDEN_POTION = 0x1B1,
  MORTAR_INSIDE_ESCAPE_ROPE = 0x1B2, MORTAR_INSIDE_MAX_REVIVE = 0x1B3, MORTAR_INSIDE_HYPER_POTION = 0x1B4,
  MORTAR_INSIDE_MAX_POTION = 0x1B5, MORTAR_INSIDE_NUGGET = 0x1B6, MORTAR_INSIDE_IRON = 0x1B7,
  MORTAR_INSIDE_ULTRA_BALL = 0x1B8, MORTAR_INSIDE_HIDDEN_REPEL = 0x1B9,
  MORTAR_2F_MAX_POTION = 0x1BA, MORTAR_2F_RARE_CANDY = 0x1BB, MORTAR_2F_BULK_UP = 0x1BC,
  MORTAR_2F_DRAGON_SCALE = 0x1BD, MORTAR_2F_ELIXIR = 0x1BE, MORTAR_2F_ESCAPE_ROPE = 0x1BF,
  MORTAR_2F_HIDDEN_RESTORE = 0x1C0,
  MORTAR_B1F_HYPER_POTION = 0x1C1, MORTAR_B1F_CARBOS = 0x1C2, MORTAR_B1F_FULL_RESTORE = 0x1C3,
  MORTAR_B1F_MAX_ETHER = 0x1C4, MORTAR_B1F_PP_UP = 0x1C5, MORTAR_B1F_HIDDEN_REVIVE = 0x1C6,
  KIYO_BEATEN = 0x1C7, TYROGUE_GIVEN = 0x1C8,
  WELL_TM = 0x1C9, KINGS_ROCK_GIVEN = 0x1CA, -- under the SLOWPOKE WELL
  TRADED_MUSCLE = 0x1CB, TRADED_ROCKY = 0x1CC, TRADED_VOLTY = 0x1CD, TRADED_DORIS = 0x1CE, -- src/JohtoTrades.lua
  -- Route 28 and MT. SILVER, with who waits at its top.
  SILVER_ROAD_OPEN = 0x1CF, SILVER_GUARD_ASIDE_OFF = 0x1D0, STEEL_WING_GIVEN = 0x1D1, ROUTE_28_HIDDEN_CANDY = 0x1D2,
  MT_SILVER_HIDDEN_RESTORE = 0x1D3, SILVER_1F_MAX_ELIXIR = 0x1D4, SILVER_1F_PROTEIN = 0x1D5,
  SILVER_1F_ESCAPE_ROPE = 0x1D6, SILVER_1F_ULTRA_BALL = 0x1D7, SILVER_1F_HIDDEN_DIRE_HIT = 0x1D8,
  SILVER_1F_HIDDEN_BALL = 0x1D9, SILVER_2F_CALCIUM = 0x1DA, SILVER_2F_ULTRA_BALL = 0x1DB, SILVER_2F_PP_UP = 0x1DC,
  SILVER_2F_HIDDEN_POTION = 0x1DD, SILVER_ROOMS_REVIVE = 0x1DE, SILVER_ROOMS_RESTORE = 0x1DF, RED_GONE = 0x1E0,
  SILVER_OFF_DEN = 0x1E1, SILVER_ANSWERED = 0x1E2, SILVER_OFF_CENTER = 0x1E3, -- src/SilverWeek.lua
  RADIO_GIVEN = 0x1E4, BUENA_NUMBER = 0x1E5, -- her number is in the PHONE
  QUIZ_WON = 0x1E6, -- the three questions of the RADIO TOWER
  FRIEDA_GAVE = 0x1E7, ROAR_GIVEN = 0x1E8, PORT_HIDDEN_PROTEIN = 0x1E9, SOFT_SAND_GIVEN = 0x1EA,
  ODD_EGG_GIVEN = 0x1EB, -- by the DAY-CARE MAN
  BUGSY_U_TURN = 0x1EC, -- his TM of it, that needs Advance Movesets
  KENYA_LETTER = 0x1ED, -- it was MAIL when it was given (src/KenyaLetter.lua)
  BILL_OFF_HOME = 0x1EE,
  OLDER_BARBER_OFF = 0x1EF, YOUNGER_BARBER_OFF = 0x1F0, -- src/Haircuts.lua
  PARK_OFFICER_OFF_DESK = 0x1F1, PARK_OFFICER_OFF_DOOR = 0x1F2, -- src/ContestSteps.lua
  -- Who is not at the gate while the CONTEST is judged (src/ContestLineUp.lua).
  JUDGED_DON_AWAY = 0x1F3, JUDGED_ED_AWAY = 0x1F4, JUDGED_NICK_AWAY = 0x1F5, JUDGED_WILLIAM_AWAY = 0x1F6,
  JUDGED_BENNY_AWAY = 0x1F7, JUDGED_BARRY_AWAY = 0x1F8, JUDGED_CINDY_AWAY = 0x1F9, JUDGED_JOSH_AWAY = 0x1FA,
  JUDGED_SAMUEL_AWAY = 0x1FB, JUDGED_KIPP_AWAY = 0x1FC,
  MASTER_DOUBTED = 0x1FD, -- a question of his was answered wrong (src/DragonStory.lua)
}
JohtoStory.start = { "SILVER_OFF_ROAD", "FRIEND_OUTSIDE", "GUIDE_OUTSIDE", "ROAD_BUSY", "OFFICER_GONE",
  "EARL_OUTSIDE", "AIDE_AWAY", "KURT_IN_WELL", "SLOWPOKE_AWAY", "SILVER_OFF_AZALEA",
  "DUCK_AWAY", "COLLIER_AWAY", "FLORIA_OFF_SHOP",
  "EUSINE_OFF_CELLAR", "MORTY_OFF_GYM", "JASMINE_OFF_GYM", "EUSINE_OFF_CIANWOOD", "SUICUNE_OFF_CIANWOOD",
  "SUICUNE_OFF_ROUTE_42", "TOLL_OFFICER_AWAY", "LANCE_OFF_LAKE", "LANCE_OFF_SHOP", "GRANNY_AWAY",
  "GUARD_1_AWAY", "GUARD_2_AWAY", "GUARD_3_AWAY", "GUARD_4_AWAY", "GUARD_5_AWAY", "SILVER_OFF_B3F",
  "ARIANA_GONE", "LANCE_OFF_B2F",
  "RADIO_ROCKETS_OFF", "TOWER_GUARD_ASIDE_OFF", "PETREL_OFF_TOWER", "SILVER_OFF_UNDERGROUND", "DIRECTOR_OFF_TOWER",
  "DIRECTOR_OFF_OFFICE", "ICE_STONE_1", "ICE_STONE_2", "ICE_STONE_3", "ICE_STONE_4", "GYM_STEP_1", "GYM_STEP_2",
  "GYM_STEP_3", "CLAIR_OFF_SHRINE", "CLAIR_OFF_DEN", "DEN_GUARD_ASIDE_OFF",
  "SILVER_OFF_VICTORY_ROAD", "LEAGUE_GUARD_ASIDE_OFF", "OAK_OFF_LEAGUE", "MARY_OFF_LEAGUE",
  "WILL_WAITS", "KOGA_WAITS", "BRUNO_WAITS", "KAREN_WAITS", "LANCE_WAITS", "LUGIA_OFF_ISLANDS",
  "EUSINE_OFF_TIN", "TIN_WISE_OFF", "HO_OH_OFF_ROOF", "RUINS_VISITORS_OFF",
  "SILVER_GUARD_ASIDE_OFF", "SILVER_OFF_DEN", "SILVER_OFF_CENTER", "PARK_OFFICER_OFF_DOOR" }

JohtoStory.vars = {
  -- 0 never met, 1 asked for help, 2 a POKéMON was chosen, 3 MR. POKéMON gave
  -- the EGG, 4 Silver was met in Cherrygrove, 5 Elm has the EGG
  ELM = 0x20,
  STARTER = 0x21, -- the type chosen: the order is below
  GUIDE = 0x22, -- 1 the old man's walk was turned down, 2 it is over
  TOWER = 0x23, -- 1 Silver was seen at the top of SPROUT TOWER
  ROUTE_32 = 0x24, -- 1 who comes from Violet may go on
  WELL = 0x25, -- 1 KURT went there, 2 TEAM ROCKET left it, 3 he gave his BALLS
  AZALEA = 0x26, -- 1 Silver waits in the town, 2 he was fought there
  DUCK = 0x27, -- 1 the FARFETCH'D is being looked for, 2 it was caught
  WHITNEY = 0x28, -- 1 she cries, 2 she is about to stop, 3 she gave the BADGE
  BURNED = 0x29, -- 1 Silver was fought in BURNED TOWER
  -- 1 the three woke up, 2 EUSINE went after them, 3 he met SUICUNE by the
  -- sea, 4 it was seen on Route 42
  BEASTS = 0x2A,
  -- Always 0: a step on a hole falls, one on a plate leads away, and one before
  -- the place of who is not there tells so.
  GYM_FLOOR = 0x2B,
  CONTEST = 0x2C, -- 1 the player is in it, 2 the judges wait for them
  CONTEST_DAY = 0x2D, -- the last one they took part
  MILTANK = 0x2E, -- the BERRIES the sick one had, up to seven
  OLIVINE = 0x2F, -- 1 Silver was met at its GYM
  AMPHY = 0x30, -- 1 JASMINE asked for a medicine, 2 the AMPHAROS had it
  -- 1 the red GYARADOS is gone, 2 LANCE waits in the shop, 3 its stairs are
  -- open, 4 LANCE was met below, 5 Silver was, 6 PETREL lost and the bird told
  -- the password, 7 ARIANA lost, 8 the machine stopped
  ROCKETS = 0x31,
  -- 1 when a guard came, or 9 when their switch is off
  CAMERA_1 = 0x32, CAMERA_2 = 0x3B, CAMERA_3 = 0x3C, CAMERA_4 = 0x3D, CAMERA_5 = 0x3E,
  -- 1 when it went off
  TRAP_1 = 0x33, TRAP_2 = 0x34, TRAP_3 = 0x35, TRAP_4 = 0x36, TRAP_5 = 0x37, TRAP_6 = 0x3F, TRAP_7 = 0x80,
  STAIRS_REST = 0x81, -- 1 when LANCE healed the POKéMON of the player there
  ELECTRODES = 0x38, -- those of the player's side that fainted
  TOLL = 0x39, -- 1 nobody asks for money on Route 43 anymore
  ROAD_CLOSED = 0x3A, -- 1 when that to the east of Mahogany Town is open
  -- 1 TEAM ROCKET has the RADIO TOWER, 2 PETREL lost and gave the BASEMENT KEY,
  -- 3 Silver was met below, 4 the DIRECTOR gave the CARD KEY, 5 it is over
  -- 0 CLAIR has not lost, 1 she sent the player to the DRAGON'S DEN, 2 she had
  -- to give the badge, 3 she gave her TM, 4 the ELDER gave a DRATINI.
  DRAGONS = 0x85,
  LEAGUE_ROAD = 0x86, -- 1 the player came ashore on Route 27
  VICTORY_ROAD = 0x87, -- 1 SILVER was fought there
  LEAGUE_ROOM = 0x88, -- how many rooms the player went into, in this try; 6 LANCE lost
  TIN_TOWER = 0x89, -- 1 SUICUNE was met there
  LAPRAS_DAY = 0x8A, -- the last one it was met on (src/LaprasSong.lua)
  RUINS = 0x8B, -- 1 a scholar saw an UNOWN, 2 the player was in their center
  RADIO = 0x82,
  KURT_JOB = 0x8C, KURT_DAY = 0x8D, -- what he is making, and since when (src/KurtsWork.lua)
  TRAIN = 0x8E, -- 1 the player is on it (src/TrainStation.lua)
  SILVER_DAY = 0x8F, -- the last one he was fought on at INDIGO PLATEAU
  SILVER_WAITS = 0x90, -- 1 he is there, for a battle (src/SilverWeek.lua)
  LUCKY_WEEK = 0x91, -- the last one the LUCKY NUMBER was looked for (src/LuckyNumber.lua)
  BUENA_POINTS = 0x92, BUENA_DAY = 0x93, -- and the show of her last PASSWORD (src/BuenaShow.lua)
  QUIZ_DAY = 0x94, QUIZ_RIGHT = 0x95, -- the last one BILL asked, and the right answers (src/RadioQuiz.lua)
  GS_BALL = 0x97, GS_DAY = 0x98, -- where it is, and the day of the last thing done with it (src/GsBall.lua)
  DUCK_AT = 0x96, -- where the FARFETCH'D is, from 0 (src/FarfetchdRun.lua)
  EUSINE_MET = 0x99, -- 1 he introduced himself in BURNED TOWER
  MOM_CAME = 0x9A, -- 1 she told the player about PROF. ELM
  AIDE = 0x9B, -- 1 ELM's aide is about to stop the player at the door, 2 he did
  HAIRCUT_1 = 0x83, HAIRCUT_2 = 0x84, -- the day of the last one of each brother
  -- The day each fruit tree was last picked.
  TREE_ROUTE_29 = 0x40, TREE_ROUTE_30 = 0x41, TREE_MR_POKEMON = 0x42, TREE_ROUTE_31 = 0x43, TREE_VIOLET = 0x44,
  TREE_ROUTE_33 = 0x45, TREE_AZALEA = 0x46, TREE_ROUTE_35 = 0x47, TREE_ROUTE_36 = 0x48,
  TREE_ROUTE_37_A = 0x49, TREE_ROUTE_37_B = 0x4A, TREE_ROUTE_37_C = 0x4B,
  TREE_ROUTE_38 = 0x4C, TREE_ROUTE_39 = 0x4D,
  TREE_ROUTE_42_A = 0x4E, TREE_ROUTE_42_B = 0x4F, TREE_ROUTE_42_C = 0x50, TREE_ROUTE_43 = 0x51, TREE_ROUTE_44 = 0x52,
  TREE_ROUTE_45 = 0x53, TREE_ROUTE_46_A = 0x54, TREE_ROUTE_46_B = 0x55, TREE_ROUTE_26 = 0x56,
}
JohtoStory.TYPES = { [0] = "grass", "fire", "water" }

JohtoStory.fights = {
  {
    id = "silver1", name = "???", class = "TRAINER_CLASS_RIVAL", front = "silver", goesOn = true,
    texts = {
      defeat = "Tch… You were lucky.\nThat's all it was.",
      victory = "Just as I thought.\nA waste of time.",
    },
    party = { { "starter", 5 } },
  },
  {
    id = "joey", name = "JOEY", like = "YOUNGSTER", party = { { "RATTATA", 5 } },
    texts = { intro = "I just lost, so I'm looking for\nsomebody weaker.\\pYou! You look weak!",
      defeat = "What? Again?" },
  },
  {
    id = "mikey", name = "MIKEY", like = "YOUNGSTER", party = { { "PIDGEY", 4 }, { "RATTATA", 5 } },
    texts = { intro = "You're a TRAINER, aren't you?\nThen we have to fight!", defeat = "How odd.\nI won before." },
  },
  {
    id = "don", name = "DON", like = "BUG CATCHER", party = { { "CATERPIE", 4 }, { "CATERPIE", 4 } },
    texts = { intro = "I was looking for a BUG POKéMON and\nI found a TRAINER!", defeat = "Too strong for me!" },
  },
  {
    id = "wade", name = "WADE", like = "BUG CATCHER",
    party = { { "CATERPIE", 4 }, { "CATERPIE", 4 }, { "WEEDLE", 4 }, { "CATERPIE", 4 } },
    texts = { intro = "I've caught a lot of POKéMON!\nLet me try them on you.", defeat = "Awww…" },
  },
  {
    id = "chow", name = "CHOW", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "BELLSPROUT", 6 }, { "BELLSPROUT", 6 }, { "BELLSPROUT", 6 } },
    texts = { intro = "We look after this tower, and thank\nall POKéMON for what they give us.",
      defeat = "Th… Thank you!" },
  },
  {
    id = "nico", name = "NICO", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "BELLSPROUT", 6 }, { "BELLSPROUT", 6 }, { "BELLSPROUT", 6 } },
    texts = { intro = "However hard we fight, the TOWER will\nstay standing!",
      defeat = "I tried hard,\nbut I'm weak." },
  },
  {
    id = "edmond", name = "EDMOND", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "BELLSPROUT", 6 }, { "BELLSPROUT", 6 }, { "BELLSPROUT", 6 } },
    texts = { intro = "…Sway like the leaves in the wind…",
      defeat = "Oh, how weak I am!" },
  },
  {
    id = "jin", name = "JIN", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "BELLSPROUT", 8 } },
    texts = { intro = "I train to see the truth that there\nis in POKéMON!",
      defeat = "I'm not there yet…" },
  },
  {
    id = "troy", name = "TROY", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "BELLSPROUT", 9 }, { "HOOTHOOT", 9 } },
    texts = { intro = "Let me see how much your POKéMON\ntrust you.",
      defeat = "Yes. They do trust you!" },
  },
  {
    id = "neal", name = "NEAL", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "BELLSPROUT", 8 } },
    texts = { intro = "The ELDER's gift lights up any\ndarkness. Do you want it?",
      defeat = "It's my head that shines!" },
  },
  {
    id = "li", name = "LI", like = "BLACK BELT", title = "ELDER", front = "elder", clever = true,
    party = { { "BELLSPROUT", 10 }, { "BELLSPROUT", 10 }, { "HOOTHOOT", 12 } },
    texts = { intro = "ELDER: Welcome! In this tower people\nand POKéMON test what joins them.\\p"
      .. "I'm the last test. Let me see how\nfar you trust each other!", defeat = "Ah, excellent!" },
  },
  {
    id = "abe", name = "ABE", like = "BIRD KEEPER", party = { { "SPEAROW", 11 } },
    texts = { intro = "Let me see if you're good enough for\nFALKNER!", defeat = "It can't be!" },
  },
  {
    id = "rod", name = "ROD", like = "BIRD KEEPER", party = { { "PIDGEY", 10 }, { "PIDGEY", 10 } },
    texts = { intro = "Courage is all it takes!\nWe train day and night. Come on!", defeat = "Gaaah!" },
  },
  {
    id = "falkner", name = "FALKNER", like = "LEADER", front = "falkner", clever = true,
    party = { { "PIDGEY", 12 }, { "PIDGEOTTO", 14 } },
    texts = { intro = "I'm FALKNER, the LEADER of this GYM!\\p"
      .. "People say a bit of electricity is\nenough to clip a bird's wings.\\p"
      .. "I won't have them insulted like that!\nI'll show you how noble they are!",
      defeat = "No! My father's birds…" },
  },
  {
    id = "albert", name = "ALBERT", like = "YOUNGSTER", party = { { "RATTATA", 10 }, { "ZUBAT", 12 } },
    texts = { intro = "I haven't seen you around here.\nThink you're any good?",
      defeat = "You're strong!" },
  },
  {
    id = "liz", name = "LIZ", like = "PICNICKER", party = { { "NIDORAN_F", 13 } },
    texts = { intro = "Uh-huh. Yes, and then he said…\\p"
      .. "Sorry, I'm talking to a friend.\nA battle? Fine, a quick one!",
      defeat = "Oh! I stopped listening\nto one of you." },
  },
  {
    id = "gordon", name = "GORDON", like = "YOUNGSTER", party = { { "WOOPER", 14 } },
    texts = { intro = "I found some good ones in the grass.\nThey may be all I need!",
      defeat = "Rats. I was sure\nI had it." },
  },
  {
    id = "roland", name = "ROLAND", like = "CAMPER", party = { { "NIDORAN_M", 13 } },
    texts = { intro = "That look you gave me…\nIt means a battle!",
      defeat = "I'd have liked to win." },
  },
  {
    id = "justin", name = "JUSTIN", like = "FISHERMAN",
    party = { { "MAGIKARP", 9 }, { "MAGIKARP", 9 }, { "MAGIKARP", 15 }, { "MAGIKARP", 9 } },
    texts = { intro = "Whoa! You scared it off!\nIt was a huge one!",
      defeat = "Splash!" },
  },
  {
    id = "ralph", name = "RALPH", like = "FISHERMAN", party = { { "GOLDEEN", 14 } },
    texts = { intro = "I fish well and I fight well.\nNo kid is going to beat me!",
      defeat = "I shouldn't have\nrushed it…" },
  },
  {
    id = "henry", name = "HENRY", like = "FISHERMAN", party = { { "POLIWAG", 12 }, { "POLIWAG", 12 } },
    texts = { intro = "My POKéMON? Fresh from the water!",
      defeat = "Splash?" },
  },
  {
    id = "todd", name = "TODD", like = "CAMPER", party = { { "PSYDUCK", 19 } },
    texts = { intro = "I'm going to win so much that they'll\nknow my name!",
      defeat = "I lost to somebody\nnobody knows." },
  },
  {
    id = "peter", name = "PETER", like = "BIRD KEEPER",
    party = { { "PIDGEY", 10 }, { "PIDGEY", 10 }, { "SPEAROW", 12 } },
    texts = { intro = "I have VIOLET's BADGE.\nWhat do you have?",
      defeat = "I know what I\ndid wrong." },
  },
  {
    id = "daniel", name = "DANIEL", like = "HIKER", party = { { "ONIX", 15 } },
    texts = { intro = "Oh! You startled me. I thought there\nwas nobody in here!",
      defeat = "A rockslide!" },
  },
  {
    id = "larry", name = "LARRY", like = "POKéMANIAC", party = { { "SLOWPOKE", 14 } },
    texts = { intro = "I go all over looking for POKéMON.\nAre you after them too? Then fight!",
      defeat = "My poor POKéMON…" },
  },
  {
    id = "russell", name = "RUSSELL", like = "HIKER",
    party = { { "GEODUDE", 10 }, { "GEODUDE", 11 }, { "GEODUDE", 13 } },
    texts = { intro = "To AZALEA? Not so fast. Let me see\nif you're up to it!",
      defeat = "Oof, oof, oof!" },
  },
  {
    id = "ray", name = "RAY", like = "BURGLAR", title = "FIREBREATHER", party = { { "VULPIX", 14 } },
    texts = { intro = "No need for a lamp. My POKéMON's\nfire is enough!",
      defeat = "It went out!" },
  },
  {
    id = "bill", name = "BILL", like = "BURGLAR", title = "FIREBREATHER",
    party = { { "KOFFING", 11 }, { "KOFFING", 11 } },
    texts = { intro = "Confused by ZUBAT, five times today!\nNow somebody is going to pay for it.",
      defeat = "Burnt out…" },
  },
  {
    id = "anthony", name = "ANTHONY", like = "HIKER", party = { { "GEODUDE", 15 }, { "MACHOP", 15 } },
    texts = { intro = "I came through the whole tunnel, and\nI'm not even tired!",
      defeat = "You've got more\nleft than I have!" },
  },
  {
    id = "rocket1", name = "GRUNT", like = "TEAM ROCKET", party = { { "RATTATA", 14 }, { "RATTATA", 14 } },
    texts = { intro = "I was on guard up there, until some\nold man shouted at me!\\p"
      .. "I fell right down. I'm going to take\nit out on somebody. You!",
      defeat = "This isn't my day…" },
  },
  {
    id = "rocket2", name = "GRUNT", like = "TEAM ROCKET",
    party = { { "RATTATA", 12 }, { "ZUBAT", 14 }, { "ZUBAT", 14 } },
    texts = { intro = "Leave the tails alone? And what would\nthey say of TEAM ROCKET?",
      defeat = "You're too much…" },
  },
  {
    id = "rocket3", name = "GRUNT", like = "TEAM ROCKET", party = { { "ZUBAT", 14 }, { "EKANS", 15 } },
    texts = { intro = "Stop, you say? You'll have to go\nthrough every one of us!",
      defeat = "You little pest!" },
  },
  {
    -- In HeartGold's place, with its POKéMON; Crystal has a GRUNT's KOFFING.
    id = "protonWell", name = "PROTON", like = "TEAM ROCKET", title = "EXECUTIVE", front = "proton", clever = true,
    party = { { "ZUBAT", 15 }, { "KOFFING", 17 } },
    texts = { intro = "What do you want here? I'm PROTON, an\nEXECUTIVE of TEAM ROCKET.\\p"
      .. "They say I'm the cruelest of us all.\nGet in the way of our business…\\p"
      .. "…and you'll find out why!",
      defeat = "For today, you win." },
  },
  {
    id = "silver2", name = "SILVER", class = "TRAINER_CLASS_RIVAL", front = "silver", clever = true,
    party = { { "GASTLY", 16 }, { "ZUBAT", 18 }, { "starter", 20, grown = 1 } },
    texts = { defeat = "Tch. They're weak.\nThat's why.", victory = "I knew you were lying." },
  },
  {
    id = "benny", name = "BENNY", like = "BUG CATCHER",
    party = { { "WEEDLE", 12 }, { "BEEDRILL", 13 }, { "BEEDRILL", 15 } },
    texts = { intro = "BUG POKéMON evolve while they're\nstill young. See for yourself!",
      defeat = "And even so…" },
  },
  {
    id = "al", name = "AL", like = "BUG CATCHER", party = { { "CATERPIE", 15 }, { "WEEDLE", 15 } },
    texts = { intro = "BUG POKéMON are tough and beautiful.\nI'll prove it!",
      defeat = "You're the tough one." },
  },
  {
    id = "amymay", name = "AMY & MAY", like = "TWINS", party = { { "SPINARAK", 14 }, { "LEDYBA", 14 } },
    few = "AMY: You only have one POKéMON?\\pMAY: There are two of us!",
    texts = { intro = "AMY: You want to fight the LEADER?\\p"
      .. "MAY: We're first!",
      defeat = "AMY & MAY: Oh, no!" },
  },
  {
    id = "josh", name = "JOSH", like = "BUG CATCHER", party = { { "PARAS", 16 } },
    texts = { intro = "You saved the SLOWPOKE? Then you must\nbe good. But mine are grown up!",
      defeat = "Aaargh!" },
  },
  {
    id = "bugsy", name = "BUGSY", like = "LEADER", front = "bugsy", clever = true,
    party = { { "METAPOD", 17 }, { "KAKUNA", 17 }, { "SCYTHER", 19 } },
    texts = { intro = "I'm BUGSY, and when it comes to BUG\nPOKéMON I don't lose!\\p"
      .. "One day everybody will come and ask\nme about them. I study a lot.\\p"
      .. "Let me show you what I've learnt!", defeat = "Oh! You know\nyour POKéMON." },
  },
  {
    id = "wayne", name = "WAYNE", like = "BUG CATCHER", party = { { "LEDYBA", 16 }, { "PARAS", 17 } },
    texts = { intro = "Don't creep up on me like that!\nYou scared a POKéMON away!",
      defeat = "I'd never seen\nthose moves…" },
  },
  {
    id = "samuel", name = "SAMUEL", like = "YOUNGSTER",
    party = { { "RATTATA", 15 }, { "SANDSHREW", 17 }, { "SPEAROW", 16 }, { "SPEAROW", 16 } },
    texts = { intro = "This is my place to train!", defeat = "Beaten by somebody\npassing by!" },
  },
  {
    id = "ian", name = "IAN", like = "YOUNGSTER", party = { { "MANKEY", 17 }, { "DIGLETT", 18 } },
    texts = { intro = "Nobody in my class is as good as I am\nwith POKéMON!",
      defeat = "So there are better\nones around…" },
  },
  {
    id = "gina", name = "GINA", like = "PICNICKER", party = { { "HOPPIP", 16 }, { "HOPPIP", 16 }, { "IVYSAUR", 18 } },
    texts = { intro = "You're a TRAINER, aren't you?\nLet's practise a bit!", defeat = "Oh, no!\nI can't win at all." },
  },
  {
    id = "brandon", name = "BRANDON", like = "GENTLEMAN", title = "POKéFAN", party = { { "SNUBBULL", 18 } },
    texts = { intro = "My POKéMON is just back from the\nDAY-CARE. Let's see how it grew!",
      defeat = "Why did it end\nlike that?" },
  },
  {
    id = "carrie", name = "CARRIE", like = "LASS", party = { { "SNUBBULL", 21 } },
    texts = { intro = "They look cute, don't they?\nWait until they bite!",
      defeat = "Oh… I thought you\nwere a beginner." },
  },
  {
    id = "bridget", name = "BRIDGET", like = "LASS",
    party = { { "JIGGLYPUFF", 20 }, { "JIGGLYPUFF", 20 }, { "JIGGLYPUFF", 20 } },
    texts = { intro = "Strong ones are fine, but I'd rather\nhave cute ones.\\pMine are both!",
      defeat = "No, no, no!\nNot like this!" },
  },
  {
    id = "victoria", name = "VICTORIA", like = "BEAUTY",
    party = { { "FURRET", 17 }, { "FURRET", 19 }, { "SENTRET", 21 } },
    texts = { intro = "What a sweet little TRAINER! I like\nyou. That won't save you.",
      defeat = "Let me see…\nIs it over already?" },
  },
  {
    id = "samantha", name = "SAMANTHA", like = "BEAUTY", party = { { "MEOWTH", 20 }, { "MEOWTH", 20 } },
    texts = { intro = "Come at me with all you've got, or\nyou'll be on the floor in no time!",
      defeat = "MEOWTH!\nForgive me!" },
  },
  {
    id = "whitney", name = "WHITNEY", like = "LEADER", front = "whitney", clever = true,
    party = { { "CLEFAIRY", 21, moves = { "DOUBLE_SLAP", "MIMIC", "ENCORE", "METRONOME" } },
      { "MILTANK", 23, moves = { "ROLLOUT", "ATTRACT", "STOMP", "MILK_DRINK" } } },
    texts = { intro = "Hi! I'm WHITNEY! Everybody was into\nPOKéMON, so I tried it, too.\\p"
      .. "And they're so cute!\\pYou want to battle? Careful.\nI'm really good, you know!",
      defeat = "Sob… Waaaaah!\nYou're so mean!" },
  },
  {
    id = "ivan", name = "IVAN", like = "CAMPER", party = { { "DIGLETT", 18 }, { "ZUBAT", 18 }, { "DIGLETT", 21 } },
    texts = { intro = "I learn about POKéMON from the radio.\nI think I'm ready!",
      defeat = "I give up!" },
  },
  {
    id = "elliot", name = "ELLIOT", like = "CAMPER", party = { { "SANDSHREW", 20 }, { "AZUMARILL", 22 } },
    texts = { intro = "Watch, dear! I'm going to win this\none for you!",
      defeat = "You could have\nlet me win…" },
  },
  {
    id = "brooke", name = "BROOKE", like = "PICNICKER", party = { { "PIKACHU", 22 } },
    texts = { intro = "My boyfriend isn't much good, so I\nhave to do it all myself.",
      defeat = "Oh! You are strong!" },
  },
  {
    id = "kim", name = "KIM", like = "PICNICKER", party = { { "VULPIX", 22 } },
    texts = { intro = "Are you going to the GYM?\nSo am I!",
      defeat = "Oh… Not this time." },
  },
  {
    id = "bryan", name = "BRYAN", like = "BIRD KEEPER", party = { { "PIDGEOTTO", 19 }, { "PIDGEOTTO", 21 } },
    texts = { intro = "What kind of BALLS do you carry?\nTell me!",
      defeat = "Not fast enough!" },
  },
  {
    id = "irwin", name = "IRWIN", like = "JUGGLER",
    party = { { "VOLTORB", 18 }, { "VOLTORB", 18 }, { "VOLTORB", 18 }, { "VOLTORB", 21 } },
    texts = { intro = "Watch how my BALLS dance in the air!",
      defeat = "Ouch! What a shock!" },
  },
  {
    id = "arnie", name = "ARNIE", like = "BUG CATCHER", party = { { "VENONAT", 22 } },
    texts = { intro = "If there are BUG POKéMON, I go there,\nwherever it is.",
      defeat = "Huh? I shouldn't\nhave lost that one." },
  },
  {
    id = "walt", name = "WALT", like = "BURGLAR", title = "FIREBREATHER",
    party = { { "MAGMAR", 19 }, { "MAGMAR", 20 } },
    texts = { intro = "I'm practising how to breathe fire.\nStand back!",
      defeat = "Ow! I burnt\nthe tip of my nose!" },
  },
  {
    id = "jack", name = "JACK", like = "YOUNGSTER", title = "SCHOOLBOY",
    party = { { "ODDISH", 19 }, { "VOLTORB", 22 } },
    texts = { intro = "The world of POKéMON is deep, and we\nstill know very little.\\pBut I know more than you!",
      defeat = "What? How? Why?" },
  },
  {
    id = "krise", name = "KRISE", like = "LASS", party = { { "ODDISH", 19 }, { "CUBONE", 22 } },
    texts = { intro = "Hello? Why are you staring at me?\\pOh! You want to battle.",
      defeat = "Hmmm…" },
  },
  {
    id = "william", name = "WILLIAM", like = "GENTLEMAN", title = "POKéFAN", party = { { "RAICHU", 21 } },
    texts = { intro = "We love our POKéMON even when they\ndon't love us. That's a FAN!",
      defeat = "M-my POKéMON!" },
  },
  {
    id = "beverly", name = "BEVERLY", like = "BEAUTY", title = "POKéFAN", party = { { "SNUBBULL", 21 } },
    texts = { intro = "My POKéMON are a delight. Let me tell\nyou how proud I am of them!",
      defeat = "I'm still\nthe proudest one!" },
  },
  {
    id = "mark", name = "MARK", like = "PSYCHIC", party = { { "KADABRA", 20 }, { "KADABRA", 20 }, { "KADABRA", 22 } },
    texts = { intro = "I'm going to read your mind!",
      defeat = "I read it wrong!" },
  },
  {
    id = "alan", name = "ALAN", like = "YOUNGSTER", title = "SCHOOLBOY", party = { { "TANGELA", 22 } },
    texts = { intro = "I've studied so much that no POKéMON\ncan surprise me!",
      defeat = "Did I get\nthe sum wrong?" },
  },
  {
    id = "annanne", name = "ANN & ANNE", like = "TWINS", party = { { "CLEFAIRY", 22 }, { "JIGGLYPUFF", 22 } },
    few = "ANN: We battle together.\\pANNE: So bring two POKéMON!",
    texts = { intro = "ANN: We do everything together!\\pANNE: Everything!",
      defeat = "ANN & ANNE: We lost\ntogether, too…" },
  },
  {
    id = "greg", name = "GREG", like = "PSYCHIC", party = { { "DROWZEE", 23 } },
    texts = { intro = "A POKéMON that sleeps can't do a\nthing. Let me show you!",
      defeat = "I lost. How sad…" },
  },
  {
    id = "naoko", name = "NAOKO", like = "LASS", title = "KIMONO GIRL", front = "kimono",
    party = { { "FLAREON", 23 } },
    texts = { intro = "You have lovely eyes. Would you do\nme the honor of this dance?",
      defeat = "Oh, dear. I tripped." },
  },
  {
    id = "sayo", name = "SAYO", like = "LASS", title = "KIMONO GIRL", front = "kimono", party = { { "ESPEON", 23 } },
    texts = { intro = "My POKéMON leads, and I follow its\nsteps. In battle, it's the other way.",
      defeat = "What a strong step!" },
  },
  {
    id = "zuki", name = "ZUKI", like = "LASS", title = "KIMONO GIRL", front = "kimono", party = { { "UMBREON", 23 } },
    texts = { intro = "Isn't my kimono lovely? Watch how it\nmoves when I turn.",
      defeat = "The moon went down\ntoo soon." },
  },
  {
    id = "kuni", name = "KUNI", like = "LASS", title = "KIMONO GIRL", front = "kimono",
    party = { { "VAPOREON", 23 } },
    texts = { intro = "Oh, a TRAINER as young as you…\nDo let me see your steps.",
      defeat = "You floated above me." },
  },
  {
    id = "miki", name = "MIKI", like = "LASS", title = "KIMONO GIRL", front = "kimono", party = { { "JOLTEON", 23 } },
    texts = { intro = "Let me show you a dance that leaves\neverybody trembling!",
      defeat = "Such a beat!" },
  },
  {
    id = "silver3", name = "SILVER", class = "TRAINER_CLASS_RIVAL", front = "silver", clever = true,
    party = { { "HAUNTER", 24 }, { "MAGNEMITE", 22 }, { "GOLBAT", 24 }, { "starter", 26, grown = 1 } },
    texts = { defeat = "…Humph. This is why I\nhate battling the weak.", victory = "It was a waste\nof my time." },
  },
  {
    id = "ned", name = "NED", like = "BURGLAR", title = "FIREBREATHER",
    party = { { "KOFFING", 22 }, { "GROWLITHE", 23 }, { "KOFFING", 22 } },
    texts = { intro = "Hey! Light that thing somewhere else!\nOh, you don't have fire? I do!",
      defeat = "It went up in smoke…" },
  },
  {
    id = "dick", name = "DICK", like = "BURGLAR", title = "FIREBREATHER", party = { { "CHARMELEON", 24 } },
    texts = { intro = "I breathe the best fire of all\nJOHTO! Mind your eyebrows!",
      defeat = "I ran out of air…" },
  },
  {
    id = "martha", name = "MARTHA", like = "CHANNELER", title = "MEDIUM",
    party = { { "GASTLY", 23 }, { "HAUNTER", 25 }, { "HAUNTER", 25 } },
    texts = { intro = "I shall win! They've told me so!",
      defeat = "I… I… I lost!" },
  },
  {
    id = "ping", name = "PING", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "GASTLY", 22 }, { "GASTLY", 22 }, { "GASTLY", 22 }, { "GASTLY", 22 }, { "GASTLY", 22 } },
    texts = { intro = "Can you hurt what you can't touch?",
      defeat = "Ah! Well done!" },
  },
  {
    id = "grace", name = "GRACE", like = "CHANNELER", title = "MEDIUM",
    party = { { "HAUNTER", 25 }, { "HAUNTER", 25 } },
    texts = { intro = "Does our floor confuse you? Beat me,\nand I'll give you a hint!",
      defeat = "W-what?" },
  },
  {
    id = "jeffrey", name = "JEFFREY", like = "BLACK BELT", title = "SAGE", front = "sage",
    party = { { "HAUNTER", 26 } },
    texts = { intro = "I've spent every spring here with my\nPOKéMON. We know each other well.",
      defeat = "And where do POKéMON\ncome from?" },
  },
  {
    id = "morty", name = "MORTY", like = "LEADER", front = "morty", clever = true,
    party = { { "GASTLY", 24 }, { "HAUNTER", 24 }, { "GENGAR", 28 }, { "HAUNTER", 26 } },
    texts = { intro = "It's good that you came.\\p"
      .. "Here we honor POKéMON. They say that\none "
      .. "with the colors of the rainbow\\lwill appear to a truly strong TRAINER.\\p"
      .. "I believed it, and trained in secret\nall my life. Now I see what others\\ldon't.\\p"
      .. "I'm one step away. And you're going to\nhelp me take it!",
      defeat = "It isn't time yet…" },
  },
}

for _, list in ipairs({ SeaFights, RocketFights, RadioFights, DragonFights, HillFights, LeagueRoadFights,
  LeagueFights, RuinFights, MortarFights, SilverFights, SilverRematches, DuoFights, CoupleFights,
  BeachFights }) do
  for _, fight in ipairs(list) do JohtoStory.fights[#JohtoStory.fights + 1] = fight end
end

-- What each BADGE lets the player do out of battle, as in Johto's own games.
JohtoStory.fieldMoves = {
  FLASH = "ZEPHYR_BADGE", ROCK_SMASH = "ZEPHYR_BADGE", CUT = "HIVE_BADGE", STRENGTH = "PLAIN_BADGE", SURF = "FOG_BADGE",
  FLY = "STORM_BADGE", WATERFALL = "RISING_BADGE",
}

JohtoStory.marts = {
  league = { "ITEM_ULTRA_BALL", "ITEM_MAX_REPEL", "ITEM_HYPER_POTION", "ITEM_MAX_POTION", "ITEM_FULL_RESTORE",
    "ITEM_REVIVE", "ITEM_FULL_HEAL" },
  cherrygrove = { "ITEM_POTION", "ITEM_ANTIDOTE", "ITEM_PARALYZE_HEAL", "ITEM_AWAKENING" },
  cherrygroveBalls = { "ITEM_POKE_BALL", "ITEM_POTION", "ITEM_ANTIDOTE", "ITEM_PARALYZE_HEAL", "ITEM_AWAKENING" },
  violet = { "ITEM_POKE_BALL", "ITEM_POTION", "ITEM_ESCAPE_ROPE", "ITEM_ANTIDOTE", "ITEM_PARALYZE_HEAL",
    "ITEM_AWAKENING", "ITEM_X_DEFEND", "ITEM_X_ATTACK", "ITEM_X_SPEED" },
  azalea = { "ITEM_POKE_BALL", "ITEM_POTION", "ITEM_SUPER_POTION", "ITEM_ESCAPE_ROPE", "ITEM_REPEL", "ITEM_ANTIDOTE",
    "ITEM_PARALYZE_HEAL" },
  ecruteak = { "ITEM_POKE_BALL", "ITEM_GREAT_BALL", "ITEM_POTION", "ITEM_SUPER_POTION", "ITEM_ANTIDOTE",
    "ITEM_PARALYZE_HEAL", "ITEM_AWAKENING", "ITEM_BURN_HEAL", "ITEM_ICE_HEAL", "ITEM_REVIVE" },
  farm = { "ITEM_MOOMOO_MILK" },
  olivine = { "ITEM_GREAT_BALL", "ITEM_SUPER_POTION", "ITEM_HYPER_POTION", "ITEM_ANTIDOTE", "ITEM_PARALYZE_HEAL",
    "ITEM_AWAKENING", "ITEM_ICE_HEAL", "ITEM_SUPER_REPEL" },
  -- While TEAM ROCKET has the shop, and once its owner is back.
  mahoganyRockets = { "ITEM_TINY_MUSHROOM", "ITEM_POKE_BALL", "ITEM_POTION" },
  mahogany = { "ITEM_GREAT_BALL", "ITEM_SUPER_POTION", "ITEM_HYPER_POTION", "ITEM_ANTIDOTE", "ITEM_PARALYZE_HEAL",
    "ITEM_SUPER_REPEL", "ITEM_REVIVE" },
  cianwood = { "ITEM_POTION", "ITEM_SUPER_POTION", "ITEM_HYPER_POTION", "ITEM_FULL_HEAL", "ITEM_REVIVE" },
  herbs = { "ITEM_ENERGY_POWDER", "ITEM_ENERGY_ROOT", "ITEM_HEAL_POWDER", "ITEM_REVIVAL_HERB" },
  blackthorn = { "ITEM_GREAT_BALL", "ITEM_ULTRA_BALL", "ITEM_HYPER_POTION", "ITEM_MAX_POTION", "ITEM_FULL_HEAL",
    "ITEM_REVIVE", "ITEM_MAX_REPEL", "ITEM_X_DEFEND", "ITEM_X_ATTACK" },
  storeHeals = { "ITEM_POTION", "ITEM_SUPER_POTION", "ITEM_ANTIDOTE", "ITEM_PARALYZE_HEAL", "ITEM_AWAKENING",
    "ITEM_BURN_HEAL", "ITEM_ICE_HEAL" },
  storeBalls = { "ITEM_POKE_BALL", "ITEM_GREAT_BALL", "ITEM_ESCAPE_ROPE", "ITEM_REPEL", "ITEM_REVIVE", "ITEM_FULL_HEAL",
    "ITEM_POKE_DOLL" },
  storeBattle = { "ITEM_X_SPEED", "ITEM_X_SPECIAL", "ITEM_X_DEFEND", "ITEM_X_ATTACK", "ITEM_DIRE_HIT",
    "ITEM_GUARD_SPEC", "ITEM_X_ACCURACY" },
  storeVitamins = { "ITEM_PROTEIN", "ITEM_IRON", "ITEM_CARBOS", "ITEM_ZINC", "ITEM_CALCIUM", "ITEM_HP_UP" },
  -- Advance Evolutions knows that they are sold here, and does not give them to
  -- the clerk of the vitamins too.
  storeStones = { "ITEM_FIRE_STONE", "ITEM_WATER_STONE", "ITEM_THUNDER_STONE", "ITEM_LEAF_STONE", "ITEM_SUN_STONE",
    "ITEM_MOON_STONE" },
  storeMachines = { "ITEM_TM10", "ITEM_TM16", "ITEM_TM17", "ITEM_TM20", "ITEM_TM27", "ITEM_TM33" },
}

return JohtoStory
