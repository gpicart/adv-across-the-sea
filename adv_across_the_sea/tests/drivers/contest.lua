-- The BUG-CATCHING CONTEST of the National Park, from the officer to the
-- prize: a bug caught, a better one, and each way it ends.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/contest.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=officers, prize, ends or away runs a part.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, var, has = J.Kit, J.var, J.has
local U, M = Kit.U, Kit.M
local GATE, OTHER_GATE, CONTEST = "JO_ROUTE_36_GATE", "JO_NATIONAL_PARK_GATE", "JO_NATIONAL_PARK_CONTEST"
local SCYTHER, CATERPIE = 123, 10
local TUESDAY = 3
local weekday = TUESDAY

-- It is held three days a week: here, always.
local date = os.date
local function sameDay(format, time)
  local out = date(format, time)
  if type(out) == "table" then out.wday = weekday end
  return out
end
rawset(os, "date", sameDay)

-- The officer is by the park's door today, out of the way, and behind the
-- counter on other days.
local function officerAt(gate, x, y, way, when)
  Kit.go("JO_ROUTE_35", 10, 10, "up") -- it is decided on the way in
  Kit.go(gate, x, y, way)
  U.wait(30)
  Kit.shot(gate .. "-" .. when)
  Kit.tap("a", 60)
  Kit.equal(M.Message.isOpen(), true, gate .. ", " .. when .. ": the officer is there")
  Kit.finish("b")
end

