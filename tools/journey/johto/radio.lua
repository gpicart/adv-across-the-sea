-- From PRYCE's badge to the end of TEAM ROCKET: Goldenrod City's RADIO TOWER,
-- its tunnel, the switches and the WAREHOUSE where the DIRECTOR is.
local J = require("tools.journey.johto.steps")

local GROUND = 5 -- its line in the list of the lift

local function top(game)
  J.go(game, "MAHOGANY_TOWN", "ROUTE_42", "ROUTE_42_GATE", "ECRUTEAK_CITY", "ROUTE_37", "ROUTE_36", "ROUTE_36_GATE",
    "NATIONAL_PARK", "NATIONAL_PARK_GATE", "ROUTE_35",
    "ROUTE_35_GATE", "GOLDENROD_CITY", "RADIO_TOWER_1F", "RADIO_TOWER_2F#2", "RADIO_TOWER_3F#1", "RADIO_TOWER_4F#2",
    "RADIO_TOWER_5F#1")
  J.at(game, 1, 4)
  J.var("RADIO", 2)
  J.item("BASEMENT_KEY")
end

local function silver(game)
  J.go(game, "RADIO_TOWER_4F#1", "RADIO_TOWER_3F#2", "RADIO_TOWER_2F#1", "RADIO_TOWER_1F#3", "GOLDENROD_CITY",
    "GOLDENROD_SWITCH_ROOM#8", "GOLDENROD_UNDERGROUND#1")
  J.look(game, 18, 8, "up")
  J.go(game, "GOLDENROD_UNDERGROUND#4", "GOLDENROD_SWITCH_ROOM#1")
  J.at(game, 20, 4)
  J.var("RADIO", 3)
end

local function director(game)
  for _, x in ipairs({ 3, 11, 17 }) do J.look(game, x, 2, "up") end
  J.go(game, "GOLDENROD_WAREHOUSE#1")
  J.talk(game, "director")
  J.var("RADIO", 4)
  J.item("CARD_KEY")
end

local function archer(game)
  J.go(game, "GOLDENROD_CELLAR", "GOLDENROD_STORE_LIFT")
  J.press(game, 0, 2, { GROUND })
  J.go(game, "GOLDENROD_STORE_1F", "GOLDENROD_CITY", "RADIO_TOWER_1F", "RADIO_TOWER_2F#2",
    "RADIO_TOWER_3F#1")
  J.look(game, 15, 4, "up")
  J.go(game, "RADIO_TOWER_4F#4", "RADIO_TOWER_5F#2")
  J.at(game, 17, 6)
  J.var("RADIO", 5)
  J.item("CLEAR_BELL")
  J.go(game, "RADIO_TOWER_4F#3", "RADIO_TOWER_3F#3", "RADIO_TOWER_2F#1", "RADIO_TOWER_1F#3", "GOLDENROD_CITY")
end

return { J.stop("radio_tower", top), J.stop("switches", silver), J.stop("director", director),
  J.stop("archer", archer) }
