-- The battles with Silver after the LEAGUE (src/SilverWeek.lua), which go on
-- after that of src/SilverFights.lua: what a row is, is written in
-- src/JohtoStory.lua.
local function grownUp(id, levels, bat, first)
  return {
    id = id, name = "SILVER", class = "TRAINER_CLASS_RIVAL", front = "silver", clever = true,
    party = {
      { "SNEASEL", levels[1], moves = { "QUICK_ATTACK", "SCREECH", "FAINT_ATTACK", "FURY_CUTTER" } }, bat,
      { "MAGNETON", levels[1], moves = { first, "SONIC_BOOM", "THUNDER_WAVE", "SWIFT" } },
      { "GENGAR", levels[2], moves = { "MEAN_LOOK", "CURSE", "SHADOW_BALL", "CONFUSE_RAY" } },
      { "ALAKAZAM", levels[2], moves = { "DISABLE", "PSYCHIC", "RECOVER", "FUTURE_SIGHT" } },
      { "starter", levels[3], grown = 2 },
    },
    texts = { defeat = "…They gave it\nall they had.", victory = "…That was them,\nnot me." },
  }
end

return {
  grownUp("silver6", { 54, 56, 58 },
    { "GOLBAT", 55, moves = { "LEECH_LIFE", "BITE", "CONFUSE_RAY", "WING_ATTACK" } }, "THUNDER_SHOCK"),
  grownUp("silver7", { 58, 59, 62 },
    { "CROBAT", 60, moves = { "TOXIC", "BITE", "CONFUSE_RAY", "WING_ATTACK" } }, "THUNDERBOLT"),
}
