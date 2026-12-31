-- The two battles of Johto's story against two (src/OwnDuos.lua), fought to
-- the end: ARIANA and her GRUNT with LANCE beside the player, with a full
-- party to choose from, with a single POKéMON and lost; and ARCHER with ARIANA, at once and
-- one after the other.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/duos.lua
--
-- SHOT_DIR gets pictures of each one.  PART=<name> runs one part alone.
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J, choose = dofile(HERE .. "johto_kit.lua"), dofile(HERE .. "partner_kit.lua")
local Kit, var = J.Kit, J.var
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local HIDEOUT, STUDIO, CENTER = "JO_ROCKET_HIDEOUT_B2F", "JO_RADIO_TOWER_5F", "JO_AZALEA_CENTER"
local LANCES = { 149, 6, 130 } -- DRAGONITE, CHARIZARD and GYARADOS
local RAICHU, PIDGEOT, SNORLAX = 26, 18, 143
local STRONG, LIMIT = 80, 20000

local function party(...)
  M.Session.party = {}
  for _, species in ipairs({ ... }) do M.Party.giveMonToPlayer(M.Session, species, STRONG) end
  return M.Session.party
end

-- A picture of each frame of who throws a ball, until all are on the field.
local function throw(name)
  local player = require("src.core.game3.battle.anim").stage().trainer.player
  local seen, count = player.frame, 0
  for i = 1, 2400 do
    if i % 40 == 0 then Kit.tap("a") else U.wait(1) end
    if player.visible and player.frame ~= seen then
      seen, count = player.frame, count + 1
      Kit.shot(name .. "-throw-" .. count)
    end
    if count > 0 and not player.visible then break end
  end
  U.wait(240)
  Kit.shot(name .. "-field")
end

-- The way into a battle, with pictures of how it begins.
local function begin(name)
  Kit.check(Kit.press("a", M.Battle.isActive, 900), name .. ": the battle begins")
  local state = M.Battle.getState()
  U.wait(230)
  Kit.shot(name .. "-facing")
  throw(name)
  return state
end

local function finish()
  Story.settle(Kit.game, { limit = LIMIT })
  Kit.finish("a")
end

local function ambush()
  Kit.go(CENTER, 7, 6, "up")
  Kit.setFlag(J.flagId("LANCE_OFF_STAIRS"))
  for _, name in ipairs({ "LANCE_OFF_B2F", "ARIANA_GONE", "MACHINE_OPEN" }) do Kit.setFlag(J.flagId(name)) end
  J.setVar("ROCKETS", 6)
  J.into(HIDEOUT, 15, 19, "up", "ariana")
end

local function checkLance(state, half)
  Kit.check(state.double and state.trainerB and state.partner, "two against two")
  Kit.equal(state.playerHalf, half, "who the player brings")
  Kit.equal(#state.playerParty, half + #LANCES, "and LANCE's three")
  local best = 0
  for _, foe in ipairs(state.foeParty) do best = math.max(best, foe.level) end
  for i, species in ipairs(LANCES) do
    local mon = state.playerParty[half + i]
    Kit.equal(mon.species, species, "his " .. i)
    print("[duos]", mon.level, table.concat(mon.moves, " "), mon.maxHp)
  end
  Kit.equal(state.playerParty[half + 1].level, best + 5, "DRAGONITE is five levels over the best of them")
  Kit.equal(#state.foeParty, 6, "ARIANA's three and the GRUNT's three")
end

local function full()
  local mine = party(RAICHU, PIDGEOT, SNORLAX, PIDGEOT, SNORLAX, RAICHU)
  mine[2].hp = 0
  local order = { unpack(mine) }
  ambush()
  choose(Kit, "lance", { 6, 3, 1 })
  local state = begin("lance")
  checkLance(state, 3)
  for i, place in ipairs({ 6, 3, 1 }) do
    Kit.equal(state.playerParty[i].species, order[place].species, "chosen " .. i)
  end
  finish()
  Kit.equal(var("ROCKETS"), 7, "ARIANA goes")
  Kit.equal(#M.Session.party, 6, "LANCE takes his back")
  for i, mon in ipairs(order) do Kit.check(M.Session.party[i] == mon, "the party is as it was: " .. i) end
  Kit.equal(mine[2].hp, 0, "and who had fainted didn't fight")
end

local function single()
  party(SNORLAX)
  ambush()
  checkLance(begin("lance-single"), 1)
  finish()
  Kit.equal(var("ROCKETS"), 7, "with a single POKéMON, too")
  Kit.equal(#M.Session.party, 1, "which is alone again")
end

-- FireRed's two throw in another order (src/LanceBack.lua).
local function asRed()
  local saved = Kit.session().modData
  saved.adv_across_the_sea = saved.adv_across_the_sea or {}
  local own = saved.adv_across_the_sea
  local played, gender = own.character, M.Session.gender
  own.character, M.Session.gender = "red", 0
  party(SNORLAX)
  ambush()
  begin("lance-red")
  finish()
  own.character, M.Session.gender = played, gender
end

local function lost()
  local mine = party(RAICHU)
  Story.setLevel(mine[1], 2)
  ambush()
  mine[1].hp = 1
  begin("lance-lost")
  finish()
  J.rest()
  Kit.equal(M.Map.current, CENTER, "when the player's faint, it is lost")
  Kit.equal(#M.Session.party, 1, "and LANCE's don't stay")
  Kit.equal(mine[1].hp, mine[1].maxHp, "the party is healed")
  Kit.equal(var("ROCKETS"), 6, "and ARIANA waits there")
end

local function studio()
  J.setVar("RADIO", 4)
  for _, name in ipairs({ "CITY_AWAY", "TOWER_GUARD_OFF", "SCOUT_GONE" }) do Kit.setFlag(J.flagId(name)) end
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"), false)
  J.into(STUDIO, 17, 5, "down", "archer")
  Kit.press("a", function() return Kit.wasSaid("two of us") end, 300)
  U.wait(30)
  Kit.shot("archer-ariana")
end

local function together()
  party(SNORLAX, RAICHU)
  studio()
  local state = begin("tower")
  Kit.check(state.double and state.trainerB and not state.partner, "ARCHER and ARIANA at once")
  Kit.equal(#state.foeParty, 6, "with three each")
  finish()
  Kit.equal(var("RADIO"), 5, "and it is over")
end

local function inTurn()
  party(SNORLAX)
  studio()
  local names = {}
  Kit.press("a", M.Battle.isActive, 900)
  Story.settle(Kit.game, { limit = LIMIT, onBattleStart = function(state)
    names[#names + 1] = require("src.core.game3.scripting.trainers").info(state.trainerId).name
    Kit.check(not state.double, "one against one")
  end })
  Kit.finish("a")
  Kit.equal(table.concat(names, " "), "ARIANA ARCHER", "first she, and then he")
  Kit.equal(var("RADIO"), 5, "and it is over, too")
end

local function setUp() J.begin(CENTER, 7, 6) end

local PARTS = { full = full, single = single, asRed = asRed, lost = lost, together = together, inTurn = inTurn }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("duos", only and { setUp, only } or { setUp, full, single, asRed, lost, together, inTurn })
