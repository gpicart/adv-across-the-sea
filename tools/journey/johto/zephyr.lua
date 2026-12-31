-- From PROF. ELM's laboratory to FALKNER's badge.
local J = require("tools.journey.johto.steps")

local function violet(game)
  J.go(game, "NEW_BARK_TOWN", "ROUTE_29", "CHERRYGROVE_CITY", "ROUTE_30", "ROUTE_31", "ROUTE_31_GATE", "VIOLET_CITY")
end

local function tower(game)
  J.go(game, "SPROUT_TOWER_1F", "SPROUT_TOWER_2F#1", "SPROUT_TOWER_1F#4", "SPROUT_TOWER_2F#2", "SPROUT_TOWER_3F")
  J.talk(game, "elder")
  J.flag("SILVER_LEFT_TOWER")
  J.item("HM05")
end

local function gym(game)
  J.go(game, "SPROUT_TOWER_2F", "SPROUT_TOWER_1F#3", "SPROUT_TOWER_2F#3", "SPROUT_TOWER_1F#2", "VIOLET_CITY",
    "VIOLET_GYM")
  J.badge(game, "falkner", 1)
end

return { J.stop("violet", violet), J.stop("sprout_tower", tower), J.stop("falkner", gym) }
