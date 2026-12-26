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
    { "SNEASEL", 34, moves = { "QUICK_ATTACK", "SCREECH", "FAINT_ATTACK", "FURY_CUTTER" } },
    { "GOLBAT", 36, moves = { "LEECH_LIFE", "BITE", "CONFUSE_RAY", "WING_ATTACK" } },
    { "MAGNETON", 35, moves = { "THUNDER_SHOCK", "SONIC_BOOM", "THUNDER_WAVE", "SWIFT" } },
    { "HAUNTER", 35, moves = { "MEAN_LOOK", "CURSE", "SHADOW_BALL", "CONFUSE_RAY" } },
    { "KADABRA", 35, moves = { "DISABLE", "PSYBEAM", "RECOVER", "FUTURE_SIGHT" } },
    { "starter", 38, grown = 2 },
  },
  texts = { defeat = "…Not even with the\nstrongest ones?", victory = "See? This is what\nstrength is." },
}

local WILL = strong({
  id = "will", front = "will",
  party = {
    { "XATU", 40, moves = { "QUICK_ATTACK", "FUTURE_SIGHT", "CONFUSE_RAY", "PSYCHIC" } },
    { "JYNX", 41, moves = { "DOUBLE_SLAP", "LOVELY_KISS", "ICE_PUNCH", "PSYCHIC" } },
    { "EXEGGUTOR", 41, moves = { "REFLECT", "LEECH_SEED", "EGG_BOMB", "PSYCHIC" } },
    { "SLOWBRO", 41, moves = { "CURSE", "AMNESIA", "BODY_SLAM", "PSYCHIC" } },
    { "XATU", 42, moves = { "QUICK_ATTACK", "FUTURE_SIGHT", "CONFUSE_RAY", "PSYCHIC" } },
  },
  texts = { defeat = "I… I can't\nbelieve it…", victory = "As I told you, losing\nisn't for me." },
})

local KOGA = strong({
  id = "koga", front = "koga",
  party = {
    { "ARIADOS", 40, moves = { "DOUBLE_TEAM", "SPIDER_WEB", "BATON_PASS", "GIGA_DRAIN" } },
    { "VENOMOTH", 41, moves = { "SUPERSONIC", "GUST", "PSYCHIC", "TOXIC" } },
    { "FORRETRESS", 43, moves = { "PROTECT", "SWIFT", "EXPLOSION", "SPIKES" } },
    { "MUK", 42, moves = { "MINIMIZE", "ACID_ARMOR", "SLUDGE_BOMB", "TOXIC" } },
    { "CROBAT", 44, moves = { "DOUBLE_TEAM", "QUICK_ATTACK", "WING_ATTACK", "TOXIC" } },
  },
  texts = { defeat = "Ah! You have\nproven your worth!", victory = "Fwahahaha! Lost in\nthe shadows!" },
})

local BRUNO = strong({
  id = "bruno", front = "bruno",
  party = {
    { "HITMONTOP", 42, moves = { "PURSUIT", "QUICK_ATTACK", "DIG", "DETECT" } },
    { "HITMONLEE", 42, moves = { "SWAGGER", "DOUBLE_KICK", "HI_JUMP_KICK", "FORESIGHT" } },
    { "HITMONCHAN", 42, moves = { "THUNDER_PUNCH", "ICE_PUNCH", "FIRE_PUNCH", "MACH_PUNCH" } },
    { "ONIX", 43, moves = { "BIND", "EARTHQUAKE", "SANDSTORM", "ROCK_SLIDE" } },
    { "MACHAMP", 46, moves = { "ROCK_SLIDE", "FORESIGHT", "VITAL_THROW", "CROSS_CHOP" } },
  },
  texts = { defeat = "Why? How could we\nlose?", victory = "Train more, and come\nback! Hoo hah!" },
})

local KAREN = strong({
  id = "karen", front = "karen", woman = true,
  party = {
    { "UMBREON", 42, moves = { "SAND_ATTACK", "CONFUSE_RAY", "FAINT_ATTACK", "MEAN_LOOK" } },
    { "VILEPLUME", 42, moves = { "STUN_SPORE", "ACID", "MOONLIGHT", "PETAL_DANCE" } },
    { "GENGAR", 45, moves = { "LICK", "SPITE", "CURSE", "DESTINY_BOND" } },
    { "MURKROW", 44, moves = { "QUICK_ATTACK", "WHIRLWIND", "PURSUIT", "FAINT_ATTACK" } },
    { "HOUNDOOM", 47, moves = { "ROAR", "PURSUIT", "FLAMETHROWER", "CRUNCH" } },
  },
  texts = { defeat = "Well, aren't you\nsomething!", victory = "Is that all? You\ncould have more fun." },
})

local LANCE = strong({
  id = "lance", like = "CHAMPION", front = "lance",
  party = {
    { "GYARADOS", 44, moves = { "FLAIL", "RAIN_DANCE", "SURF", "HYPER_BEAM" } },
    { "DRAGONITE", 47, moves = { "THUNDER_WAVE", "TWISTER", "THUNDER", "HYPER_BEAM" } },
    { "DRAGONITE", 47, moves = { "THUNDER_WAVE", "TWISTER", "BLIZZARD", "HYPER_BEAM" } },
    { "AERODACTYL", 46, moves = { "WING_ATTACK", "ANCIENT_POWER", "ROCK_SLIDE", "HYPER_BEAM" } },
    { "CHARIZARD", 46, moves = { "FLAMETHROWER", "WING_ATTACK", "SLASH", "HYPER_BEAM" } },
    { "DRAGONITE", 50, moves = { "FIRE_BLAST", "SAFEGUARD", "OUTRAGE", "HYPER_BEAM" } },
  },
  texts = { defeat = "It's over… and yet\nI feel no sadness.", victory = "You fought well. But\nit isn't your day." },
})

for _, row in ipairs({ WILL, KOGA, BRUNO, KAREN, LANCE }) do row.league = true end

return { SILVER, WILL, KOGA, BRUNO, KAREN, LANCE }
