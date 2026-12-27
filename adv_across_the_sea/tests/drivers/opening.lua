-- Plays each region from NEW GAME to its first badge with the buttons: the
-- choice, the professor's speech, the starter, the first rival, and the way
-- to Brock or to Roxanne; in Johto, to Elm's errand.  On the way it saves and continues.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=3 tools/driver.sh adv_across_the_sea/tests/drivers/opening.lua
--
-- Copy 1 plays Kanto, copy 2 Hoenn and copy 3 Johto; ONLY=3 plays one;
-- with Johto closed copy 3 has nothing to do.  gen1recomp's own drivers know how to
-- find the way, talk and fight (lib/play.lua).
local S = require("tests.drivers.em_story_util")

local SHARD = tonumber(os.getenv("ONLY") or (os.getenv("SHARD") or "0/3"):match("^%d+") + 1)
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local Openings = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/openings.lua")

local NAME = ({ "Kanto", "Hoenn", "Johto" })[SHARD] or "none"
local SHOTS = NAME:lower() .. "_"
local d = S.new("opening " .. NAME, os.getenv("SHOT_DIR") or "/tmp")

local function hoennBadge(game)
  Play.go(game, "EM_ROUTE101")
  d.check(Play.wasSaid("RUNNING SHOES") and S.flag("FLAG_RECEIVED_RUNNING_SHOES"),
    "MOM waits outside with the RUNNING SHOES")
  Play.go(game, "EM_OLDALE_TOWN", "EM_ROUTE102", "EM_PETALBURG_CITY")
  Play.hoennBadge(game)
end

local REGIONS = {
  { Openings.kanto, "starter", "rival", "pokedex", badge = Play.kantoBadge },
  { Openings.hoenn, "houses", "starter", "rival", badge = hoennBadge },
  { Openings.johto, "starter", "rival" },
}

return function(game)
  local region = REGIONS[SHARD]
  if not region or region[1] == Openings.johto and not Openings.HAS_JOHTO then os.exit(0) end
  Play.start(d)
  Openings.start(Play, d, SHOTS)
  local ok, why = xpcall(function()
    local opening = region[1]
    Openings.newGame(game, opening)
    for i = 2, #region do opening[region[i]](game) end
    if region.badge then region.badge(game) end
  end, function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, SHOTS .. "failed") end
  d.finish()
end
