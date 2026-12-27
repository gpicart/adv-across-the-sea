-- The map in the POKéPAD's look: the page of each region, with its tabs and
-- the name of the place, FLY's with the cities nobody has been to in grey,
-- and the game's own screen when SCREENS is on CLASSIC.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padmap.lua
--
-- SHOT_DIR gets a picture of every page.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M = Kit.U, Kit.M
local LISTENS = { wall = 4, fly = 12 }
-- Where it is played, and the pages there are: without Johto, in Kanto.
local HAS_JOHTO = Kit.hasJohto()
local JOHTO = { page = "JOHTO", city = "ECRUTEAK CITY", map = "JO_ECRUTEAK_CITY", x = 20, y = 40, pages = 6 }
local HOME = HAS_JOHTO and JOHTO
  or { page = "KANTO", city = "CELADON CITY", map = "FR_CELADON_CITY", x = 48, y = 12, pages = 5 }

local function screen() return require("src.ui.game3.rse.region_map") end

local function setFlag(game, name)
  Kit.setFlag(M.Constants.of(game):flag(name) + (game == "firered" and 0x2000 or 0))
end

-- Everybody's League is won, and a town of each region was visited.
local function setUp()
  Kit.go(HOME.map, HOME.x, HOME.y, "down")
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
  Kit.equal(#map.turns, HOME.pages, "the pages")
  Kit.equal(seen[1], HOME.page, "the first is where the player is")
  Kit.equal(map.page.name, HOME.page, "and L and R go round")
  return map
end

local function named()
  local map = pages("map", "wall")
  Kit.equal(map.mapSecName, HOME.city, "the place of the player")
  Kit.press("up", function() return not map.nameShown end, 8)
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

-- What other mods get: each page has its picture, and each place its squares.
local function lent()
  local list = Kit.game.mods.exports.adv_across_the_sea.regionMaps()
  Kit.equal(#list, HOME.pages, "a row for each page")
  for _, page in ipairs(list) do
    local width, height = page.image():getDimensions()
    Kit.check(width == 224 and height == 120, page.name .. " has its picture")
    Kit.check(page.region == "hoenn" or next(page.squares()) ~= nil, page.name .. " has its places")
    if page.name == "KANTO" then
      local wood, town = page.squares()["VIRIDIAN FOREST"], page.squares()["PALLET TOWN"]
      Kit.check(wood and wood[1].inside and town and not town[1].inside, "a town, and what is inside a route")
    end
  end
end

return Kit.run("padmap", { setUp, named, flying, classic, forest, lent })
