-- From Goldenrod City to MORTY's badge: the odd tree, the KIMONO GIRLS and
-- BURNED TOWER.
local J = require("tools.journey.johto.steps")

local function tree(game)
  J.go(game, "GOLDENROD_CITY", "ROUTE_35_GATE", "ROUTE_35", "NATIONAL_PARK_GATE", "NATIONAL_PARK", "ROUTE_36_GATE",
    "ROUTE_36")
  J.talk(game, "floria")
  J.flag("FLORIA_OFF_ROAD")
  J.go(game, "ROUTE_36_GATE", "NATIONAL_PARK", "NATIONAL_PARK_GATE", "ROUTE_35", "ROUTE_35_GATE", "GOLDENROD_CITY",
    "GOLDENROD_FLOWER_SHOP")
  J.talk(game, "OBJ_EVENT_GFX_WOMAN_1")
  J.item("SQUIRTBOTTLE")
end

local function road(game)
  J.go(game, "GOLDENROD_CITY", "ROUTE_35_GATE", "ROUTE_35", "NATIONAL_PARK_GATE", "NATIONAL_PARK", "ROUTE_36_GATE",
    "ROUTE_36")
  J.talk(game, "tree")
  J.flag("TREE_FELL")
  J.talk(game, "smasher")
  J.item("HM06")
  J.go(game, "ROUTE_37", "ECRUTEAK_CITY")
end

local function theater(game)
  J.go(game, "DANCE_THEATER")
  for _, sister in ipairs({ "naoko", "sayo", "zuki", "kuni", "miki" }) do J.talk(game, sister) end
  J.talk(game, "gentleman")
  J.item("HM03")
  J.go(game, "ECRUTEAK_CITY")
end

local function tower(game)
  J.go(game, "BURNED_TOWER_1F")
  J.at(game, 9, 10)
  J.var("BURNED", 1)
  J.walk(game, "left")
  J.reached("BURNED_TOWER_B1F")
  J.at(game, 14, 11)
  J.walk(game, "up")
  J.var("BEASTS", 1)
  J.at(game, 14, 14)
  J.walk(game, "down")
  J.var("BEASTS", 2)
  J.go(game, "BURNED_TOWER_1F", "ECRUTEAK_CITY")
end

local function gym(game)
  J.go(game, "ECRUTEAK_GYM")
  J.round(game, 13, 4, "GYM_FLOOR")
  J.badge(game, "morty", 4)
end

return { J.stop("flower_shop", tree), J.stop("odd_tree", road), J.stop("dance_theater", theater),
  J.stop("burned_tower", tower), J.stop("morty", gym) }
