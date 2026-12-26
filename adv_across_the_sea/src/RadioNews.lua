-- How the player hears that TEAM ROCKET took the RADIO TOWER: whoever gives
-- the seventh badge has a radio on.  JASMINE, CHUCK and PRYCE can be the last
-- of the seven.
local RadioNews = {}

local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE",
  "GLACIER_BADGE" }

-- `says`: what the LEADER thinks of it.
local function broadcast(says)
  return {
    { "sound", "SE_PC_ON" },
    { "song", "MUS_RG_ENCOUNTER_ROCKET" },
    { "walk", "player", "!", "wait" },
    { "say", "RADIO: …Krrr… …This is TEAM ROCKET!\\p"
      .. "Three years we got ready for this\nday, and now the RADIO TOWER is ours!\\p"
      .. "GIOVANNI! Can you hear us? We did it!\\p"
      .. "Wherever you are, come back to us!\nWe'll be waiting… …Krrr…" },
    { "say", says },
    { "song" },
    { "clear", "RADIO_ROCKETS_OFF" },
    { "set", "CITY_AWAY" },
    { "set", "TOWER_GUARD_OFF" },
    { "set", "SCOUT_GONE" },
    { "var", "RADIO", 1 },
  }
end

-- The steps for the end of what a LEADER gives.
function RadioNews.after(says)
  local steps = broadcast(says)
  for i = #BADGES, 1, -1 do steps = { { "ifSet", BADGES[i], yes = steps } } end
  return { "ifIs", "RADIO", 0, yes = steps }
end

return RadioNews
