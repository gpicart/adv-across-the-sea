-- Plays each region from NEW GAME to its first badge with the buttons: the
-- choice, the professor's speech, the starter, the first rival, and the way
-- to Brock or to Roxanne.  On the way it saves and continues.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/opening.lua
--
-- Copy 1 plays Kanto and copy 2 Hoenn.  gen1recomp's own drivers know how to
-- find the way, talk and fight (lib/play.lua).
local S = require("tests.drivers.em_story_util")

local SHARD = tonumber((os.getenv("SHARD") or "0/2"):match("^%d+")) + 1
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local Openings = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/openings.lua")

local SHOTS = SHARD == 1 and "kanto_" or "hoenn_"
local d = S.new("opening " .. (SHARD == 1 and "Kanto" or "Hoenn"), os.getenv("SHOT_DIR") or "/tmp")

local function hoennBadge(game)
  Play.go(game, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE102", "EM_PETALBURG_CITY")
  Play.hoennBadge(game)
end

local REGIONS = {
  { Openings.kanto, "starter", "rival", "pokedex", badge = Play.kantoBadge },
  { Openings.hoenn, "houses", "starter", "rival", badge = hoennBadge },
}

return function(game)
  local region = REGIONS[SHARD]
  if not region then os.exit(0) end
  Play.start(d)
  Openings.start(Play, d, SHOTS)
  local ok, why = xpcall(function()
    local opening = region[1]
    Openings.newGame(game, opening)
    for i = 2, #region do opening[region[i]](game) end
    region.badge(game)
  end, function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, SHOTS .. "failed") end
  d.finish()
end
