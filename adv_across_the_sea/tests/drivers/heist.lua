-- The end of JESSIE, JAMES and MEOWTH by the buttons: the robbery of the SEA
-- MAP in each port, with JESSIE at the player's side, won, lost and with one
-- POKéMON; the number she leaves; and the battle of each week in VIRIDIAN.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=5 tools/driver.sh adv_across_the_sea/tests/drivers/heist.lua
--
-- With five copies each plays a part.  SHOT_DIR gets a picture of each scene.
-- PART=<name> runs one part alone.
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J, choose = dofile(HERE .. "johto_kit.lua"), dofile(HERE .. "partner_kit.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local SOURCE = "mods.adv_across_the_sea.src."
local Story, Rematch = require(SOURCE .. "HeistStory"), require(SOURCE .. "RocketRematch")
local Trio = require(SOURCE .. "RocketTrio")
local MAP_STATE, WITH_JOHTO, SEA_MAP = 0x2FF26, 3, 950
local BLASTOISE, MAGIKARP, SURF = 9, 129, 57
local OPPOSITE = { up = "down", down = "up", left = "right", right = "left" }
local SOON = 60 -- of the seconds a scene may take

local function var(id) return M.Flags.getVar(M.Space.store, nil, id) or 0 end
local function setVar(id, value) M.Flags.setVar(M.Space.store, nil, id, value) end
local function has() return M.Bag.has(M.Session.bag, SEA_MAP, 1) end

local function setUp()
  J.begin("JO_AZALEA_TOWN", 12, 8)
  M.Session = Kit.session()
  setVar(MAP_STATE, WITH_JOHTO)
  M.Bag.add(M.Session.bag, SEA_MAP, 1)
end

local function team(species, level, count)
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  for _ = 1, count do M.Party.giveMon(session, species, level, nil) end
  if species == BLASTOISE then
    for _, mon in ipairs(session.party) do mon.moves, mon.pp = { SURF }, { 15 } end
  end
end

local function waits(ready)
  local start = love.timer.getTime()
  while not ready() and love.timer.getTime() - start < SOON do coroutine.yield() end
  return ready()
end

local function speaks(words)
  return waits(function()
    if M.Message.isOpen() then Kit.tap("a", 6) end
    return Kit.wasSaid(words)
  end)
end

-- By A until it ends, leaving the team when the game asks about changing.
local function battle(name)
  check(waits(function()
    if M.Message.isOpen() then Kit.tap("a", 6) end
    return M.Battle.isActive()
  end), name .. ": a battle")
  U.wait(500)
  Kit.shot(name .. "-5-battle")
  for turn = 1, 400 do
    if Kit.press("a", function() return not M.Battle.isActive() end, 10) then return true end
    if turn == 12 then Kit.shot(name .. "-6-turn") end
    Kit.tap("b", 20)
    Kit.tap("b", 20)
  end
  return false
end

local function shots(name, moments)
  local start = love.timer.getTime()
  for i, at in ipairs(moments) do
    while love.timer.getTime() - start < at do coroutine.yield() end
    Kit.shot(name .. i)
  end
end

-- Walks onto a cell that starts it.
local function robbed(port, spot, name)
  setVar(Story.STATE, 0)
  Kit.said = {}
  local way = OPPOSITE[port.facing]
  local back = { up = { 0, 1 }, left = { 1, 0 } }
  Kit.go("JO_AZALEA_TOWN", 12, 8)
  Kit.go(port.map, spot.x + back[way][1], spot.y + back[way][2], way)
  Kit.finish("b")
  equal(var(Story.STATE), Story.READY, name .. ": they wait for whoever has the map")
  Kit.step(way)
  shots(name .. "-1-comes", { 0.8, 1.6, 2.6 })
  check(speaks("THANK YOU"), name .. ": they come down")
  Kit.shot(name .. "-2-hello")
  check(speaks("LEAVE"), name .. ": and take it")
  Kit.press("a", function() return not M.Message.isOpen() end, 60)
  shots(name .. "-3-falls", { 1.8, 3.4, 4.2, 4.5, 4.8 })
  check(speaks("Nice balloon"), name .. ": but not far")
  check(speaks("CASSIDY"), name .. ": the other two")
  Kit.shot(name .. "-4-pair")
end

local function ends(name)
  check(speaks("got the SEA MAP back"), name .. ": the map comes back")
  Kit.shot(name .. "-7-back")
  check(speaks("Whose side"), name .. ": and they regret it")
  check(speaks("PHONE"), name .. ": a number falls from the sky")
  Kit.finish("a")
  check(has() and var(Story.STATE) == Story.OVER, name .. ": it is over, and the map is in the bag")
  local x, y = M.Player.cellX, M.Player.cellY
  Kit.step("left")
  Kit.step("up")
  check(x ~= M.Player.cellX or y ~= M.Player.cellY, name .. ": the player walks on")
end

local function wins(index, spot, count)
  return function()
    local port = Story.ports[index]
    team(BLASTOISE, 100, count)
    robbed(port, port.spots[spot], port.id)
    if count > 3 then choose(Kit, port.id, { 4, 2, 1 }) end
    check(battle(port.id), port.id .. ": it ends")
    check(speaks("Of who"), port.id .. ": won")
    equal(#Kit.session().party, count, port.id .. ": JESSIE's are not the player's")
    ends(port.id)
  end
end

local function loses()
  local port = Story.ports[1]
  team(MAGIKARP, 2, 1)
  robbed(port, port.spots[1], "lost")
  check(battle("lost"), "lost: it ends")
  check(speaks("Looking for this"), "lost: MEOWTH has the map")
  equal(M.Map.current, port.map, "and nobody is sent away")
  ends("lost")
end

-- JESSIE calls whoever she takes for GIOVANNI, and is in the PHONE from then on.
local function calls()
  local window = require("src.ui.game3.rse.pokenav.call_window")
  local own = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  if own.own.radio then own.own.radio.give() end -- nobody calls about it
  check(not own.own.contacts:hasNumber("rocket"), "phone: nobody has her number before")
  setVar(Story.STATE, Story.OVER)
  check(own.own.contacts:hasNumber("rocket"), "phone: and then she is in it")
  Kit.go("JO_AZALEA_TOWN", 12, 8)
  local isHers = false
  for number = 1, 60 do
    if isHers then break end
    own.steps = own.GAP
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
    local call = window.active()
    if call then
      isHers = call.name == "JESSIE"
      U.wait(200)
      if isHers then Kit.shot("phone") end
      Kit.press("a", function() return not window.active() end, 200)
    end
  end
  check(isHers, "phone: she calls by mistake")
end

local function weekly()
  setVar(Story.STATE, Story.OVER)
  team(BLASTOISE, 100, 3)
  local place = Rematch.PLACE
  Kit.go(place.map, 39, 11, "up")
  U.wait(60)
  Kit.finish("b")
  U.wait(60)
  Kit.shot("week-1-wait")
  Kit.press("a", M.Message.isOpen, 10)
  check(battle("week"), "week: it ends")
  check(speaks("Same time next week"), "week: won")
  check(speaks("treees"), "week: and away")
  Kit.finish("a")
  Kit.go("JO_AZALEA_TOWN", 12, 8)
  Kit.go(place.map, 39, 11, "up")
  U.wait(60)
  Kit.shot("week-2-gone")
  check(M.Flags.getFlag(M.Space.store, nil, Rematch.HIDDEN), "not again this week")
  setVar(Rematch.WEEK, var(Rematch.WEEK) - 1)
  Kit.go("JO_AZALEA_TOWN", 12, 8)
  check(not M.Flags.getFlag(M.Space.store, nil, Rematch.HIDDEN), "and the next one they are there")
  check(M.Objects ~= nil and Trio.PERSON.jessie, "the three")
end

local PARTS = { vermilion = wins(1, 2, 3), slateport = wins(2, 1, 1), olivine = wins(3, 2, 5), lost = loses,
  week = weekly, phone = calls }
local ALL = { PARTS.vermilion, PARTS.slateport, PARTS.olivine, function() loses() weekly() end,
  calls }
local shard, shards = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local only = PARTS[os.getenv("PART") or ""] or shards == "5" and ALL[shard + 1]
return Kit.run("heist", only and { setUp, only } or { setUp, unpack(ALL) })
