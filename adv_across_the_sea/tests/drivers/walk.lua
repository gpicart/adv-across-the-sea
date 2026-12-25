-- Walks between Hoenn and Kanto inside Emerald: a door on each side, a
-- person, the edge between two maps and the water, on both sides and twice.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/walk.lua
local U = require("tests.drivers.util")

local failures = 0
local function check(ok, what)
  if not ok then failures = failures + 1 end
  print("[walk]", ok and "ok  " or "FAIL", what)
end

local function waitFor(test, frames)
  for _ = 1, frames or 900 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local M = {}

local function start(game)
  for name, path in pairs({
    Runtime = "core.game3.runtime", Map = "core.game3.map", Warp = "core.game3.warp", Player = "core.game3.player",
    Doors = "core.game3.doors", Animation = "core.game3.tileset_anim", Objects = "core.game3.objects",
    Field = "core.game3.field", Tiles = "core.game3.tileset_native", Collision = "core.game3.collision",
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
  local there = waitFor(function() return not M.Warp._busy and M.Map.current == id end)
  U.wait(60)
  return there
end

-- Through the door at (x, y) from the cell below it, and which door opened.
local function throughDoor(game, from, x, y)
  local opened
  go(game, from, x, y + 1)
  for _ = 1, 400 do
    U.hold(game, "up", 1)
    local anim = M.Doors._activeAnim
    opened = opened or anim and anim.tile
    if M.Map.current ~= from then break end
  end
  waitFor(function() return not M.Warp._busy end)
  U.wait(60)
  return M.Map.current, opened
end

local function countChanges(frames)
  local ts = M.Tiles.get(M.Map._def.pair)
  local changes, before = 0, nil
  for _ = 1, frames do
    local now = ts.imageData and ts.imageData:getString() or ""
    if before and now ~= before then changes = changes + 1 end
    before = now
    U.wait(8)
  end
  return changes
end

local function doors(game)
  local map, door = throughDoor(game, "FR_PALLET_TOWN", 6, 7)
  check(map == "FR_PLAYERS_HOUSE_1F", "Pallet's door leads home: " .. tostring(map))
  check(door == "kanto.Pallet", "with Kanto's own door: " .. tostring(door))
  local x, y
  for _, warp in ipairs(game.data.maps.EM_OLDALE_TOWN.warps) do
    if tostring(warp.destMap):find("POKEMON_CENTER") then x, y = warp.x, warp.y end
  end
  map, door = throughDoor(game, "EM_OLDALE_TOWN", x, y)
  check(tostring(map):find("^EM_OLDALE_TOWN_POKEMON_CENTER"), "Oldale's door leads in: " .. tostring(map))
  check(door and not door:find("^kanto"), "with Hoenn's own door: " .. tostring(door))
end

local function water(game)
  go(game, "FR_PALLET_TOWN", 6, 8)
  check(countChanges(20) > 1, "Kanto's water moves")
  go(game, "EM_LITTLEROOT_TOWN", 10, 10)
  check(countChanges(20) > 1, "Hoenn's water and flowers move")
end

local function edge(game)
  go(game, "FR_PALLET_TOWN", 12, 1)
  for _ = 1, 200 do
    U.hold(game, "up", 1)
    if M.Map.current ~= "FR_PALLET_TOWN" then break end
  end
  U.wait(30)
  check(M.Map.current == "FR_ROUTE_1", "Pallet's edge leads to Route 1: " .. tostring(M.Map.current))
end

-- Someone who has nothing to say yet must not hold the player.
local function person(game)
  local x, y
  for _, someone in ipairs(game.data.maps.FR_VIRIDIAN_CITY_MART.objects) do x, y = someone.x, someone.y end
  local cell
  for _, step in ipairs({ { 0, 1, "up" }, { 0, -1, "down" }, { 1, 0, "left" }, { -1, 0, "right" } }) do
    if game.data.maps.FR_VIRIDIAN_CITY_MART.midLayout:collAt(x + step[1], y + step[2]) == 0 then cell = cell or step end
  end
  go(game, "FR_VIRIDIAN_CITY_MART", x + cell[1], y + cell[2])
  U.tap(game, cell[3])
  U.wait(20)
  U.tap(game, "a")
  U.wait(120)
  check(not M.Field.isLocked or not M.Field.isLocked(), "talking to someone lets the player go")
end

-- A trainer who sees the player must not stop them.
local function trainer(game)
  go(game, "FR_ROUTE_3", 10, 9)
  U.wait(200)
  local x = M.Player.cellX
  for _ = 1, 90 do U.hold(game, "right", 1) end
  check(M.Player.cellX > x, ("Route 3 can be walked: %s to %s"):format(x, M.Player.cellX))
end

return function(game)
  local ok, why = xpcall(function()
    start(game)
    local regionOf = game.mods.exports.adv_across_the_sea.regionOf
    check(regionOf("FR_PALLET_TOWN") == "kanto" and regionOf("EM_ROUTE101") == nil, "regionOf")
    for _ = 1, 2 do
      doors(game)
      water(game)
      edge(game)
      person(game)
      trainer(game)
    end
  end, debug.traceback)
  if not ok then check(false, why) end
  print("[walk]", failures == 0 and "passed" or failures .. " FAILED")
  os.exit(failures == 0 and 0 or 1)
end
