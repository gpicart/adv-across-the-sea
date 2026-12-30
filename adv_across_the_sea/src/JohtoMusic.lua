-- Which song of Crystal is heard where, when Johto has them (src/GscMusic.lua):
-- the names are those of src/GscSongs.lua.  Everything keeps the song it has in
-- src/Place*.lua too, for whoever has not imported Crystal, Gold or Silver.
local JohtoMusic = {}

-- By the place's name after JO_: the first that begins it.  They are the ones
-- that it has in Crystal; but for the few that are marked.
local PLACES = {
  { "NewBarkTown", "NEW_BARK_", "PLAYERS_HOUSE", "ELMS_HOUSE", "FRIENDS_HOUSE" },
  { "ElmsLab", "ELMS_LAB" },
  { "PokemonCenter", "LEAGUE_CENTER", "MT_SILVER_CENTER", "ROUTE_32_CENTER" },
  { "CherrygroveCity", "CHERRYGROVE_", "BERRY_HOUSE", "MR_POKEMONS_HOUSE", "MAHOGANY_TOWN", "MAHOGANY_NINJA_HOUSE",
    "MAHOGANY_SHOP", "MAHOGANY_MART" },
  { "RocketHideout", "ROCKET_HIDEOUT", "GOLDENROD_WAREHOUSE" }, -- the second, in Crystal the caves'
  { "VioletCity", "VIOLET_", "OLIVINE_", "LIGHTHOUSE_6F" },
  { "Lighthouse", "LIGHTHOUSE_", "MT_SILVER_1F", "MT_SILVER_2F", "MT_SILVER_ROOMS", "MT_SILVER_TOP" },
  { "AzaleaTown", "AZALEA_", "BLACKTHORN_", "CHARCOAL_KILN", "KURTS_HOUSE", "DAY_CARE", "ROUTE_26_", "ROUTE_27_",
    "ROUTE_28_" },
  { "GameCorner", "GOLDENROD_GAME_CORNER" },
  { "UnionCave", "GOLDENROD_UNDERGROUND", "GOLDENROD_SWITCH_ROOM", "ILEX_FOREST", "MT_MORTAR_", "TOHJO_FALLS",
    "UNION_CAVE_", "WHIRL_ISLAND_" },
  { "GoldenrodCity", "GOLDENROD_", "RADIO_TOWER_", "NATIONAL_PARK_GATE" },
  { "RuinsOfAlphInterior", "RUINS_INNER_CHAMBER" },
  { "UnionCave", "RUINS_" },
  { "DancingHall", "DANCE_THEATER" },
  { "EcruteakCity", "ECRUTEAK_", "CIANWOOD_", "MANIACS_HOUSE", "PHOTO_STUDIO", "SEERS_HOUSE", "MOOMOO_" },
  { "BugCatchingContest", "NATIONAL_PARK_CONTEST" },
  { "NationalPark", "NATIONAL_PARK" },
  { "DarkCave", "DARK_CAVE_", "ICE_PATH_", "SLOWPOKE_WELL_" },
  { "BurnedTower", "BURNED_TOWER_" },
  { "SproutTower", "SPROUT_TOWER_", "SAGES_HALL" }, -- the hall, in Crystal the town's
  { "TinTower", "TIN_TOWER_" },
  { "DragonsDen", "DRAGONS_DEN_", "DRAGON_SHRINE" },
  { "VictoryRoad", "VICTORY_ROAD" },
  { "HallOfFame", "LEAGUE_HALL" }, -- in Crystal, NEW BARK TOWN's: gpicart wanted that of the end
  { "IndigoPlateau", "LEAGUE_", "BRUNOS_ROOM", "KARENS_ROOM", "KOGAS_ROOM", "LANCES_ROOM", "WILLS_ROOM", "MT_SILVER",
    "ROUTE_28" },
  { "Route26", "ROUTE_26", "ROUTE_27" },
  { "Route29", "ROUTE_29", "ROUTE_46_GATE" },
  { "Route30", "ROUTE_30", "ROUTE_31", "ROUTE_32", "ROUTE_33" },
  { "Route36", "ROUTE_34", "ROUTE_35", "ROUTE_36", "ROUTE_37", "ROUTE_40", "ROUTE_41", "ROUTE_45", "ROUTE_46" },
  { "Route37", "ROUTE_38", "ROUTE_39" },
  { "LakeOfRage", "LAKE_", "ROUTE_42", "ROUTE_43", "ROUTE_44", "MAHOGANY_GATE" },
}
local CENTER, GYM = "_CENTER$", "_GYM"

