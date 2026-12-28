-- The wild POKéMON of Johto in battle: in the grass and in the caves of the
-- roads that got more, at the end of each rod, and under the rocks.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/johtowilds.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M = Kit.M
local ROCK_SMASH = 249 -- a move's number

local function setUp() J.begin("JO_OLIVINE_CITY", 23, 15) end

local function land()
  J.wild("JO_ROUTE_36", 42, 4, "wild-36")
  J.wild("JO_ILEX_FOREST", 7, 9, "wild-ilex")
end

local function rods()
  J.fish("JO_OLIVINE_CITY", 23, 15, "right", "OLD", "rod-shore-old")
  J.fish("JO_OLIVINE_CITY", 23, 15, "right", "GOOD", "rod-shore")
  J.fish("JO_ROUTE_32", 10, 51, "down", "GOOD", "rod-bridge")
  J.fish("JO_ROUTE_44", 32, 3, "down", "GOOD", "rod-reeds")
  J.fish("JO_NEW_BARK_TOWN", 34, 13, "down", "SUPER", "rod-sea")
  J.fish("JO_DRAGONS_DEN_B1F", 16, 5, "down", "SUPER", "rod-dragons")
end

local function rocks()
  Kit.setFlag(J.flagId("ZEPHYR_BADGE"))
  M.Session.party[1].moves[1] = { id = ROCK_SMASH, pp = 15, ppUps = 0 }
  J.underRock("JO_DARK_CAVE_WEST", "rock1", "rock-cave")
  J.underRock("JO_ROUTE_40", "rock1", "rock-shore")
end

local PARTS = { land = land, rods = rods, rocks = rocks }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("johtowilds", only and { setUp, only } or { setUp, land, rods, rocks })
