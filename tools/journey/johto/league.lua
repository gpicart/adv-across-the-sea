-- From Blackthorn City to the HALL OF FAME: home by Route 45, over the sea to
-- TOHJO FALLS, VICTORY ROAD, the ELITE FOUR and LANCE.
local J = require("tools.journey.johto.steps")

local function home(game)
  J.go(game, "ROUTE_45", "ROUTE_46", "ROUTE_46_GATE", "ROUTE_29", "NEW_BARK_TOWN", "ELMS_LAB")
  J.talk(game, "elm")
  J.item("MASTER_BALL")
  J.go(game, "NEW_BARK_TOWN")
end

local function falls(game)
  J.go(game, "ROUTE_27", "TOHJO_FALLS#1")
  J.climb(game)
  J.go(game, "ROUTE_27#3", "ROUTE_26")
end

local function road(game)
  J.go(game, "LEAGUE_GATE#1")
  J.look(game, 8, 3, "up")
  J.flag("LEAGUE_GATE_OPEN")
  J.go(game, "VICTORY_ROAD#1", "VICTORY_ROAD#3", "VICTORY_ROAD#5")
  J.go(game, "LEAGUE_PLATEAU", "LEAGUE_CENTER")
  J.var("VICTORY_ROAD", 1)
end

local ROOMS = { { "WILLS_ROOM", "will" }, { "KOGAS_ROOM", "koga" }, { "BRUNOS_ROOM", "bruno" },
  { "KARENS_ROOM", "karen" } }

local function four(game)
  for _, room in ipairs(ROOMS) do
    J.go(game, room[1])
    J.talk(game, room[2])
    J.flag(room[2]:upper() .. "_BEATEN")
  end
end

local function champion(game)
  J.go(game, "LANCES_ROOM")
  J.toHall(game, 5, 4)
  J.reached("NEW_BARK_TOWN")
  J.flag("CHAMPION")
end

return { J.stop("home", home), J.stop("tohjo_falls", falls), J.stop("victory_road", road),
  J.stop("elite_four", four), J.stop("champion", champion) }
