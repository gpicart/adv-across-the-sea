-- Flies to every point of the map, with the buttons: first inside each
-- region, before any League, and then from one region to the other.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 tools/driver.sh adv_across_the_sea/tests/drivers/fly.lua
local U = require("tests.drivers.util")

local INDEX, COUNT = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")

-- The name on the map, and the map where Fly lands.
local KANTO = {
  { "PALLET TOWN", "FR_PALLET_TOWN" }, { "VIRIDIAN CITY", "FR_VIRIDIAN_CITY" },
  { "PEWTER CITY", "FR_PEWTER_CITY" }, { "CERULEAN CITY", "FR_CERULEAN_CITY" },
  { "LAVENDER TOWN", "FR_LAVENDER_TOWN" }, { "VERMILION CITY", "FR_VERMILION_CITY" },
  { "CELADON CITY", "FR_CELADON_CITY" }, { "FUCHSIA CITY", "FR_FUCHSIA_CITY" },
  { "CINNABAR ISLAND", "FR_CINNABAR_ISLAND" }, { "INDIGO PLATEAU", "FR_INDIGO_PLATEAU_EXTERIOR" },
  { "SAFFRON CITY", "FR_SAFFRON_CITY" }, { "ROUTE 4", "FR_ROUTE_4" }, { "ROUTE 10", "FR_ROUTE_10" },
}
local SEVII = {
  { { "ONE ISLAND", "SEVII_ONE_ISLAND" }, { "TWO ISLAND", "FR_TWO_ISLAND" }, { "THREE ISLAND", "FR_THREE_ISLAND" } },
  { { "FOUR ISLAND", "FR_FOUR_ISLAND" }, { "FIVE ISLAND", "FR_FIVE_ISLAND" } },
  { { "SIX ISLAND", "FR_SIX_ISLAND" }, { "SEVEN ISLAND", "FR_SEVEN_ISLAND" } },
}
local HOENN = {
  { "LITTLEROOT TOWN", "EM_LITTLEROOT_TOWN" }, { "OLDALE TOWN", "EM_OLDALE_TOWN" },
  { "DEWFORD TOWN", "EM_DEWFORD_TOWN" }, { "LAVARIDGE TOWN", "EM_LAVARIDGE_TOWN" },
  { "FALLARBOR TOWN", "EM_FALLARBOR_TOWN" }, { "VERDANTURF TOWN", "EM_VERDANTURF_TOWN" },
  { "PACIFIDLOG TOWN", "EM_PACIFIDLOG_TOWN" }, { "PETALBURG CITY", "EM_PETALBURG_CITY" },
  { "SLATEPORT CITY", "EM_SLATEPORT_CITY" }, { "MAUVILLE CITY", "EM_MAUVILLE_CITY" },
  { "RUSTBORO CITY", "EM_RUSTBORO_CITY" }, { "FORTREE CITY", "EM_FORTREE_CITY" },
  { "LILYCOVE CITY", "EM_LILYCOVE_CITY" }, { "MOSSDEEP CITY", "EM_MOSSDEEP_CITY" },
  { "SOOTOPOLIS CITY", "EM_SOOTOPOLIS_CITY" }, { "EVER GRANDE CITY", "EM_EVER_GRANDE_CITY" },
  { "BATTLE FRONTIER", "EM_BATTLE_FRONTIER_OUTSIDE_EAST" },
}
local JOHTO = {
  { "NEW BARK TOWN", "JO_NEW_BARK_TOWN" }, { "CHERRYGROVE CITY", "JO_CHERRYGROVE_CITY" },
  { "VIOLET CITY", "JO_VIOLET_CITY" }, { "AZALEA TOWN", "JO_AZALEA_TOWN" }, { "GOLDENROD CITY", "JO_GOLDENROD_CITY" },
  { "ECRUTEAK CITY", "JO_ECRUTEAK_CITY" }, { "OLIVINE CITY", "JO_OLIVINE_CITY" },
  { "CIANWOOD CITY", "JO_CIANWOOD_CITY" }, { "MAHOGANY TOWN", "JO_MAHOGANY_TOWN" },
  { "BLACKTHORN CITY", "JO_BLACKTHORN_CITY" }, { "INDIGO PLATEAU", "JO_LEAGUE_PLATEAU" },
  { "MT. SILVER", "JO_MT_SILVER" },
}
local HAS_JOHTO = require("mods.adv_across_the_sea.src.Johto").open
local ROAD = "FLAG_SYS_ON_CYCLING_ROAD"
local LISTENING = 12 -- the state in which Emerald's Fly map takes buttons

