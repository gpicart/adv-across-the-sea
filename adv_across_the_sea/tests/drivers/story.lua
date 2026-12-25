-- Kanto as it is played inside Emerald: talking, a hidden item, arrows that
-- spin, thin ice, music, a wild battle and a trainer who sees the player.
-- Every event of every map is compared by events.lua.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/story.lua
local U = require("tests.drivers.util")

local ANTIDOTE = 14
local GRASS = 2 -- MB_TALL_GRASS
local failures = 0
local M, heard, said = {}, {}, {}

local function check(ok, what)
  if not ok then failures = failures + 1 end
  print("[story]", ok and "ok  " or "FAIL", what)
end

local function waitFor(test, frames)
  for _ = 1, frames or 900 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function songName(id)
  local constants = M.Constants.of("emerald")
  return constants:name("songs", tonumber(id) or 0, "MUS_") or tostring(id)
end

local function watch()
  local playSong, show = M.Audio.playSong, M.Message.show
  function M.Audio.playSong(id, ...)
    heard[#heard + 1] = songName(M.Audio.resolveSong(id))
    return playSong(id, ...)
  end
  function M.Message.show(text, ...)
    said[#said + 1] = text
    return show(text, ...)
  end
end

local function wasHeard(name)
  for _, song in ipairs(heard) do
    if song == name then return true end
  end
  return false
end

local function start(game)
  for name, path in pairs({
    Audio = "core.game3.audio", Bag = "core.game3.bag", Bridge = "core.game3.battle_bridge",
    Constants = "core.game3.constants", Field = "core.game3.field", Map = "core.game3.map",
    Message = "ui.game3.message", Party = "core.game3.party", Player = "core.game3.player",
    Runtime = "core.game3.runtime", Space = "core.game3.scripting.space", Warp = "core.game3.warp",
  }) do M[name] = require("src." .. path) end
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  assert(waitFor(function() return M.Runtime.getSession() and game.phase == "field" end, 2500), "no new game")
  U.wait(60)
  M.Party.giveMon(M.Runtime.getSession(), 25, 40)
  watch()
end

local function go(game, id, x, y, facing)
  waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, id, x, y, facing or "down")
  U.wait(20)
  local there = waitFor(function() return not M.Warp._busy and M.Map.current == id end)
  U.wait(60)
  heard, said = {}, {}
  return there
end

-- Until nobody talks and the player can walk.  With B, which does not start
-- the same talk again.
local function finishTalking(game)
  return waitFor(function()
    if not M.Space.vm:isRunning() and not M.Message.isOpen() and not M.Field.isLocked() then return true end
    U.tap(game, "b")
    return false
  end, 300)
end

-- One cell in a direction.
local function step(game, dir)
  local x, y = M.Player.cellX, M.Player.cellY
  waitFor(function()
    U.hold(game, dir, 1)
    return M.Player.cellX ~= x or M.Player.cellY ~= y
  end, 60)
  U.wait(30)
end

-- The woman of Viridian's school stands still.
local function talking(game)
  local school = game.data.maps.FR_VIRIDIAN_CITY_SCHOOL
  local x, y = school.objects[1].x, school.objects[1].y
  local cell
  for _, side in ipairs({ { 0, 1, "up" }, { 0, -1, "down" }, { 1, 0, "left" }, { -1, 0, "right" } }) do
    if not cell and school.midLayout:collAt(x + side[1], y + side[2]) == 0 then cell = side end
  end
  go(game, "FR_VIRIDIAN_CITY_SCHOOL", x + cell[1], y + cell[2], cell[3])
  U.tap(game, "a")
  U.wait(120)
  check(#said > 0, "someone in Viridian's school talks")
  check(finishTalking(game), "and lets the player go")
end

local function hiddenItem(game)
  local session = M.Runtime.getSession()
  local hidden
  for _, row in ipairs(M.Space.bundle.events.FR_VIRIDIAN_FOREST.bgEvents) do
    if row.item == ANTIDOTE then hidden = row end
  end
  go(game, "FR_VIRIDIAN_FOREST", hidden.x, hidden.y + 1, "up")
  local before = M.Bag.get(session.bag, ANTIDOTE)
  U.tap(game, "a")
  U.wait(60)
  finishTalking(game)
  check(M.Bag.get(session.bag, ANTIDOTE) == before + 1, "a hidden ANTIDOTE is found in Viridian Forest")
  check(M.Space.store.flags[hidden.flag] and hidden.flag > 0x2000, "and only once: flag " .. tostring(hidden.flag))
end

local function spinning(game)
  go(game, "FR_ROCKET_HIDEOUT_B2F", 4, 14, "left")
  waitFor(function()
    U.hold(game, "left", 1)
    return M.Player.cellX < 4
  end, 60)
  U.wait(120)
  check(M.Player.cellX == 1 and M.Player.cellY == 14,
    ("the Rocket Hideout's arrow carries the player: %s,%s"):format(M.Player.cellX, M.Player.cellY))
end

local function thinIce(game)
  go(game, "FR_FOUR_ISLAND_ICEFALL_CAVE_1F", 8, 8, "down")
  step(game, "down")
  check(M.Map.current == "FR_FOUR_ISLAND_ICEFALL_CAVE_1F", "thin ice holds the first time")
  step(game, "up")
  step(game, "down")
  waitFor(function() return M.Map.current ~= "FR_FOUR_ISLAND_ICEFALL_CAVE_1F" end, 300)
  check(M.Map.current == "FR_FOUR_ISLAND_ICEFALL_CAVE_B1F", "and breaks the second: " .. tostring(M.Map.current))
end

-- On the bicycle and off it, with the time a song takes to fade.
local function ride()
  M.Audio.bikeMusic(true, true)
  U.wait(200)
  local songs = table.concat(heard, " ")
  M.Audio.bikeMusic(false)
  U.wait(200)
  return songs
end

local function music(game)
  go(game, "FR_PALLET_TOWN", 6, 8)
  check(songName(M.Audio.currentMapMusic()) == "MUS_RG_PALLET", "Pallet's song")
  check(ride() == "MUS_RG_CYCLING", "Kanto's song for the bicycle")
  go(game, "EM_LITTLEROOT_TOWN", 10, 10)
  check(songName(M.Audio.currentMapMusic()) == "MUS_LITTLEROOT", "Littleroot's song")
  check(ride() == "MUS_CYCLING", "and Hoenn's for the bicycle")
end

-- What the next battle starts with, instead of the battle.
local function nextBattle()
  local own, met = M.Bridge.start, {}
  function M.Bridge.start(_, _, foe, opts)
    met.foe, met.opts = foe, opts
    M.Bridge.start = own
    return true
  end
  return met
end

local function isGrass(def, x, y)
  return require("src.core.game3.collision").behaviorOn(def, x, y) == GRASS
end

local function twoOfGrass(def)
  for y = 1, def.height - 1 do
    for x = 1, def.width - 2 do
      if isGrass(def, x, y) and isGrass(def, x + 1, y) then return x, y end
    end
  end
end

local function wildBattle(game)
  go(game, "FR_ROUTE_1", twoOfGrass(game.data.maps.FR_ROUTE_1))
  local met = nextBattle()
  for i = 1, 300 do
    if met.foe then break end
    step(game, i % 2 == 0 and "left" or "right")
  end
  local species = met.foe and met.foe.species
  check(species == 16 or species == 19, "Route 1's grass has PIDGEY and RATTATA: " .. tostring(species))
end

-- The last one: the battle is left open.
local function trainer(game)
  go(game, "FR_ROUTE_3", 17, 7, "up")
  local started
  local own = M.Bridge.start
  function M.Bridge.start(mod, g, foe, opts, ...)
    started = foe
    return own(mod, g, foe, opts, ...)
  end
  U.hold(game, "up", 20)
  waitFor(function()
    if not started and M.Message.isOpen() then U.tap(game, "a") end
    return started
  end, 900)
  U.wait(300)
  local name = started and started.trainerName
  check(name ~= nil, "a trainer of Route 3 fights: " .. tostring(name))
  check(wasHeard("MUS_RG_VS_TRAINER"), "with Kanto's songs: " .. table.concat(heard, " "))
end

return function(game)
  local ok, why = xpcall(function()
    start(game)
    for _, part in ipairs({ talking, hiddenItem, spinning, thinIce, music, wildBattle, trainer }) do part(game) end
  end, debug.traceback)
  if not ok then check(false, why) end
  print("[story]", failures == 0 and "passed" or failures .. " FAILED")
  os.exit(failures == 0 and 0 or 1)
end
