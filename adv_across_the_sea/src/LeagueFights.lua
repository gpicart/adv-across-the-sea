-- The battles of VICTORY ROAD and of Johto's LEAGUE, which go on after those of
-- src/LeagueRoadFights.lua: what a row is, is written in src/JohtoStory.lua.
-- Those of the LEAGUE speak in their rooms (src/PlaceLeagueRooms.lua).
local FOUR = "ELITE FOUR"

local function strong(row)
  row.like, row.name, row.clever = row.like or FOUR, row.id:upper(), true
  return row
end

local SILVER = {
  id = "silver5", name = "SILVER", class = "TRAINER_CLASS_RIVAL", front = "silver", clever = true,
  party = {
    { "SNEASEL", 44, moves = { "QUICK_ATTACK", "SCREECH", "FAINT_ATTACK", "FURY_CUTTER" } },
    { "GOLBAT", 46, moves = { "LEECH_LIFE", "BITE", "CONFUSE_RAY", "WING_ATTACK" } },
    { "MAGNETON", 45, moves = { "THUNDER_SHOCK", "SONIC_BOOM", "THUNDER_WAVE", "SWIFT" } },
    { "HAUNTER", 45, moves = { "MEAN_LOOK", "CURSE", "SHADOW_BALL", "CONFUSE_RAY" } },
    { "KADABRA", 45, moves = { "DISABLE", "PSYBEAM", "RECOVER", "FUTURE_SIGHT" } },
    { "starter", 48, grown = 2 },
  },
  texts = { defeat = "…Not even with the\nstrongest ones?", victory = "See? This is what\nstrength is." },
}

local WILL = strong({
  id = "will", front = "will",
  party = {
    { "XATU", 48, moves = { "QUICK_ATTACK", "FUTURE_SIGHT", "CONFUSE_RAY", "PSYCHIC" } },
    { "JYNX", 49, moves = { "DOUBLE_SLAP", "LOVELY_KISS", "ICE_PUNCH", "PSYCHIC" } },
    { "EXEGGUTOR", 49, moves = { "REFLECT", "LEECH_SEED", "EGG_BOMB", "PSYCHIC" } },
    { "SLOWBRO", 49, moves = { "CURSE", "AMNESIA", "BODY_SLAM", "PSYCHIC" } },
    { "XATU", 50, moves = { "QUICK_ATTACK", "FUTURE_SIGHT", "CONFUSE_RAY", "PSYCHIC" } },
  },
  texts = { defeat = "I… I can't\nbelieve it…", victory = "As I told you, losing\nisn't for me." },
})

local KOGA = strong({
  id = "koga", face = "KOGA",
  party = {
    { "ARIADOS", 49, moves = { "DOUBLE_TEAM", "SPIDER_WEB", "BATON_PASS", "GIGA_DRAIN" } },
    { "VENOMOTH", 50, moves = { "SUPERSONIC", "GUST", "PSYCHIC", "TOXIC" } },
    { "FORRETRESS", 51, moves = { "PROTECT", "SWIFT", "EXPLOSION", "SPIKES" } },
    { "MUK", 51, moves = { "MINIMIZE", "ACID_ARMOR", "SLUDGE_BOMB", "TOXIC" } },
    { "CROBAT", 52, moves = { "DOUBLE_TEAM", "QUICK_ATTACK", "WING_ATTACK", "TOXIC" } },
  },
  texts = { defeat = "Ah! You have\nproven your worth!", victory = "Fwahahaha! Lost in\nthe shadows!" },
})

local BRUNO = strong({
  id = "bruno", face = "BRUNO",
  party = {
    { "HITMONTOP", 50, moves = { "PURSUIT", "QUICK_ATTACK", "DIG", "DETECT" } },
    { "HITMONLEE", 50, moves = { "SWAGGER", "DOUBLE_KICK", "HI_JUMP_KICK", "FORESIGHT" } },
    { "HITMONCHAN", 50, moves = { "THUNDER_PUNCH", "ICE_PUNCH", "FIRE_PUNCH", "MACH_PUNCH" } },
    { "ONIX", 51, moves = { "BIND", "EARTHQUAKE", "SANDSTORM", "ROCK_SLIDE" } },
    { "MACHAMP", 54, moves = { "ROCK_SLIDE", "FORESIGHT", "VITAL_THROW", "CROSS_CHOP" } },
  },
  texts = { defeat = "Why? How could we\nlose?", victory = "Train more, and come\nback! Hoo hah!" },
})

local KAREN = strong({
  id = "karen", front = "karen", woman = true,
  party = {
    { "UMBREON", 51, moves = { "SAND_ATTACK", "CONFUSE_RAY", "FAINT_ATTACK", "MEAN_LOOK" } },
    { "VILEPLUME", 51, moves = { "STUN_SPORE", "ACID", "MOONLIGHT", "PETAL_DANCE" } },
    { "GENGAR", 53, moves = { "LICK", "SPITE", "CURSE", "DESTINY_BOND" } },
    { "MURKROW", 52, moves = { "QUICK_ATTACK", "WHIRLWIND", "PURSUIT", "FAINT_ATTACK" } },
    { "HOUNDOOM", 55, moves = { "ROAR", "PURSUIT", "FLAMETHROWER", "CRUNCH" } },
  },
  texts = { defeat = "Well, aren't you\nsomething!", victory = "Is that all? You\ncould have more fun." },
})

local LANCE = strong({
  id = "lance", like = "CHAMPION", face = "LANCE",
  party = {
    { "GYARADOS", 53, moves = { "FLAIL", "RAIN_DANCE", "SURF", "HYPER_BEAM" } },
    { "DRAGONITE", 55, moves = { "THUNDER_WAVE", "TWISTER", "THUNDER", "HYPER_BEAM" } },
    { "DRAGONITE", 55, moves = { "THUNDER_WAVE", "TWISTER", "BLIZZARD", "HYPER_BEAM" } },
    { "AERODACTYL", 54, moves = { "WING_ATTACK", "ANCIENT_POWER", "ROCK_SLIDE", "HYPER_BEAM" } },
    { "CHARIZARD", 54, moves = { "FLAMETHROWER", "WING_ATTACK", "SLASH", "HYPER_BEAM" } },
    { "DRAGONITE", 58, moves = { "FIRE_BLAST", "SAFEGUARD", "OUTRAGE", "HYPER_BEAM" } },
  },
  texts = { defeat = "It's over… and yet\nI feel no sadness.", victory = "You fought well. But\nit isn't your day." },
})

return { SILVER, WILL, KOGA, BRUNO, KAREN, LANCE }