local function officers()
  J.begin(GATE, 6, 6)
  officerAt(GATE, 1, 5, "up", "contest")
  officerAt(OTHER_GATE, 3, 3, "up", "contest")
  Kit.go(OTHER_GATE, 4, 4, "up")
  Kit.step("up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == "JO_NATIONAL_PARK" and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, "JO_NATIONAL_PARK", "the way to the park is free, " .. Kit.where())
  weekday = TUESDAY - 1
  officerAt(GATE, 6, 4, "up", "otherDay")
  officerAt(OTHER_GATE, 3, 5, "left", "otherDay")
  weekday = TUESDAY
end

-- Who is in the party, in order.
local function team()
  local out = {}
  for i, mon in ipairs(M.Session.party) do out[i] = mon.personality end
  return table.concat(out, " ")
end

local function setUp()
  J.begin(GATE, 6, 6)
  for level = 5, 7 do M.Party.giveMonToPlayer(M.Session, CATERPIE, level) end
  M.Bag.add(M.Session.bag, 4, 7)
end

local whole -- the party before the contest

local function enter(gate, x, y, way)
  whole = team()
  Kit.go(gate, x, y, way)
  Kit.tap("a", 60)
  if gate == GATE then Kit.shot("offer") end
  Kit.finish("a")
  Kit.waitFor(function() return M.Map.current == CONTEST and not M.Warp._busy end, 600)
  U.wait(30)
  Kit.equal(M.Map.current, CONTEST, "from " .. gate .. " into the CONTEST")
  Kit.equal(has("ITEM_SAFARI_BALL"), 20, "with 20 balls")
  Kit.equal(#M.Session.party, 1, "and one POKéMON")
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

-- Whether FLY would work, asked as the party's menu does.
local function flies()
  return require("src.core.game3.field_moves").fromMenu("FLY", { party = M.Session.party, mon = M.Session.party[1],
    session = M.Session, store = M.Space.store, mapType = M.Map.currentDef().mapType }).ok
end

local function lead()
  Kit.go("JO_NATIONAL_PARK", 11, 47, "up")
  Kit.setFlag(J.flagId("STORM_BADGE"))
  Kit.equal(flies(), true, "on other days one may fly from the park")
  enter(GATE, 1, 5, "up")
  local seen = 0
  for _, person in ipairs(M.Space.bundle.events[CONTEST].objects) do
    if not Kit.flag(person.flag) then seen = seen + 1 end
  end
  Kit.equal(seen, 5, "contestants")
  Kit.shot("park")
  Kit.equal(flies(), false, "nobody flies away")
  catch(CATERPIE, 8, "caterpie", true)
  Kit.finish("a")
  U.wait(20)
  Kit.shot("tag-one")
  Kit.equal(#M.Session.party, 1, "it is not in the party")
  catch(SCYTHER, 14, "scyther")
  Kit.finish("a")
  U.wait(20)
  Kit.shot("tag-two")
  Kit.tap("start", 60)
  Kit.shot("tag-start")
  Kit.tap("b", 60)
  U.wait(30)
  Kit.equal(has("ITEM_SAFARI_BALL"), 18, "balls left")
end

local function atTheJudges()
  U.wait(40)
  Kit.equal(Kit.where(), GATE .. " 6,4", "before the officer")
  local cells, seen = {}, 0
  for _, person in ipairs(M.Space.bundle.events[GATE].objects) do
    local who = M.Objects.find(person.localId)
    if who and who.visible and not who.hidden and not Kit.flag(person.flag) then
      seen = seen + 1
      cells[who.cellX .. "," .. who.cellY] = true
    end
  end
  Kit.equal(seen, 6, "the officer and five contestants")
  Kit.equal(cells["6,2"] and cells["4,4"] and cells["8,4"] and cells["3,5"] and cells["9,5"] and cells["7,5"], true,
    "each in their place")
  Kit.shot("judged")
end

local function byTheDoor()
  Kit.go(CONTEST, 38, 19, "right")
  for _ = 1, 3 do Kit.step("right") end
  Kit.waitFor(function() return M.Map.current == GATE and not M.Warp._busy end, 300)
  Kit.waitFor(M.Message.isOpen, 200)
  U.wait(60)
  Kit.shot("leaving")
  Kit.press("a", function() return var("CONTEST") == 2 end, 60)
  Kit.waitFor(function() return M.Map.current == GATE and not M.Warp._busy end, 300)
  Kit.waitFor(M.Message.isOpen, 200)
  atTheJudges()
  Kit.finish("a")
  Kit.shot("after")
  for _, way in ipairs({ "down", "down", "left", "left", "up" }) do Kit.step(way) end
  Kit.equal(M.Player.cellX <= 2, true, "and the way out is free, " .. Kit.where())
  Kit.equal(var("CONTEST"), 0, "it is over")
  Kit.equal(#M.Session.party, 5, "and the SCYTHER is in the party")
  Kit.equal(M.Session.party[5].species, SCYTHER, "it is that one")
  Kit.equal(team():sub(1, #whole), whole, "after those who were there")
  Kit.equal(has("ITEM_POKE_BALL"), 7, "one's own balls are back")
  Kit.equal(has("ITEM_SAFARI_BALL"), 0, "and the others are not")
  local prizes = has("ITEM_SUN_STONE") + has("ITEM_EVERSTONE") + has("ITEM_SITRUS_BERRY") + has("ITEM_ORAN_BERRY")
  Kit.equal(prizes, 1, "one prize")
end

local function again()
  Kit.go(GATE, 1, 5, "up")
  Kit.tap("a", 60)
  Kit.finish("a")
  Kit.equal(M.Map.current, GATE, "only once a day")
end

local function ends(name, how)
  J.setVar("CONTEST_DAY", 0)
  enter(OTHER_GATE, 3, 3, "up")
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
  Kit.equal(team(), whole, name .. ": and the others")
end

local function poison()
  local mon = M.Session.party[1]
  mon.status, mon.statusNum, mon.hp = "PSN", 8, 1
  for _ = 1, 3 do
    if not M.Message.isOpen() then Kit.step("up") end
    if not M.Message.isOpen() then Kit.step("down") end
  end
  Kit.waitFor(M.Message.isOpen, 200)
  Kit.shot("poison")
  Kit.press("a", function() return not Kit.busy() end, 40)
end

-- The game as SAVE would write it, and CONTINUE from there.
local function readAgain()
  local game, data = Kit.game, require("src.core.SaveData")
  local folder = debug.getinfo(1, "S").source:match("^@(.*/)")
  local copy = dofile(folder .. "../../src/GameCopy.lua").new({ SaveData = data })
  local save = data.decode(data.encode(copy.withoutOptions(copy:take(game))))
  game:_tearDownField()
  copy:from(save, function() game:_handleBootAction({ action = "continue" }) end)
  M.Session = M.Runtime.getSession()
  Kit.waitFor(function() return M.Map.current == CONTEST and not M.Warp._busy end, 600)
  U.wait(60)
end

-- Saved and read again in the middle, and then away without the judges.
local function away()
  J.setVar("CONTEST_DAY", 0)
  enter(OTHER_GATE, 3, 3, "up")
  catch(SCYTHER, 14, "away", true)
  Kit.finish("a")
  readAgain()
  Kit.equal(M.Map.current .. " " .. #M.Session.party, CONTEST .. " 1", "read again: still alone in the CONTEST")
  Kit.go("JO_ROUTE_35", 10, 10, "up")
  U.wait(30)
  Kit.equal(team():sub(1, #whole), whole, "away: the others are back")
  Kit.equal(#M.Session.party, 5, "away: with what was caught")
  Kit.equal(has("ITEM_POKE_BALL"), 7, "away: and the balls")
  table.remove(M.Session.party)
end

local function endings()
  ends("poisoned", poison)
  ends("empty", function() M.Bag.remove(M.Session.bag, 5, 20) end)
  ends("late", function() M.Session.playTime.hours = M.Session.playTime.hours + 1 end)
end

local PARTS = { prize = { setUp, lead, byTheDoor, again }, ends = { setUp, endings }, officers = { officers },
  away = { setUp, away } }
return Kit.run("contest", PARTS[os.getenv("PART")] or { officers, setUp, lead, byTheDoor, again, endings, away })
