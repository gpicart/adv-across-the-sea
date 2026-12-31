-- From Olivine City to PRYCE's badge: the red GYARADOS of the LAKE OF RAGE
-- and TEAM ROCKET's hideout under Mahogany Town's shop.
local J = require("tools.journey.johto.steps")

local function lake(game)
  J.go(game, "OLIVINE_CITY", "ROUTE_39", "ROUTE_38", "ROUTE_38_GATE", "ECRUTEAK_CITY", "ROUTE_42_GATE", "ROUTE_42",
    "MAHOGANY_TOWN", "MAHOGANY_GATE", "ROUTE_43", "LAKE_OF_RAGE")
  J.talk(game, "red")
  J.item("RED_SCALE")
  J.talk(game, "lance")
  J.var("ROCKETS", 2)
end

local function shop(game)
  J.go(game, "ROUTE_43", "MAHOGANY_GATE", "MAHOGANY_TOWN", "MAHOGANY_SHOP")
  J.var("ROCKETS", 3)
end

-- What opens the boss's door is said by the two who guard it.
local function office(game)
  J.go(game, "ROCKET_HIDEOUT_B1F", "ROCKET_HIDEOUT_B2F#1", "ROCKET_HIDEOUT_B3F#4")
  J.walk(game, "left")
  J.var("ROCKETS", 4)
  J.talk(game, "keeper2")
  J.talk(game, "keeper1")
  J.go(game, "ROCKET_HIDEOUT_B2F#3", "ROCKET_HIDEOUT_B3F#1")
  J.at(game, 8, 11)
  J.var("ROCKETS", 5)
  J.look(game, 10, 11, "up")
  J.at(game, 11, 10)
  J.walk(game, "up")
  J.var("ROCKETS", 6)
end

local function machine(game)
  J.go(game, "ROCKET_HIDEOUT_B2F#2", "ROCKET_HIDEOUT_B3F#2", "ROCKET_HIDEOUT_B2F#5")
  J.look(game, 14, 14, "up")
  J.walk(game, "up")
  J.walk(game, "up")
  J.var("ROCKETS", 7)
  for i = 1, 3 do J.talk(game, "electrode" .. i) end
  J.var("ROCKETS", 8)
end

-- Each slide over the ice ends where the next one starts.
local function gym(game)
  J.go(game, "ROCKET_HIDEOUT_B1F", "MAHOGANY_SHOP", "MAHOGANY_TOWN", "MAHOGANY_GYM")
  J.at(game, 12, 16)
  J.walk(game, "up", "left", "up", "right", "down", "left", "up", "right")
  J.badge(game, "pryce", 7)
end

return { J.stop("lake", lake), J.stop("shop", shop), J.stop("office", office), J.stop("machine", machine),
  J.stop("pryce", gym) }