local failures, M = 0, {}
local function check(ok, what)
  if not ok then failures = failures + 1 end
  print("[fly]", ok and "ok  " or "FAIL", what)
  return ok
end

local function waitFor(test, frames)
  for _ = 1, frames or 900 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function setFlag(game, name)
  local id = M.Constants.of(game):flag(name)
  if game == "firered" then id = id + 0x2000 end
  M.Flags.setFlag(M.Space.store, nil, id, true)
end

local function start(game)
  for name, path in pairs({
    Runtime = "core.game3.runtime", Map = "core.game3.map", Warp = "core.game3.warp", Player = "core.game3.player",
    Field = "core.game3.field", Constants = "core.game3.constants", Flags = "core.game3.scripting.flags",
    Space = "core.game3.scripting.space", Screen = "ui.game3.rse.region_map",
  }) do M[name] = require("src." .. path) end
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  assert(waitFor(function() return M.Runtime.getSession() and game.phase == "field" end, 2500), "no new game")
  U.wait(60)
end

local function go(game, id, x, y)
  waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, id, x, y, "down")
  U.wait(20)
  assert(waitFor(function() return not M.Warp._busy and M.Map.current == id end), id)
  U.wait(60)
end

local function seeEverything()
  for _, game in ipairs({ "firered", "emerald" }) do
    for name in pairs(M.Constants.of(game).flags.byName) do
      if name:find("^FLAG_WORLD_MAP_") or name:find("^FLAG_VISITED_") or name:find("^FLAG_SYS_SEVII_MAP_")
        or name == "FLAG_LANDMARK_BATTLE_FRONTIER" then setFlag(game, name) end
    end
  end
end

-- Johto keeps it by itself: these are what its story leaves in each town, and
-- its League and MT. SILVER are walked into.
local function seeJohto(game)
  local path = "mods.adv_across_the_sea.src."
  local johto = require(path .. "Johto")
  for _, place in ipairs(johto.map.places) do
    if place.known and place.known ~= "CHAMPION" then
      M.Flags.setFlag(M.Space.store, nil, johto.flags + johto.story.flags[place.known], true)
    end
  end
  go(game, "JO_LEAGUE_PLATEAU", 11, 12)
  go(game, "JO_MT_SILVER", 24, 20)
end

local function openMap()
  M.Field.executeFieldMove({ action = "fly", mon = M.Runtime.getSession().party[1] })
  assert(waitFor(function()
    local map = M.Screen.active()
    return map and map.state == LISTENING
  end), "the map did not open")
  return M.Screen.active()
end

-- The square that the map calls `name` and where Fly can land.
local function square(map, name)
  local screen, icons = M.Screen, {}
  for _, icon in ipairs(map.flyIcons) do icons[icon.sec] = true end
  local layout = (map.page.manifest or screen.manifest()).layout
  for row, line in ipairs(layout) do
    for column, sec in ipairs(line) do
      if icons[sec] and screen.mapName(sec):gsub("%s+$", "") == name then
        return column + screen.CURSOR_X_MIN - 1, row + screen.CURSOR_Y_MIN - 1
      end
    end
  end
end

local function pointAt(game, map, x, y)
  for _ = 1, 60 do
    local dx, dy = x - map.cursorX, y - map.cursorY
    if dx == 0 and dy == 0 then break end
    local key = dx > 0 and "right" or dx < 0 and "left" or dy > 0 and "down" or "up"
    local fromX, fromY = map.cursorX, map.cursorY
    U.hold(game, key, 1)
    waitFor(function() return map.cursorX ~= fromX or map.cursorY ~= fromY end, 20)
    waitFor(function() return map.inputFn == "full" end, 20)
  end
  return map.cursorX == x and map.cursorY == y