local function starts(name, start) return name:sub(1, #start) == start end

-- Nil for one that has none of its own.
function JohtoMusic.ofPlace(id)
  local name = id:match("^JO_(.+)$")
  if not name then return nil end
  if name:find(CENTER) and name ~= "RUINS_RESEARCH_CENTER" then return "PokemonCenter" end
  if name:find(GYM) and not name:find("HOUSE") then return "Gym" end
  for _, row in ipairs(PLACES) do
    for i = 2, #row do
      if starts(name, row[i]) then return row[1] end
    end
  end
end

-- What is heard at who sees the player and in their battle, by the name of
-- their kind.
local LEADER, ROCKET, RIVAL, CHAMPION = "JohtoGymBattle", "RocketBattle", "RivalBattle", "ChampionBattle"
local BATTLES = {
  LEADER = LEADER, ["ELITE FOUR"] = LEADER, ["TEAM ROCKET"] = ROCKET, EXECUTIVE = ROCKET, TRAINER = RIVAL,
  CHAMPION = CHAMPION, ["POKéMON TRAINER"] = CHAMPION,
  MYSTIC = "SuicuneBattle", -- in Crystal, that of anybody: gpicart wanted one for EUSINE
}
local MEETINGS = {
  ["TEAM ROCKET"] = "LookRocket", EXECUTIVE = "LookRocket", SCIENTIST = "LookRocket",
  TRAINER = "LookRival", ["COOLTRAINER"] = "LookOfficer", LASS = "LookLass", PICNICKER = "LookLass",
  TWINS = "LookLass", BEAUTY = "LookBeauty", ["SWIMMER♀"] = "LookBeauty", HIKER = "LookHiker", FISHERMAN = "LookHiker",
  SAILOR = "LookHiker", FIREBREATHER = "LookHiker", ["POKéMANIAC"] = "LookPokemaniac", ["POKéFAN"] = "LookPokemaniac",
  BURGLAR = "LookPokemaniac", JUGGLER = "LookPokemaniac", GENTLEMAN = "LookOfficer", SAGE = "LookSage",
  ELDER = "LookSage", MEDIUM = "LookSage", PSYCHIC = "LookSage", ["KIMONO GIRL"] = "LookKimonoGirl",
  MYSTIC = "LookMysticalMan",
}
local LEGENDS = { [243] = true, [244] = true, [245] = true, [249] = true, [250] = true }

-- `wild` is the number of the species, `kind` what the trainer is called.
function JohtoMusic.ofBattle(wild, kind, isNight)
  if wild then
    if LEGENDS[wild] then return "SuicuneBattle" end
    return isNight and "JohtoWildBattleNight" or "JohtoWildBattle"
  end
  return BATTLES[kind] or "JohtoTrainerBattle"
end

function JohtoMusic.ofMeeting(kind) return MEETINGS[kind] or "LookYoungster" end

-- Instead of the game's own, by the name after MUS_ or MUS_RG_.
JohtoMusic.INSTEAD = {
  SURF = "Surf", CYCLING = "Bicycle", EVOLUTION = "Evolution", HALL_OF_FAME = "HallOfFame",
  CAUGHT = "SuccessfulCapture", VICTORY_WILD = "WildPokemonVictory", VICTORY_TRAINER = "TrainerVictory",
  VICTORY_GYM_LEADER = "GymLeaderVictory", VICTORY_LEAGUE = "GymLeaderVictory",
  ENCOUNTER_RIVAL = "LookRival", RIVAL_EXIT = "AfterTheRivalFight", ENCOUNTER_ROCKET = "LookRocket",
  ENCOUNTER_GIRL = "LookBeauty", -- MARY comes in
  ENCOUNTER_INTENSE = "LookMysticalMan", -- EUSINE comes in
  FOLLOW_ME = "ShowMeAround", HELP = "Mom",
  ROCKET_HIDEOUT = "RocketTheme", VS_LEGEND = "SuicuneBattle", VS_DEOXYS = "SuicuneBattle",
}

-- The short ones, that stop the song for a moment.
JohtoMusic.JINGLES = {
  HEAL = "HealPokemon", OBTAIN_ITEM = "Sfx_Item", OBTAIN_KEY_ITEM = "Sfx_KeyItem", OBTAIN_BERRY = "Sfx_Item",
  OBTAIN_TMHM = "Sfx_GetTm", OBTAIN_BADGE = "Sfx_GetBadge", LEVEL_UP = "Sfx_LevelUp",
  REGISTER_MATCH_CALL = "Sfx_RegisterPhoneNumber", CAUGHT_INTRO = "Sfx_CaughtMon",
}

-- Those that sound over the place's song (src/SongUnder.lua).
JohtoMusic.OVER = { Sfx_Item = true, Sfx_KeyItem = true, Sfx_GetTm = true }

return JohtoMusic
