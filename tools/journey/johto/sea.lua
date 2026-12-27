-- From Ecruteak City to CHUCK's badge, over the sea, and back to JASMINE's
-- with the medicine for the lighthouse's AMPHAROS.
local J = require("tools.journey.johto.steps")

-- Silver comes out of the GYM as the player gets to it.
local function silver(game)
  J.at(game, 10, 14)
  J.walk(game, "up")
end

local function olivine(game)
  J.go(game, "ROUTE_38_GATE", "ROUTE_38", "ROUTE_39", "OLIVINE_CITY")
  silver(game)
  J.go(game, "OLIVINE_CAFE")
  J.talk(game, "strong")
  J.item("HM04")
  J.go(game, "OLIVINE_CITY")
end

-- Through a hole of the fourth floor and up again, on its other side.
local function climb(game)
  J.go(game, "LIGHTHOUSE_1F", "LIGHTHOUSE_2F", "LIGHTHOUSE_3F#2", "LIGHTHOUSE_4F#1")
  J.at(game, 7, 3)
  J.reached("LIGHTHOUSE_3F")
  J.go(game, "LIGHTHOUSE_4F#4", "LIGHTHOUSE_5F#3", "LIGHTHOUSE_6F")
end

-- By the holes by the wall, a floor each.
local function goDown(game)
  for floor = 6, 2, -1 do
    J.at(game, 14, 17 - 2 * floor)
    J.reached("LIGHTHOUSE_" .. floor - 1 .. "F")
  end
  J.go(game, "OLIVINE_CITY")
end

local function lighthouse(game)
  climb(game)
  J.talk(game, "jasmine")
  J.var("AMPHY", 1)
  goDown(game)
end

local function cianwood(game)
  J.go(game, "ROUTE_40", "ROUTE_41", "CIANWOOD_CITY", "CIANWOOD_PHARMACY")
  J.talk(game, "pharmacist")
  J.item("SECRETPOTION")
  J.go(game, "CIANWOOD_CITY")
end

-- The boulders at the sides go up, and the one between them out of the way.
local function dojo(game)
  J.go(game, "CIANWOOD_GYM")
  J.look(game, 13, 16, "up")
  J.walk(game, "up", "down", "left", "left", "up", "right", "up")
  J.badge(game, "chuck", 5)
  J.go(game, "CIANWOOD_CITY")
  J.talk(game, "wife")
  J.item("HM02")
end

local function suicune(game)
  J.at(game, 11, 17)
  J.walk(game, "up")
  J.var("BEASTS", 3)
end

local function amphy(game)
  J.go(game, "ROUTE_41", "ROUTE_40", "OLIVINE_CITY")
  climb(game)
  J.talk(game, "jasmine")
  J.var("AMPHY", 2)
  goDown(game)
end

local function gym(game)
  J.go(game, "OLIVINE_GYM")
  J.badge(game, "jasmine", 6)
end

return { J.stop("olivine", olivine), J.stop("lighthouse", lighthouse), J.stop("cianwood", cianwood),
  J.stop("chuck", dojo), J.stop("suicune", suicune), J.stop("amphy", amphy), J.stop("jasmine", gym) }
