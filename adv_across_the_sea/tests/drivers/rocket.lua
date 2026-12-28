-- JESSIE, JAMES and MEOWTH by the buttons, wherever they wait: from each cell
-- that starts the scene, with a team, with a single POKéMON, losing with it,
-- and in a save that has gone by.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 tools/driver.sh adv_across_the_sea/tests/drivers/rocket.lua
--
-- With four copies each plays a part.  SHOT_DIR gets a picture of each scene.
-- PART=<name> runs one part alone.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local Trio = require("mods.adv_across_the_sea.src.RocketTrio")
local MOON = Trio.meetings[1]
local BLASTOISE, MAGIKARP, SURF = 9, 129, 57
local HEALED_AT = { "FR_PEWTER_CITY_POKEMON_CENTER_1F", 7, 4 }
local fights = {}

local function team(species, level, count)
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  for _ = 1, count do M.Party.giveMon(session, species, level, nil) end
  if species == BLASTOISE then
    for _, mon in ipairs(session.party) do mon.moves, mon.pp = { SURF }, { 15 } end
  end
end

local function begin()
  local start = M.Bridge.start
  function M.Bridge.start(mod, game, foe, options)
    fights[#fights + 1] = { foe = foe, options = options }
    return start(mod, game, foe, options)
  end
end

local function var(id) return M.Flags.getVar(M.Space.store, nil, id) or 0 end

local function again(meeting)
  Kit.setFlag(meeting.hidden, false)
  M.Flags.setVar(M.Space.store, nil, meeting.var, 0)
  M.Flags.setVar(M.Space.store, nil, Trio.MET, 0)
  fights = {}
end

local function isThere(who)
  local person = M.Objects.find(Trio.PERSON[who])
  return person ~= nil and person.visible and not person.hidden
end

-- Walks onto one of the cells, from the south.
local function meet(meeting, spot, name)
  Kit.finish("b")
  again(meeting)
  Kit.go(meeting.map, spot.x, spot.y + 1, "up")
  Kit.finish()
  check(isThere("jessie") and isThere("james") and isThere("meowth"), name .. ": the three wait")
  U.wait(120)
  Kit.shot(name .. "-1-wait")
  Kit.step("up")
  check(Kit.waitFor(M.Message.isOpen, 400), name .. ": they come and speak")
  U.wait(100)
  Kit.shot(name .. "-2-hello")
end

-- By A: FIGHT, the first move, the first foe; and B twice to leave the team,
-- which opens when the game asks about changing: its menu, and then the list.
local function over()
  for _ = 1, 300 do
    if Kit.press("a", function() return not M.Battle.isActive() end, 10) then return true end
    Kit.tap("b", 20)
    Kit.tap("b", 20)
  end
  return false
end

local function battle(name)
  check(Kit.press("a", M.Battle.isActive, 300), name .. ": a battle")
  U.wait(400)
  Kit.shot(name .. "-3-battle")
  check(over(), name .. ": it ends")
end

local function leaves(meeting, name)
  check(Kit.waitFor(M.Message.isOpen, 900), name .. ": beaten, they speak")
  Kit.press("a", function() return not isThere("jessie") end, 100)
  local start = love.timer.getTime()
  for i, after in ipairs({ 0.05, 0.45, 0.8, 1.75 }) do
    while love.timer.getTime() - start < after do coroutine.yield() end
    Kit.shot(name .. "-4-away" .. i)
  end
  check(Kit.waitFor(M.Message.isOpen, 400), name .. ": and are heard far away")
  Kit.finish("a")
  check(not isThere("jessie") and not isThere("james") and not isThere("meowth"), name .. ": nobody is left")
  equal(var(meeting.var) .. " " .. var(Trio.MET), "1 1", name .. ": it is kept")
  Kit.step("down")
  Kit.step("up")
  check(not Kit.busy(), name .. ": and the player walks on")
end

local function two()
  team(BLASTOISE, 60, 2)
  meet(MOON, MOON.spots[2], "moon")
  battle("moon")
  equal(#fights, 1, "one battle against both")
  check(fights[1].options.twoOpponents, "of the engine's kind")
  leaves(MOON, "moon")
end

local function alone()
  team(BLASTOISE, 60, 1)
  meet(MOON, MOON.spots[1], "alone")
  battle("alone")
  equal(#fights, 1, "one battle, too")
  check(fights[1].options.twoOpponents, "against both, with a single POKéMON")
  leaves(MOON, "alone")
end

local function loses()
  local session = Kit.session()
  Kit.finish("b")
  session.healMap, session.healX, session.healY = unpack(HEALED_AT)
  team(MAGIKARP, 2, 1)
  meet(MOON, MOON.spots[3], "lost")
  battle("lost")
  check(Kit.waitFor(function() return M.Map.current ~= MOON.map end, 3000), "who loses goes back: " .. Kit.where())
  Kit.finish("a")
  check(var(MOON.var) == 0 and not Kit.busy(), "and they still wait")
  Kit.go(MOON.map, 13, 22, "up")
  check(isThere("jessie"), "in the same place")
end

local function past()
  Kit.finish("b")
  again(MOON)
  Kit.go("FR_PEWTER_CITY", 20, 20)
  Kit.setFlag(require("mods.adv_across_the_sea.src.Regions")[1].flags + 562)
  Kit.saveAndContinue()
  Kit.go(MOON.map, 13, 21, "up")
  check(not isThere("jessie"), "who has the fossil does not find them")
  Kit.step("up")
  check(not Kit.busy(), "nor the scene")
end

local PARTS = { two = two, alone = alone, loses = loses, past = past }
local shard, shards = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local only = PARTS[os.getenv("PART") or ""] or shards == "4" and ({ two, alone, loses, past })[shard + 1]
return Kit.run("rocket", only and { begin, only } or { begin, two, alone, loses, past })
