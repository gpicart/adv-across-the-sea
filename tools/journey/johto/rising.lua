-- From Goldenrod City to CLAIR's badge: the ICE PATH, Blackthorn City's GYM
-- and the DRAGON'S DEN.
local J = require("tools.journey.johto.steps")

local function road(game)
  J.go(game, "GOLDENROD_CITY",
    "ROUTE_35_GATE", "ROUTE_35", "NATIONAL_PARK_GATE", "NATIONAL_PARK", "ROUTE_36_GATE", "ROUTE_36", "ROUTE_37",
    "ECRUTEAK_CITY", "ROUTE_42_GATE", "ROUTE_42", "MAHOGANY_TOWN", "ROUTE_44", "ICE_PATH_1F")
  J.talk(game, "ball1")
  J.item("HM07")
  J.go(game, "ICE_PATH_B1F#1")
end

-- Through its hole, and up again if the player fell in after it.
local function drop(game, below, back, boulder, x, y)
  J.push(game, boulder, x, y)
  if J.isOn(below) then J.go(game, back) end
end

-- They stop the player on the ice below.
local function boulders(game)
  local holes = { { "boulder3", 7, 14 }, { "boulder2", 6, 9 }, { "boulder1", 13, 4 }, { "boulder4", 14, 15 } }
  for _, row in ipairs(holes) do
    drop(game, "ICE_PATH_B2F_WEST", "ICE_PATH_B1F#2", unpack(row))
  end
  J.go(game, "ICE_PATH_B2F_WEST#1", "ICE_PATH_B3F#1", "ICE_PATH_B2F_EAST#2", "ICE_PATH_B1F#8", "ICE_PATH_1F#4",
    "BLACKTHORN_CITY")
end

-- One boulder makes room for the other, that falls on the lava below.
local function gym(game)
  J.go(game, "BLACKTHORN_GYM_1F", "BLACKTHORN_GYM_2F#1")
  J.push(game, "boulder4", 11, 3)
  J.push(game, "boulder2", 10, 7)
  if not J.isOn("BLACKTHORN_GYM_1F") then J.walk(game, "down", "down") end
  J.reached("BLACKTHORN_GYM_1F")
  J.walk(game, "up", "up", "right")
  J.talk(game, "clair")
  J.var("DRAGONS", 1)
end

local ANSWERS = { "no", "yes", "no", "yes", "no" }

local function den(game)
  J.go(game, "BLACKTHORN_CITY", "DRAGONS_DEN_1F#1", "DRAGONS_DEN_1F#3", "DRAGONS_DEN_B1F#1")
  J.talk(game, "whirlpool")
  J.flag("DEN_WHIRLPOOL_CALM")
  J.go(game, "DRAGON_SHRINE")
  J.talk(game, "master", ANSWERS)
  J.flag("RISING_BADGE")
  J.go(game, "DRAGONS_DEN_B1F")
  J.var("DRAGONS", 3)
end

local function dratini(game)
  J.go(game, "DRAGON_SHRINE")
  J.talk(game, "master")
  J.var("DRAGONS", 4)
  J.go(game, "DRAGONS_DEN_B1F", "DRAGONS_DEN_1F#4", "DRAGONS_DEN_1F#2", "BLACKTHORN_CITY")
end

return { J.stop("route_44", road), J.stop("ice_path", boulders), J.stop("clair", gym), J.stop("dragons_den", den),
  J.stop("dratini", dratini) }
