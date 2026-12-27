-- What the drivers of Kanto's special places share: starting a game, going
-- to a map, talking, saving and continuing.  A driver loads it with
--   local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U = require("tests.drivers.util")

local Kit = { U = U, M = {}, said = {}, failures = 0 }
local M = Kit.M

local ENGINE = {
  Bag = "core.game3.bag", Battle = "core.game3.battle", BattleUi = "core.game3.battle.ui",
  Boxes = "ui.game3.choice", Bridge = "core.game3.battle_bridge", Collision = "core.game3.collision",
  Constants = "core.game3.constants", Field = "core.game3.field", Flags = "core.game3.scripting.flags",
  Hud = "ui.game3.hud", Map = "core.game3.map", Message = "ui.game3.message", Objects = "core.game3.objects",
  Party = "core.game3.party", Player = "core.game3.player", Runtime = "core.game3.runtime",
  Safari = "core.game3.safari", Space = "core.game3.scripting.space", Stack = "ui.game3.stack",
  StepEvents = "core.game3.step_events", Warp = "core.game3.warp",
}

function Kit.check(ok, what)
  if not ok then Kit.failures = Kit.failures + 1 end
  print("[" .. Kit.name .. "]", ok and "ok  " or "FAIL", what)
  return ok
end

function Kit.equal(got, want, what)
  return Kit.check(got == want, ("%s: %s%s"):format(what, tostring(got),
    got == want and "" or ", expected " .. tostring(want)))
end

function Kit.waitFor(test, frames)
  for _ = 1, frames or 900 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

function Kit.session() return M.Runtime.getSession() end

-- Whether Johto is open (src/Johto.lua).
function Kit.hasJohto() return require("mods.adv_across_the_sea.src.Johto").open end

-- A part of a driver that is only played with Johto open.
function Kit.inJohto(part)
  return function() if Kit.hasJohto() then part() end end
end

-- For a driver that is all Johto's.
function Kit.onlyJohto()
  if Kit.hasJohto() then return end
  print("Johto is closed (adv_across_the_sea/src/Johto.lua)")
  os.exit(0)
end

-- Every text shown from the last `go` on.
local function listen()
  for _, name in ipairs({ "show", "showStay" }) do
    local own = M.Message[name]
    M.Message[name] = function(text, ...)
      Kit.said[#Kit.said + 1] = tostring(text)
      return own(text, ...)
    end
  end
end

function Kit.wasSaid(text)
  for _, line in ipairs(Kit.said) do
    if line:gsub("%s+", " "):find(text, 1, true) then return true end
  end
  return false
end

function Kit.enter(action)
  Kit.game:_handleBootAction(action)
  assert(Kit.waitFor(function() return Kit.session() and Kit.game.phase == "field" end, 2500), "no field")
  U.wait(60)
end

function Kit.atTitle()
  return Kit.waitFor(function() return Kit.game.phase == "boot" and Kit.game.boot end, 2500)
end

function Kit.go(id, x, y, facing)
  Kit.waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, Kit.game, id, x, y, facing or "down")
  U.wait(20)
  local there = Kit.waitFor(function() return not M.Warp._busy and M.Map.current == id end)
  U.wait(60)
  Kit.said = {}
  return there
end

function Kit.where()
  return ("%s %s,%s"):format(M.Map.current, M.Player.cellX, M.Player.cellY)
end

function Kit.tap(button, frames)
  U.tap(Kit.game, button)
  U.wait(frames or 10)
end

function Kit.busy()
  return M.Space.vm:isRunning() or M.Message.isOpen() or M.Field.isLocked() or M.StepEvents.busy()
    or M.Warp._busy or M.Boxes.isOpen()
end

-- Presses `button` until `test`; nil when it never happens.
function Kit.press(button, test, times)
  for _ = 1, times or 200 do
    if test() then return true end
    Kit.tap(button)
  end
  return test()
end

-- Until nobody talks and the player can walk.
function Kit.finish(button)
  return Kit.press(button or "b", function() return not Kit.busy() end, 400)
end

-- One cell in a direction; false when something is in the way.
function Kit.step(dir)
  local x, y = M.Player.cellX, M.Player.cellY
  local moved = Kit.waitFor(function()
    U.hold(Kit.game, dir, 1)
    return M.Player.cellX ~= x or M.Player.cellY ~= y
  end, 60)
  Kit.waitFor(function() return not M.Player.moving end, 60)
  U.wait(4)
  return moved
end

function Kit.shot(name)
  U.shot(Kit.game, (os.getenv("SHOT_DIR") or "/tmp/adv-mods-shots") .. "/" .. name .. ".png")
end

function Kit.saveAndContinue()
  Kit.game:saveGame()
  Kit.game.softResetRequested = true
  Kit.waitFor(function() return Kit.game.phase ~= "field" end)
  Kit.atTitle()
  Kit.enter({ action = "continue" })
end

-- Whether somebody always comes out from under a map's rocks, or never.
function Kit.underRocks(map, always)
  local wild = require("src.core.game3.encounters").tableFor(map)
  local rocks = wild and (wild.rocks or wild.rockSmash)
  if rocks then rocks.rate = always and 200 or 0 end
end

function Kit.flag(id) return M.Flags.getFlag(M.Space.store, nil, id) == true end
function Kit.setFlag(id, on) M.Flags.setFlag(M.Space.store, nil, id, on ~= false) end

-- A driver: a new game, then each part in its own right.
function Kit.run(name, parts)
  Kit.name = name
  io.stdout:setvbuf("line") -- a run that is cut short still tells how far it came
  return function(game)
    Kit.game = game
    local function guard(part)
      local ok, why = xpcall(part, debug.traceback)
      if not ok then Kit.check(false, why) end
    end
    guard(function()
      for key, path in pairs(ENGINE) do M[key] = require("src." .. path) end
      Kit.atTitle()
      listen()
      Kit.enter({ action = "new_game", name = "MAY", gender = 1 })
    end)
    for _, part in ipairs(parts) do guard(part) end
    print("[" .. name .. "]", Kit.failures == 0 and "passed" or Kit.failures .. " FAILED")
    os.exit(Kit.failures == 0 and 0 or 1)
  end
end

return Kit