end

local function turnTo(game, map, point)
  for _ = 1, 7 do
    local x, y = square(map, point[1])
    -- Kanto and Johto have an INDIGO PLATEAU each.
    if x and (map.page.name == "JOHTO") == (point[2]:sub(1, 3) == "JO_") then return x, y end
    U.tap(game, "r")
    U.wait(20)
  end
end

local function standing(id)
  return M.Map.current == id and not M.Warp._busy and not M.Field.locked and not M.Screen.active()
end

local function fly(game, point)
  local from, map = M.Map.current, openMap()
  local x, y = turnTo(game, map, point)
  local pointed = x and pointAt(game, map, x, y)
  if not check(pointed, "the map has " .. point[1]) then
    U.tap(game, "b")
    return waitFor(function() return not M.Screen.active() end)
  end
  U.tap(game, "a")
  local landed = waitFor(function() return standing(point[2]) end, 2500)
  U.wait(20)
  local P = M.Player
  check(landed and P.visible ~= false, ("%s -> %s: %s (%d, %d)"):format(from, point[2], M.Map.current,
    P.cellX, P.cellY))
end

-- Turning the page leads nowhere before a League.
local function staysHome(game, name)
  local map = openMap()
  local page = map.page
  U.tap(game, "r")
  U.wait(20)
  check(map.page == page and page.name == name, name .. "'s map is the only one before a League: " .. page.name)
  U.tap(game, "b")
  check(waitFor(function() return not M.Screen.active() and not M.Field.locked end), "and it closes")
end

local function inside(game, map, x, y, name, points)
  go(game, map, x, y)
  staysHome(game, name)
  for index, point in ipairs(points) do
    if index % COUNT == tonumber(INDEX) then fly(game, point) end
  end
end

-- Flying off the Cycling Road leaves it: the next road is walked.
local function offTheRoad(game)
  local id = M.Constants.of("firered"):flag(ROAD) + 0x2000
  go(game, "FR_ROUTE_17", 12, 60)
  setFlag("firered", ROAD)
  fly(game, KANTO[1])
  check(M.Flags.getFlag(M.Space.store, nil, id) ~= true, "and the Cycling Road is left behind")
end

local function across(game)
  local kanto = {}
  for _, points in ipairs({ KANTO, unpack(SEVII) }) do
    for _, point in ipairs(points) do kanto[#kanto + 1] = point end
  end
  for index = 1, math.max(#kanto, #HOENN) do
    if index % COUNT == tonumber(INDEX) then
      if HAS_JOHTO then fly(game, JOHTO[(index - 1) % #JOHTO + 1]) end
      fly(game, kanto[(index - 1) % #kanto + 1])
      fly(game, HOENN[(index - 1) % #HOENN + 1])
    end
  end
end

return function(game)
  local ok, why = xpcall(function()
    start(game)
    seeEverything()
    if HAS_JOHTO then seeJohto(game) end
    inside(game, "FR_PALLET_TOWN", 6, 8, "KANTO", KANTO)
    offTheRoad(game)
    inside(game, "SEVII_ONE_ISLAND", 14, 6, "SEVII 1-3", SEVII[1])
    inside(game, "FR_FOUR_ISLAND", 18, 21, "SEVII 4-5", SEVII[2])
    inside(game, "FR_SIX_ISLAND", 11, 12, "SEVII 6-7", SEVII[3])
    if HAS_JOHTO then inside(game, "JO_VIOLET_CITY", 31, 43, "JOHTO", JOHTO) end
    inside(game, "EM_OLDALE_TOWN", 6, 17, "HOENN", HOENN)
    setFlag("firered", "FLAG_SYS_GAME_CLEAR")
    across(game)
    -- The League's own square, once the player has been there.
    setFlag("emerald", "FLAG_LANDMARK_POKEMON_LEAGUE")
    fly(game, HOENN[16])
  end, debug.traceback)
  if not ok then check(false, why) end
  print("[fly]", failures == 0 and "passed" or failures .. " FAILED")
  os.exit(failures == 0 and 0 or 1)
end
