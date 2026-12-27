-- The battles of Johto's story, lost on purpose: the player wakes up at the
-- last CENTER with the party healed, nothing of the story has moved, and the
-- battle is there again.  Losing in the LEAGUE is in johto_league.lua.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/losing.lua
--
-- SHOT_DIR gets a picture of each end.  PART=<name> runs one battle alone, and
-- SHARD=0/4 to 3/4 a part of them.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M = Kit.M
local Story = require("tests.drivers.em_story_util")
local Rush = require("src.ui.game3.whiteout_rush")
local CENTER = "JO_AZALEA_CENTER"
local WEAK, STRONG = 2, 100 -- levels
local STILL, LONG = 60, 900 -- frames: nothing else comes, and a scene begins
local MONDAY = 2
local HELPER = 149 -- DRAGONITE

local date = os.date
rawset(os, "date", function(format, at)
  local out = date(format, at)
  if type(out) == "table" then out.wday = MONDAY end
  return out
end)

-- Where the last step to each one is taken, or who is talked to; `vars` and
-- `on`: how far the story is by then.
local FIGHTS = {
  { id = "silver2", map = "JO_AZALEA_TOWN", at = { 12, 12, "left" }, vars = { AZALEA = 1 } },
  { id = "silver3", map = "JO_BURNED_TOWER_1F", at = { 10, 10, "left" } },
  { id = "eusine", map = "JO_CIANWOOD_CITY", at = { 11, 17, "up" }, vars = { BEASTS = 2 } },
  { id = "guard1", map = "JO_ROCKET_HIDEOUT_B1F", at = { 25, 3, "left" } },
  { id = "petrel", map = "JO_ROCKET_HIDEOUT_B3F", at = { 11, 10, "up" }, vars = { ROCKETS = 5 },
    on = { "OFFICE_OPEN" } },
  { id = "ariana", map = "JO_ROCKET_HIDEOUT_B2F", at = { 15, 13, "up" }, vars = { ROCKETS = 6 },
    on = { "LANCE_OFF_STAIRS", "MACHINE_OPEN" } },
  { id = "petrel2", map = "JO_RADIO_TOWER_5F", at = { 1, 3, "down" }, part = 1 },
  { id = "silver4", map = "JO_GOLDENROD_SWITCH_ROOM", at = { 21, 4, "left" }, part = 2 },
  { id = "archer", map = "JO_RADIO_TOWER_5F", at = { 17, 5, "down" }, part = 4 },
  { id = "silver5", map = "JO_VICTORY_ROAD", at = { 15, 7, "up" } },
  { id = "kiyo", map = "JO_MT_MORTAR_B1F", who = "kiyo" },
  { id = "silver6", map = "JO_DRAGONS_DEN_B1F", at = { 21, 23, "left" }, talks = true, on = { "CHAMPION" } },
  { id = "silver7", map = "JO_LEAGUE_CENTER", at = { 4, 3, "up" }, wakes = "JO_LEAGUE_CENTER",
    on = { "CHAMPION", "SILVER_ANSWERED" } },
  { id = "red", map = "JO_MT_SILVER_TOP", who = "peak", helpers = 5, on = { "CHAMPION" } },
}

local function story() return require("mods.adv_across_the_sea.src.Johto").story end

local function setUp() J.begin(CENTER, 7, 6) end

-- TEAM ROCKET is in the RADIO TOWER.
local function taken(step)
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"), false)
  for _, name in ipairs({ "CITY_AWAY", "TOWER_GUARD_OFF", "SCOUT_GONE" }) do Kit.setFlag(J.flagId(name)) end
  J.setVar("RADIO", step)
end

local function prepare(row)
  for name, value in pairs(row.vars or {}) do J.setVar(name, value) end
  for _, name in ipairs(row.on or {}) do Kit.setFlag(J.flagId(name)) end
  if row.part then taken(row.part) end
end

-- All that the story of Johto remembers.
local function memory()
  local out = {}
  for name in pairs(story().flags) do out[name] = J.flag(name) and 1 or 0 end
  for name in pairs(story().vars) do out[name] = J.var(name) end
  return out
end

local function differences(before, after)
  local out = {}
  for name, value in pairs(before) do
    if after[name] ~= value then out[#out + 1] = ("%s %s > %s"):format(name, value, after[name]) end
  end
  table.sort(out)
  return table.concat(out, ", ")
end

-- Up to the battle; what is remembered is looked at just before its scene.
local function start(row)
  if row.who then J.meet(row.map, row.who) else Kit.go(row.map, unpack(row.at)) end
  local before = memory()
  if row.who or row.talks then Kit.tap("a", 20) else Kit.step(row.at[3]) end
  Kit.waitFor(function() return Kit.busy() end, LONG)
  Kit.check(Kit.press("a", M.Battle.isActive, LONG), row.id .. " wants to battle")
  return before
end

-- The words of losing are read, over the black and at the CENTER.
local function canWalk() return not Rush.isActive() and not Kit.busy() end

-- A talk may begin some frames after the one before it.
local function rest()
  local still = 0
  Kit.waitFor(function()
    still = canWalk() and still + 1 or 0
    if still == 0 then Kit.tap("a") end
    return still > STILL
  end, LONG)
  Kit.check(canWalk(), "and walks")
end

-- The first of the party, at that level.
local function level(number, hp)
  local mon = M.Session.party[1]
  Story.setLevel(mon, number)
  mon.hp = hp or mon.maxHp
end

local function lose(row)
  prepare(row)
  Kit.go(CENTER, 7, 6, "up")
  level(WEAK, 1)
  local before = start(row)
  Story.settle(Kit.game, { limit = 20000 })
  rest()
  Kit.shot(row.id .. "-lost")
  Kit.equal(M.Map.current, row.wakes or CENTER, row.id .. " wins, and the player wakes up")
  Kit.check(M.Session.party[1].hp > 1, "in health")
  Kit.equal(differences(before, memory()), "", "the story waits")
  level(STRONG)
  for _ = 1, row.helpers or 0 do M.Party.giveMonToPlayer(M.Session, HELPER, STRONG) end
  start(row)
  Story.settle(Kit.game, { limit = 20000 })
  rest()
  Kit.shot(row.id .. "-won")
  Kit.equal(M.Map.current, row.map, "and then loses")
  setUp()
end

local shard, shards = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts, only = { setUp }, os.getenv("PART")
for i, row in ipairs(FIGHTS) do
  if only == row.id or not only and i % tonumber(shards) == tonumber(shard) then
    parts[#parts + 1] = function() lose(row) end
  end
end
return Kit.run("losing", parts)
