-- The maps that are not Fly's: the TOWN MAP and the one on the wall, the
-- PokeNav's and the Pokedex's, in each region; and that every map of Kanto
-- and Johto has the player somewhere on its page.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/map.lua
local U = require("tests.drivers.util")

local HAS_JOHTO = require("mods.adv_across_the_sea.src.Johto").open
local TOWN_MAP = 361
local LISTENING = 4 -- the state in which Emerald's wall map takes buttons
local TREECKO = 277
local SEA_DECK = "FR_SEA_DECK" -- in the middle of the sea, and nobody walks there

local failures, M = 0, {}
local function check(ok, what)
  if not ok then failures = failures + 1 end
  print("[map]", ok and "ok  " or "FAIL", what)
  return ok
end

local function waitFor(test, frames)
  for _ = 1, frames or 900 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function shot(game, name)
  local dir = os.getenv("SHOT_DIR")
  if dir then U.shot(game, dir .. "/map_" .. name .. ".png") end
end

local function start(game)
  for name, path in pairs({
    Runtime = "core.game3.runtime", Map = "core.game3.map", Warp = "core.game3.warp", Player = "core.game3.player",
    Constants = "core.game3.constants", Flags = "core.game3.scripting.flags", ItemUse = "core.game3.item_use",
    Space = "core.game3.scripting.space", Screen = "ui.game3.rse.region_map", Field = "core.game3.field",
    TownMap = "ui.game3.region_map", Nav = "ui.game3.rse.pokenav.init", Dex = "ui.game3.rse.pokedex",
    Seen = "core.game3.dex", Save = "ui.game3.save_menu", Pokemon = "core.game3.pokemon",
    Party = "core.game3.party", Mapsec = "ui.game3.rse.mapsec", Protocol = "link.Protocol",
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

local function kantoFlag(name)
  M.Flags.setFlag(M.Space.store, nil, M.Constants.of("firered"):flag(name) + 0x2000, true)
end

-- Whichever screen `open` shows has the player on `place`, and closes.
local function shows(game, what, place, open)
  open()
  local there = waitFor(function()
    local map = M.Screen.active()
    return map and map.state == LISTENING
  end)
  local map = M.Screen.active()
  check(there and map.mapSecName == place and map.showPlayerIcon ~= false,
    ("%s: %s"):format(what, there and map.mapSecName or "did not open"))
  shot(game, (what:gsub("%W+", "_")))
  U.tap(game, "b")
  check(waitFor(function() return not M.Screen.active() end), "and it closes")
  U.wait(20)
end

local function townMaps(game, region, place)
  local session = M.Runtime.getSession()
  shows(game, region .. "'s TOWN MAP", place, function()
    local ok, kind = M.ItemUse.useField(session, session.bag, TOWN_MAP)
    check(ok and kind == "map", "the TOWN MAP can be used in " .. region)
  end)
  local closed = false
  shows(game, region .. "'s map on the wall", place, function()
    M.TownMap.show({ session = session, mode = "wall", onClose = function() closed = true end })
  end)
  check(closed, "and the script goes on")
end

-- Every map of the regions, by its number: only where the player is changes.
local function everyMap(game)
  local regionOf = game.mods.exports.adv_across_the_sea.regionOf
  local own, count, lost, broken = M.Map.current, 0, {}, {}
  for id in pairs(game.data.maps) do
    if regionOf(id) then
      M.Map.current, count = id, count + 1
      local ok, map = pcall(M.Screen.newState, { session = M.Runtime.getSession(), mode = "wall" })
      if not ok then broken[#broken + 1] = id .. ": " .. tostring(map)
      elseif id ~= SEA_DECK and (not map.page.region or map.elsewhere) then lost[#lost + 1] = id end
    end
  end
  M.Map.current = own
  table.sort(lost)
  check(count > 400 and #broken == 0, count .. " maps open their page " .. (broken[1] or ""))
  check(#lost == 0, "the player is on the map in all but " .. #lost .. ": " .. table.concat(lost, " "))
end

local function nav(game, name)
  M.Nav.show({ session = M.Runtime.getSession(), game = game })
  U.wait(120)
  shot(game, name .. "_nav_menu")
  for _, view in ipairs({ "full", "zoom" }) do
    U.tap(game, "a")
    U.wait(120)
    shot(game, name .. "_nav_" .. view)
  end
  for _ = 1, 3 do U.tap(game, "b") U.wait(100) end
  check(waitFor(function() return not M.Field.locked end), name .. "'s PokeNav opens and closes")
end

local function dex(game, name)
  local session = M.Runtime.getSession()
  M.Seen.setCaught(session.dex, TREECKO)
  M.Dex.show(session.dex, { session = session, game = game })
  U.wait(150)
  shot(game, name .. "_dex")
  U.tap(game, "a")
  U.wait(200)
  U.tap(game, "a")
  U.wait(200)
  shot(game, name .. "_dex_area")
  for _ = 1, 4 do U.tap(game, "b") U.wait(100) end
end

local function johto(game)
  go(game, "JO_VIOLET_CITY", 31, 43)
  shot(game, "Johto_sign")
  townMaps(game, "Johto", "VIOLET CITY")
  local session = M.Runtime.getSession()
  check(M.Save.locationName(session) == "VIOLET CITY", "a save says where it is")
  M.Party.giveMonToPlayer(session, TREECKO, 5)
  local own = session.party[1]
  own.metLocation = M.Pokemon.currentMapSec(session)
  check(M.Mapsec.name(own.metLocation) == "VIOLET CITY", "and a Pokemon where it was met")
  check(M.Protocol.packMon3(own).metLocation == own.metLocation % 256, "which a trade takes to nowhere")
  dex(game, "Johto")
  go(game, "JO_SPROUT_TOWER_1F", 8, 8)
  shows(game, "Johto's map in a tower", "VIOLET CITY", function()
    M.TownMap.show({ session = M.Runtime.getSession(), mode = "wall" })
  end)
  go(game, "JO_ROUTE_32", 10, 20)
  nav(game, "Johto")
end

return function(game)
  local ok, why = xpcall(function()
    start(game)
    kantoFlag("FLAG_WORLD_MAP_VIRIDIAN_FOREST")
    go(game, "FR_VIRIDIAN_CITY", 26, 27)
    townMaps(game, "Kanto", "VIRIDIAN CITY")
    dex(game, "Kanto")
    go(game, "FR_VIRIDIAN_FOREST", 29, 60)
    nav(game, "Kanto") -- the forest is told under Route 2
    everyMap(game)
    if HAS_JOHTO then johto(game) end
    go(game, "EM_OLDALE_TOWN", 6, 17)
    townMaps(game, "Hoenn", "OLDALE TOWN")
    nav(game, "Hoenn")
    dex(game, "Hoenn")
  end, debug.traceback)
  if not ok then check(false, why) end
  print("[map]", failures == 0 and "passed" or failures .. " FAILED")
  os.exit(failures == 0 and 0 or 1)
end
