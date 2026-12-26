-- The map in the POKéPAD's look: the page of each region, with its tabs and
-- the name of the place, FLY's with the cities nobody has been to in grey,
-- and the game's own screen when SCREENS is on CLASSIC.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padmap.lua
--
-- SHOT_DIR gets a picture of every page.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local U, M = Kit.U, Kit.M
local LISTENS = { wall = 4, fly = 12 }

local function screen() return require("src.ui.game3.rse.region_map") end

local function setFlag(game, name)
  Kit.setFlag(M.Constants.of(game):flag(name) + (game == "firered" and 0x2000 or 0))
end

-- Everybody's League is won, and a town of each region was visited.
local function setUp()
  J.begin("JO_ECRUTEAK_CITY", 20, 40)
  for _, name in ipairs({ "FLAG_SYS_GAME_CLEAR", "FLAG_SYS_SEVII_MAP_123", "FLAG_SYS_SEVII_MAP_4567",
    "FLAG_WORLD_MAP_PALLET_TOWN", "FLAG_WORLD_MAP_VIRIDIAN_CITY", "FLAG_WORLD_MAP_VIRIDIAN_FOREST",
    "FLAG_WORLD_MAP_ONE_ISLAND" }) do setFlag("firered", name) end
  for _, name in ipairs({ "FLAG_VISITED_LITTLEROOT_TOWN", "FLAG_VISITED_OLDALE_TOWN", "FLAG_VISITED_RUSTBORO_CITY",
    "FLAG_VISITED_MAUVILLE_CITY" }) do setFlag("emerald", name) end
end

local function open(mode)
  local map = screen().show({ session = Kit.session(), mode = mode })
  Kit.check(Kit.waitFor(function() return map.state == LISTENS[mode] end, 300), mode .. " opens")
  return map
end

local function close()
  Kit.tap("b", 10)
  Kit.check(Kit.waitFor(function() return not screen().active() end, 300), "and closes")
end

local function pages(name, mode)
  local map, seen = open(mode), {}
  for _ = 1, #map.turns do
    U.wait(8)
    seen[#seen + 1] = map.page.name
    Kit.shot(name .. "-" .. map.page.name:gsub("%W+", "-"):lower())
    Kit.tap("r", 10)
  end
  Kit.equal(#map.turns, 6, "the pages")
  Kit.equal(seen[1], "JOHTO", "the first is where the player is")
  Kit.equal(map.page.name, "JOHTO", "and L and R go round")
  return map
end

local function named()
  local map = pages("map", "wall")
  Kit.equal(map.mapSecName, "ECRUTEAK CITY", "the place of the player")
  Kit.tap("up", 12)
  U.wait(12)
  Kit.check(not map.nameShown, "nothing is told of a place that is none")
  close()
end

local function flying()
  pages("fly", "fly")
  close()
end

-- Inside a place that is inside another: both names.
local function forest()
  Kit.go("FR_VIRIDIAN_FOREST", 29, 60, "up")
  local map = open("wall")
  Kit.equal(map.mapSecName, "ROUTE 2", "the forest is in")
  Kit.shot("map-forest")
  close()
end

local function classic()
  local rows, ctx = {}, { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do rows[row.id] = row end
  local own = rows["adv_across_the_sea.screens"]
  own.step(ctx, 1)
  pages("classic", "wall")
  close()
  own.step(ctx, 1)
end

return Kit.run("padmap", { setUp, named, flying, classic, forest })
