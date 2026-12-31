-- The song under what is said in each program of the RADIO, by the name of
-- the program: Emerald's names, which has FireRed's songs too (MUS_RG_...).
-- It sounds while the RADIO is open.  CRYSTAL: the ones that Johto's programs
-- have there, by the names of src/GscSongs.lua, for when they were imported.
local RadioBackgrounds = {}

RadioBackgrounds.CRYSTAL = {
  ["OAK's POKéMON TALK"] = "ProfOaksPokemonTalk",
  ["POKéDEX SHOW"] = "PokemonCenter",
  ["LUCKY NUMBER SHOW"] = "GameCorner",
  ["BUENA's PASSWORD"] = "BuenasPassword", -- not in Gold nor Silver
  ["TEAM ROCKET"] = "RocketTheme",
  ["?????"] = "LakeOfRageRocketRadio",
}

RadioBackgrounds.OWN = {
  ["OAK's POKéMON TALK"] = "MUS_RG_OAK_LAB",
  ["POKéDEX SHOW"] = "MUS_RG_POKE_CENTER",
  ["LUCKY NUMBER SHOW"] = "MUS_GAME_CORNER",
  ["BUENA's PASSWORD"] = "MUS_RG_TRAINER_TOWER",
  ["TEAM ROCKET"] = "MUS_RG_ROCKET_HIDEOUT",
  ["?????"] = "MUS_RG_POKE_TOWER",
  ["SAFARI REPORT"] = "MUS_SAFARI_ZONE",
  ["WHO'S THAT POKéMON?"] = "MUS_RG_TEACHY_TV_SHOW",
  ["PLACES AND PEOPLE"] = "MUS_RG_NET_CENTER",
  ["HOENN ON AIR"] = "MUS_ENCOUNTER_INTERVIEWER",
  ["FIELD NOTES"] = "MUS_BIRCH_LAB",
  ["CONTEST HOUR"] = "MUS_CONTEST_LOBBY",
}

-- `songs`: the engine's numbers by name; `crystal`: src/GscMusic.lua's, or nil.
function RadioBackgrounds.of(program, songs, crystal)
  local own = RadioBackgrounds.CRYSTAL[program]
  return crystal and crystal[own] or songs[RadioBackgrounds.OWN[program]]
end

return RadioBackgrounds
