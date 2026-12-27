-- Route 32 to BUGSY's badge: the EGG, Union Cave and the SLOWPOKE WELL.
local J = require("tools.journey.johto.steps")

local function egg(game)
  J.go(game, "VIOLET_CENTER")
  J.talk(game, "aide")
  J.flag("AIDE_AWAY")
  J.go(game, "VIOLET_CITY")
end

local function road(game)
  J.go(game, "ROUTE_32", "UNION_CAVE_1F", "ROUTE_33", "AZALEA_TOWN")
  J.var("ROUTE_32", 1)
end

local function well(game)
  J.go(game, "KURTS_HOUSE")
  J.talk(game, "kurt")
  J.var("WELL", 1)
  J.go(game, "AZALEA_TOWN", "SLOWPOKE_WELL_B1F")
  J.talk(game, "rocket4")
  J.flag("ROCKETS_GONE")
  J.reached("KURTS_HOUSE")
  J.go(game, "AZALEA_TOWN")
end

local function gym(game)
  J.go(game, "AZALEA_GYM")
  J.badge(game, "bugsy", 2)
end

return { J.stop("egg", egg), J.stop("route_32", road), J.stop("slowpoke_well", well), J.stop("bugsy", gym) }
