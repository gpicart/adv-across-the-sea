-- The sign with the name of a place, in Johto, whose maps are not on
-- Emerald's list: coming by an edge, by a door, into a cave and a tower, and
-- none in a house.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/signs.lua
--
-- SHOT_DIR gets a picture of each one, ours and the game's own.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local U = Kit.U
local TOWN, ROAD = "JO_NEW_BARK_TOWN", "JO_ROUTE_29"

local function rse() return require("src.ui.game3.map_name_popup").Rse end

local function setUp() J.begin(TOWN, 20, 13) end

-- The sign that is down now, waited for.
local function reads(name, shot)
  Kit.waitFor(function()
    local task, window = rse().task, rse().window
    return task and task.state == rse().STATE.WAIT and window and window.name == name
  end, 400)
  Kit.equal(rse().window and rse().window.name, name, "the sign says")
  if shot then Kit.shot(shot) end
end

local function byAnEdge()
  J.cross(TOWN, ROAD)
  reads("ROUTE 29", "route")
  J.cross(ROAD, TOWN)
  reads("NEW BARK TOWN", "town")
end

local function byADoor()
  Kit.go(TOWN, 30, 12, "up")
  Kit.step("up")
  Kit.waitFor(function() return Kit.M.Map.current == "JO_PLAYERS_HOUSE_1F" and not Kit.M.Warp._busy end, 300)
  U.wait(60)
  Kit.check(not rse().task, "a house has no sign")
end

local PLACES = {
  { "JO_VIOLET_CITY", "VIOLET CITY", "city" }, { "JO_SPROUT_TOWER_1F", "SPROUT TOWER", "pagoda" },
  { "JO_ILEX_FOREST", "ILEX FOREST", "forest" }, { "JO_UNION_CAVE_B1F", "UNION CAVE", "cave" },
  { "JO_LEAGUE_PLATEAU", "INDIGO PLATEAU", "plateau" },
}

-- By the first door of each one.
local function everywhere()
  for _, place in ipairs(PLACES) do
    local door = Kit.game.data.maps[place[1]].warps[1]
    Kit.go(place[1], door.x, door.y, "down")
    reads(place[2], place[3])
  end
end

local function classic()
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do
    if row.id == "adv_across_the_sea.screens" then row.step(ctx, 1) end
  end
  J.cross(TOWN, ROAD)
  reads("ROUTE 29", "classic")
end

return Kit.run("signs", { setUp, byAnEdge, byADoor, everywhere, classic })
