-- Kanto's Safari Zone inside Emerald, played from the door: paying, a battle
-- with bait, a rock and a ball, the menu, and every way of leaving.  Then
-- Hoenn's own, which must stay as it is.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/safari.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal

local GATE, CENTER = "FR_FUCHSIA_CITY_SAFARI_ZONE_ENTRANCE", "FR_SAFARI_ZONE_CENTER"
local KANTO_MODE, KANTO_SCENE, HOENN_MODE = 0x2800, 0x2406E, 0x88C
local GRASS = 2 -- MB_TALL_GRASS

local function balls() return M.Safari.balls(Kit.session()) end
local function steps() return M.Safari.steps(Kit.session()) end

local function payAndEnter()
  Kit.finish()
  Kit.session().money = 3000
  Kit.go(GATE, 4, 5, "up")
  Kit.step("up")
  Kit.step("up")
  Kit.press("a", function() return M.Map.current == CENTER and not Kit.busy() end)
end

-- What every way out leaves behind.
local function isOut(why)
  Kit.waitFor(function() return M.Map.current == GATE end)
  Kit.finish()
  equal(M.Map.current, GATE, why .. ", back at the entrance")
  check(not M.Safari.isActive(Kit.session()) and not Kit.flag(KANTO_MODE) and M.Player.cellY > 1,
    "and out of the Safari game: " .. Kit.where())
end

local function entering()
  payAndEnter()
  equal(M.Map.current, CENTER, "the clerk lets in who pays")
  equal(Kit.session().money, 2500, "500 less")
  check(balls() == 30 and steps() > 590, ("30 balls and 600 steps: %s, %s"):format(balls(), steps()))
  check(Kit.flag(KANTO_MODE) and not Kit.flag(HOENN_MODE), "by Kanto's flag, not Hoenn's")
end

local function toGrass()
  local def = Kit.game.data.maps[M.Map.current]
  for y = 1, def.height - 2 do
    for x = 1, def.width - 2 do
      if M.Collision.behaviorOn(def, x, y) == GRASS and M.Collision.behaviorOn(def, x + 1, y) == GRASS then
        return Kit.go(M.Map.current, x, y)
      end
    end
  end
end

local function atMenu() return M.Battle.isActive() and M.Battle._phase == "command" and M.BattleUi._mode == "menu" end

local function meet()
  if not M.Battle.isActive() then toGrass() end
  for i = 1, 600 do
    if M.Battle.isActive() then break end
    Kit.step(i % 2 == 0 and "left" or "right")
  end
  Kit.press("a", atMenu, 300)
  U.wait(10)
end

-- BALL, BAIT / ROCK, RUN.
local function choose(slot)
  M.BattleUi._log = {}
  for _ = 1, 2 do
    local now = M.BattleUi._menuIndex
    if (now - slot) % 2 ~= 0 then Kit.tap(now % 2 == 0 and "left" or "right", 6)
    elseif now ~= slot then Kit.tap(now > 2 and "up" or "down", 6) end
  end
  Kit.tap("a", 90)
end

local function logged(text)
  for _, line in ipairs(M.BattleUi.log() or {}) do
    if tostring(line):find(text, 1, true) then return true end
  end
  return false
end

-- One turn; meets another Pokemon when this one has fled.
local function turn(slot, says, shot)
  if not atMenu() then meet() end
  choose(slot)
  check(logged(says), "the player " .. says)
  if shot then Kit.shot(shot) end
  Kit.press("a", function() return atMenu() or not M.Battle.isActive() end, 300)
  Kit.finish()
end

local function battle()
  meet()
  local state = M.Battle.getState()
  check(state and state.safari and not state.safariState.rse, "the grass has a battle of Kanto's Safari")
  local labels = table.concat(M.BattleUi._menuLabels.gText_SafariZoneMenu or {}, " ")
  check(labels:find("BAIT") and labels:find("ROCK"), "its menu is Kanto's: " .. labels)
  Kit.shot("safari-1-menu")
  turn(2, "BAIT", "safari-2-bait")
  turn(3, "ROCK", "safari-3-rock")
  local before = balls()
  turn(1, "SAFARI BALL", "safari-4-ball")
  equal(balls(), before - 1, "a ball less")
  if M.Battle.isActive() then choose(4) end
  Kit.press("a", function() return not M.Battle.isActive() end, 300)
  check(M.Safari.isActive(Kit.session()), "running from the battle does not end the game")
end

local function retiring()
  Kit.finish()
  U.wait(60)
  Kit.tap("start", 60)
  Kit.shot("safari-5-start")
  Kit.tap("a", 60)
  check(Kit.wasSaid("Would you like to exit the SAFARI ZONE"), "RETIRE asks with Kanto's words")
  Kit.shot("safari-6-retire")
  Kit.press("a", function() return M.Map.current == GATE end)
  isOut("retiring")
end

local function noSteps()
  payAndEnter()
  Kit.session().safari.steps = 2
  Kit.said = {}
  Kit.step("up")
  Kit.step("up")
  Kit.waitFor(function() return M.Message.isOpen() end, 120)
  check(Kit.wasSaid("time") or Kit.wasSaid("Time"), "the time is up: " .. table.concat(Kit.said, " "))
  Kit.press("a", function() return M.Map.current == GATE end)
  isOut("with no steps left")
end

local function noBalls()
  payAndEnter()
  Kit.session().safari.balls = 1
  repeat meet() until atMenu()
  choose(1)
  Kit.press("a", function() return M.Map.current == GATE or not M.Battle.isActive() end, 400)
  isOut("with no balls left")
end

local function continuing()
  payAndEnter()
  Kit.saveAndContinue()
  isOut("closing the game inside and continuing")
  equal(M.Flags.getVar(M.Space.store, nil, KANTO_SCENE), 0, "the entrance is ready for the next one")
end

local function hoenn()
  local session = Kit.session()
  Kit.go("EM_SAFARI_ZONE_SOUTH", 32, 33, "up")
  M.Safari.enter(session)
  equal(steps(), 500, "Hoenn's Safari still has its 500 steps")
  check(Kit.flag(HOENN_MODE) and not Kit.flag(KANTO_MODE) and M.Safari.rseConfig(session), "and its own flag")
  M.Safari.exit(session)
end

return Kit.run("safari", {
  function() M.Party.giveMon(Kit.session(), 25, 40) end,
  entering, battle, retiring, noSteps, noBalls, continuing, hoenn,
})
