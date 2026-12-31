-- Johto's story, by badges, as adv-dex's story bot plays one: src/JohtoStory.lua
-- says what each flag and variable is.  The teams have no Ground moves, as those
-- of the bot's other stories.
local function stops(name) return require("tools.journey.johto." .. name) end

return {
  parts = {
    {
      stops = stops("zephyr"),
      team = { { "QUILAVA", 20, "EMBER", "QUICK_ATTACK", "CUT" } },
    },
    {
      stops = stops("hive"),
      town = "JO_VIOLET_CITY",
      team = { { "QUILAVA", 28, "FLAMETHROWER", "CUT", "SWIFT" }, { "CROCONAW", 26, "WATER_GUN", "BITE" } },
    },
    {
      stops = stops("plain"),
      town = "JO_AZALEA_TOWN",
      team = {
        { "QUILAVA", 34, "FLAMETHROWER", "CUT", "SWIFT", "AERIAL_ACE" },
        { "CROCONAW", 32, "SURF", "BITE" },
      },
    },
    {
      stops = stops("fog"),
      town = "JO_GOLDENROD_CITY",
      team = {
        { "TYPHLOSION", 42, "FLAMETHROWER", "CUT", "SWIFT", "AERIAL_ACE" },
        { "FERALIGATR", 40, "SURF", "BITE", "ICE_BEAM", "STRENGTH" },
      },
    },
    {
      stops = stops("sea"),
      town = "JO_ECRUTEAK_CITY",
      surf = true,
      team = {
        { "TYPHLOSION", 48, "FLAMETHROWER", "CUT", "SWIFT", "AERIAL_ACE" },
        { "FERALIGATR", 46, "SURF", "BITE", "ICE_BEAM", "STRENGTH" },
      },
    },
    {
      stops = stops("glacier"),
      town = "JO_OLIVINE_CITY",
      surf = true,
      team = {
        { "TYPHLOSION", 52, "FLAMETHROWER", "CUT", "FLASH", "AERIAL_ACE" },
        { "FERALIGATR", 52, "SURF", "BITE", "ICE_BEAM", "STRENGTH" },
      },
    },
    {
      stops = stops("radio"),
      town = "JO_MAHOGANY_TOWN",
      surf = true,
      team = {
        { "TYPHLOSION", 56, "FLAMETHROWER", "CUT", "FLASH", "AERIAL_ACE" },
        { "FERALIGATR", 56, "SURF", "CRUNCH", "ICE_BEAM", "STRENGTH" },
      },
    },
    {
      stops = stops("rising"),
      town = "JO_GOLDENROD_CITY",
      surf = true,
      team = {
        { "TYPHLOSION", 62, "FLAMETHROWER", "CUT", "FLASH", "AERIAL_ACE" },
        { "FERALIGATR", 62, "SURF", "CRUNCH", "ICE_BEAM", "STRENGTH" },
      },
    },
    {
      stops = stops("league"),
      town = "JO_BLACKTHORN_CITY",
      surf = true,
      team = {
        { "TYPHLOSION", 75, "FLAMETHROWER", "CUT", "THUNDER_PUNCH", "AERIAL_ACE" },
        { "FERALIGATR", 75, "SURF", "WATERFALL", "ICE_BEAM", "STRENGTH" },
      },
    },
  },
  marts = {},
  tutors = {},
}
