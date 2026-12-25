-- The Trainer Tower and Birth Island inside Emerald: the clerk, the first
-- floor and its trainers, the prize; and the stone that brings Deoxys.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/tower.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal

local LOBBY, FLOOR, ISLAND = "FR_TRAINER_TOWER_LOBBY", "FR_TRAINER_TOWER_1F", "FR_BIRTH_ISLAND_EXTERIOR"
local ROOF = "FR_TRAINER_TOWER_ROOF"
local AWAKE, STONE_VAR, HOENN_VAR = 0x2848, 0x2403E, 0x403E
local Tower

local function prepare()
  Tower = require("src.core.game3.trainer_tower")
  M.Party.giveMon(Kit.session(), 150, 50)
  M.Party.giveMon(Kit.session(), 6, 50)
end

local function lobby()
  local lines = {}
  local own = print
  print = function(...) lines[#lines + 1] = tostring((...)); return own(...) end -- luacheck: ignore
  Kit.go(LOBBY, 9, 12, "up")
  while M.Player.cellY > 7 and Kit.step("up") do end
  Kit.press("a", function() return M.Boxes.isOpen() end)
  Kit.shot("tower-1-lobby")
  Kit.press("a", function() return Tower.getChallengeId(Kit.session()) == 0 and not Kit.busy() end)
  print = own -- luacheck: ignore
  local missing
  for _, line in ipairs(lines) do missing = missing or line:find("not baked") and line end
  check(not missing, "the lobby is drawn whole" .. (missing and ": " .. missing or ""))
  equal(Tower.getChallengeId(Kit.session()), 0, "the clerk starts a SINGLE challenge")
end

local function spoke(what)
  local said = table.concat(Kit.said, " ")
  check(said ~= "" and not said:find("missing"), what .. said)
end

-- Two people who fight together, in a challenge of its own.
local function double()
  Kit.go(LOBBY, 9, 8, "up")
  Tower.startChallenge(Kit.session(), Tower.CHALLENGE_TYPE.DOUBLE)
  Kit.go(FLOOR, 9, 14, "up")
  for _ = 1, 3 do Kit.step("up") end
  Kit.press("a", function() return M.Battle.isActive() end)
  local state = M.Battle.getState()
  check(state and state.double, "two of them fight at once")
  spoke("after saying so: ")
  M.Battle.abort("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish("a")
end

local function firstFloor()
  Kit.go(FLOOR, 10, 14, "up")
  Kit.shot("tower-2-floor")
  for _ = 1, 3 do Kit.step("up") end
  Kit.press("a", function() return M.Battle.isActive() end)
  local state = M.Battle.getState()
  check(state and state.trainerTower, "the first floor's trainer fights: " .. tostring(state and state.trainerName))
  check(state and state.trainerPicId > 10000 and state.trainerClass, "as one of Kanto's: "
    .. tostring(require("src.core.game3.rom_text").plain(("gTrainerClassNames[%s]"):format(state.trainerClass))))
  spoke("and says: ")
  U.wait(150)
  Kit.shot("tower-3-battle")
  if state then M.Battle.abort("win") end
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish("a")
  equal(Tower.record(Kit.session()).floorsCleared, 1, "and the floor is won")
end

-- All its floors won, the owner on the roof gives the prize.
local function roof()
  Tower.startChallenge(Kit.session(), Tower.CHALLENGE_TYPE.SINGLE)
  local record, prize = Tower.record(Kit.session()), Tower.prizeItem(Kit.session())
  local before = M.Bag.get(Kit.session().bag, prize)
  record.floorsCleared, record.timer = Tower.MAX_FLOORS, 3600
  Kit.go(ROOF, 9, 8, "up")
  Kit.press("a", function() return M.Boxes.isOpen() end)
  Kit.finish("a")
  spoke("the owner says: ")
  equal(M.Bag.get(Kit.session().bag, prize), before + 1, "and gives the prize, item " .. prize)
  check(record.receivedPrize and record.spokeToOwner, "once, with the time stopped")
  check(record.bestTime and record.bestTime < Tower.MAX_TIME, "the best time is kept: " .. tostring(record.bestTime))
end

-- Walks round the stone: each touch moves it, until Deoxys comes.
local function touch(stone)
  for _, side in ipairs({ { 0, 1, "up" }, { 0, -1, "down" }, { 1, 0, "left" }, { -1, 0, "right" } }) do
    local x, y = stone.cellX + side[1], stone.cellY + side[2]
    if M.Collision.canEnter(Kit.game, x, y, {}) then
      M.Player.cellX, M.Player.cellY, M.Player.targetX, M.Player.targetY = x, y, x, y
      M.Player.px, M.Player.py, M.Player.facing = x * 16, y * 16, side[3]
      break
    end
  end
  U.wait(10)
  Kit.tap("a", 40)
  Kit.waitFor(function() return not M.Space.vm:isRunning() or M.Battle.isActive() end, 600)
end

local function deoxys()
  Kit.go(ISLAND, 15, 18, "up")
  local before = M.Space.store.vars[HOENN_VAR]
  local moved = 0
  for i = 1, 14 do
    local stone = M.Objects.find(1)
    if not stone or M.Battle.isActive() then break end
    local x, y = stone.cellX, stone.cellY
    touch(stone)
    if stone.cellX ~= x or stone.cellY ~= y then moved = moved + 1 end
    if i == 5 then Kit.shot("tower-4-stone") end
  end
  check(moved >= 9, "the stone moves " .. moved .. " times")
  check(Kit.flag(AWAKE), "and wakes DEOXYS")
  equal(M.Space.store.vars[HOENN_VAR], before, "without writing over Hoenn's " .. HOENN_VAR)
  check((tonumber(M.Space.store.vars[STONE_VAR]) or 0) >= 0, "Kanto's own count: "
    .. tostring(M.Space.store.vars[STONE_VAR]))
  Kit.press("a", function() return M.Battle.isActive() end)
  U.wait(400)
  Kit.shot("tower-5-deoxys")
  local state = M.Battle.getState()
  equal(state and state.enemy and state.enemy.mon.species, 410, "who fights")
end

return Kit.run("tower", { prepare, lobby, firstFloor, double, roof, deoxys })
