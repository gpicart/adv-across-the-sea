-- The battle at the top of MT. SILVER, after those of src/MortarFights.lua:
-- what a row is, is written in src/JohtoStory.lua.  Who waits there, RED or
-- LEAF, says nothing (src/PlaceSilverCave.lua), and losing to them is losing:
-- one wakes up at the last CENTER, as after the LEAGUE.
local function legend(id, picture)
  return {
    id = id, name = id:upper(), like = "CHAMPION", title = "POKéMON TRAINER", seen = picture, clever = true,
    league = true,
    party = {
      { "PIKACHU", 81, moves = { "CHARM", "QUICK_ATTACK", "THUNDERBOLT", "THUNDER" } },
      { "ESPEON", 73, moves = { "MUD_SLAP", "REFLECT", "SWIFT", "PSYCHIC" } },
      { "SNORLAX", 75, moves = { "AMNESIA", "SNORE", "REST", "BODY_SLAM" } },
      { "VENUSAUR", 77, moves = { "SUNNY_DAY", "GIGA_DRAIN", "SYNTHESIS", "SOLAR_BEAM" } },
      { "CHARIZARD", 77, moves = { "FLAMETHROWER", "WING_ATTACK", "SLASH", "FIRE_SPIN" } },
      { "BLASTOISE", 77, moves = { "RAIN_DANCE", "SURF", "BLIZZARD", "WHIRLPOOL" } },
    },
    texts = { defeat = "…", victory = "…" },
  }
end

return { legend("red", "TRAINER_PIC_RED"), legend("leaf", "TRAINER_PIC_LEAF") }
