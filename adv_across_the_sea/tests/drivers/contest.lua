-- The BUG-CATCHING CONTEST of the National Park, from the officer to the
-- prize: a bug caught, a better one, and each way it ends.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/contest.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=prize or PART=ends runs a half.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, var, has = J.Kit, J.var, J.has
local U, M = Kit.U, Kit.M
local GATE, OTHER_GATE, CONTEST = "JO_ROUTE_36_GATE", "JO_NATIONAL_PARK_GATE", "JO_NATIONAL_PARK_CONTEST"
local SCYTHER, CATERPIE = 123, 10
local TUESDAY = 3

-- It is held three days a week: here, always.
local date = os.date
local function sameDay(format, time)
  local out = date(format, time)
  if type(out) == "table" then out.wday = TUESDAY end
  return out
end
rawset(os, "date", sameDay)

local function setUp()
  J.begin(GATE, 6, 6)
  M.Party.giveMonToPlayer(M.Session, CATERPIE, 5)
  M.Bag.add(M.Session.bag, 4, 7)
end

local function enter(gate, x, y, way)
  Kit.go(gate, x, y, way)
  Kit.tap("a", 60)
  if gate == GATE then Kit.shot("offer") end
  Kit.finish("a")
  Kit.waitFor(function() return M.Map.current == CONTEST and not M.Warp._busy end, 600)
  U.wait(30)
  Kit.equal(M.Map.current, CONTEST, "from " .. gate .. " into the CONTEST")
  Kit.equal(has("ITEM_SAFARI_BALL"), 20, "with 20 balls")
  Kit.equal(has("ITEM_POKE_BALL"), 0, "and none of one's own")
end

-- A battle, and what the ball is thrown at caught at once.
-- `turnBag`: it opens at the ITEMS, and later where it was closed.
local function catch(species, level, name, turnBag)
  local bridge, catching = require("src.core.game3.battle_bridge"), require("src.core.game3.battle.catching")
  local try = catching.tryCatch
  function catching.tryCatch() return true, 4 end
  bridge.startWild(require("src.core.game3.runtime")._mod, Kit.game, { species = species, level = level }, {})
  Kit.press("a", function() return M.Battle.isActive() and M.Battle._phase == "command" end, 400)
  U.wait(60)
  Kit.shot(name .. "-battle")
  Kit.tap("right", 10)
  Kit.tap("a", 90)
  if turnBag then Kit.tap("right", 60) end
  Kit.shot(name .. "-bag")
  Kit.press("a", function() return M.Battle._phase ~= "command" end, 60)
  Kit.press("b", function() return not M.Battle.isActive() end, 600)
  catching.tryCatch = try
  U.wait(90)
  Kit.shot(name .. "-told")
end

local function lead()
  enter(GATE, 6, 4, "up")
  local seen = 0
  for _, person in ipairs(M.Space.bundle.events[CONTEST].objects) do
    if not Kit.flag(person.flag) then seen = seen + 1 end
  end
  Kit.equal(seen, 5, "contestants")
  Kit.shot("park")
  catch(CATERPIE, 8, "caterpie", true)
  Kit.finish("a")
  Kit.equal(#M.Session.party, 2, "it is not in the party")
  catch(SCYTHER, 14, "scyther")
  Kit.finish("a")
  Kit.equal(has("ITEM_SAFARI_BALL"), 18, "balls left")
end

local function byTheDoor()
  Kit.go(CONTEST, 38, 19, "right")
  for _ = 1, 3 do Kit.step("right") end
  Kit.waitFor(function() return M.Map.current == GATE and not M.Warp._busy end, 300)
  Kit.waitFor(M.Message.isOpen, 200)
  U.wait(60)
  Kit.shot("leaving")
  Kit.finish("a")
  Kit.shot("after")
  Kit.equal(var("CONTEST"), 0, "it is over")
  Kit.equal(#M.Session.party, 3, "and the SCYTHER is in the party")
  Kit.equal(M.Session.party[3].species, SCYTHER, "it is that one")
  Kit.equal(has("ITEM_POKE_BALL"), 7, "one's own balls are back")
  Kit.equal(has("ITEM_SAFARI_BALL"), 0, "and the others are not")
  local prizes = has("ITEM_SUN_STONE") + has("ITEM_EVERSTONE") + has("ITEM_SITRUS_BERRY") + has("ITEM_ORAN_BERRY")
  Kit.equal(prizes, 1, "one prize")
end

local function again()
  Kit.go(GATE, 6, 4, "up")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.equal(M.Map.current, GATE, "only once a day")
end

local function ends(name, how)
  J.setVar("CONTEST_DAY", 0)
  enter(OTHER_GATE, 2, 5, "left")
  how()
  Kit.waitFor(M.Message.isOpen, 600)
  U.wait(60)
  Kit.shot(name)
  Kit.finish("a")
  Kit.waitFor(function() return M.Map.current == GATE and not M.Warp._busy end, 600)
  Kit.waitFor(M.Message.isOpen, 200)
  Kit.finish("a")
  Kit.equal(var("CONTEST"), 0, name .. ": it is over")
  Kit.equal(M.Map.current, GATE, name .. ": at the judges'")
  Kit.equal(has("ITEM_POKE_BALL"), 7, name .. ": the balls are back")
end

local function endings()
  ends("empty", function() M.Bag.remove(M.Session.bag, 5, 20) end)
  ends("late", function() M.Session.playTime.hours = M.Session.playTime.hours + 1 end)
end

local PARTS = { prize = { setUp, lead, byTheDoor, again }, ends = { setUp, endings } }
return Kit.run("contest", PARTS[os.getenv("PART")] or { setUp, lead, byTheDoor, again, endings })
