-- From Azalea Town to WHITNEY's badge: Silver, the FARFETCH'D of Ilex Forest,
-- CUT, and Goldenrod City.
local J = require("tools.journey.johto.steps")

local function silver(game)
  J.go(game, "AZALEA_TOWN", "AZALEA_GATE")
  J.var("AZALEA", 2)
end

-- It runs from who comes by its face; the third time it has to be caught from
-- behind.
local function duck(game)
  J.go(game, "ILEX_FOREST")
  J.talk(game, "apprentice")
  J.var("DUCK", 1)
  J.talk(game, "duck1")
  J.talk(game, "duck2")
  J.look(game, 25, 37, "left")
  J.var("DUCK", 2)
  J.talk(game, "collier")
  J.item("HM01")
end

local function forest(game)
  J.clear(game, "cut1")
  J.go(game, "ROUTE_34_GATE", "ROUTE_34", "GOLDENROD_CITY")
end

-- WHITNEY cries first, until one of her TRAINERS talks to her.
local function gym(game)
  J.go(game, "GOLDENROD_GYM")
  J.talk(game, "whitney")
  J.var("WHITNEY", 1)
  J.at(game, 15, 8)
  J.walk(game, "down")
  J.var("WHITNEY", 2)
  J.badge(game, "whitney", 3)
end

return { J.stop("azalea_silver", silver), J.stop("farfetchd", duck), J.stop("ilex_forest", forest),
  J.stop("whitney", gym) }
