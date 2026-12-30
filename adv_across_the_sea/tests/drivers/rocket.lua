-- JESSIE, JAMES and MEOWTH by the buttons, wherever they wait: from each cell
-- that starts the scene, with a team, with a single POKéMON, losing with it,
-- and in a save that has gone by.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=14 tools/driver.sh adv_across_the_sea/tests/drivers/rocket.lua
--
-- With fourteen copies each plays a part.  SHOT_DIR gets a picture of each scene.
-- PART=<name> runs one part alone.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local Trio = require("mods.adv_across_the_sea.src.RocketTrio")
local MOON, HIDEOUT, TOWER, SILPH, TUNNEL, CHIMNEY, SAFARI, TAIL, LAKE, RADIO = unpack(Trio.meetings)
local Rush = require("src.ui.game3.whiteout_rush")
local KANTO = require("mods.adv_across_the_sea.src.Regions")[1]
local BLASTOISE, MAGIKARP, SURF = 9, 129, 57
local HEALED_AT = { "FR_PEWTER_CITY_POKEMON_CENTER_1F", 7, 4 }
local fights = {}
local Audio, Sounds = require("src.core.game3.audio"), require("src.core.game3.se_ids")
local isWindy = false -- the wind that brings the balloon goes round and round until it is stopped
local function hasWind() return isWindy end

local function team(species, level, count)
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  for _ = 1, count do M.Party.giveMon(session, species, level, nil) end
  if species == BLASTOISE then
    for _, mon in ipairs(session.party) do mon.moves, mon.pp = { SURF }, { 15 } end
  end
end

local function listen(name, blows)
  local real = Audio[name]
  Audio[name] = function(id, ...)
    if Sounds.resolve(id) == Sounds.SE_M_GUST then isWindy = blows end
    return real(id, ...)
  end
end

local function begin()
  listen("playSe", true)
  listen("stopSe", false)
  local start = M.Bridge.start
  function M.Bridge.start(mod, game, foe, options)
    fights[#fights + 1] = { foe = foe, options = options }
    return start(mod, game, foe, options)
  end
end

local function var(id) return M.Flags.getVar(M.Space.store, nil, id) or 0 end

local function again(meeting, met)
  Kit.setFlag(meeting.hidden, false)
  M.Flags.setVar(M.Space.store, nil, meeting.var, 0)
  M.Flags.setVar(M.Space.store, nil, Trio.MET, met or 0)
  fights = {}
end

local function isThere(who)
  local person = M.Objects.find(Trio.PERSON[who])
  return person ~= nil and person.visible and not person.hidden
end

local LONG = 15 -- seconds: they come and leave by the clock, not by the frames

-- Pictures at some seconds from now.
local function pictures(name, seconds)
  local start = love.timer.getTime()
  for i, after in ipairs(seconds) do
    while love.timer.getTime() - start < after do coroutine.yield() end
    Kit.shot(name .. i)
  end
  return start
end

local function arrive(name)
  check(Kit.waitFor(hasWind, 200), name .. ": the wind blows")
  local start = pictures(name .. "-1-come", { 0.8, 1.6, 2, 2.4, 3 })
  while not isThere("jessie") and love.timer.getTime() - start < LONG do coroutine.yield() end
  check(not hasWind(), name .. ": the wind ends once they are down")
end

local OPPOSITE = { up = "down", down = "up" }

-- Who can be seen before the scene.
local function waits(meeting, name)
  if meeting.entrance then
    check(not isThere("jessie") and not isThere("meowth"), name .. ": they are not seen yet")
    equal(isThere("james"), meeting.entrance == "disguise", name .. ": JAMES")
  else
    check(isThere("jessie") and isThere("james") and isThere("meowth"), name .. ": the three wait")
  end
end

-- Walks onto one of the cells, towards them.  `met`: how many times they have.
local function meet(meeting, spot, name, met)
  Kit.finish("b")
  again(meeting, met)
  local way = OPPOSITE[meeting.facing or "down"]
  Kit.go(meeting.map, spot.x, spot.y + (way == "up" and 1 or -1), way)
  Kit.finish()
  waits(meeting, name)
  U.wait(120)
  Kit.shot(name .. "-1-wait")
  Kit.step(way)
  if meeting.entrance == "balloon" then
    arrive(name)
  end
  check(Kit.waitFor(M.Message.isOpen, 900), name .. ": they come and speak")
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

local AIR = { 0.6, 1.25, 1.65, 2.3, 3.2, 3.75, 4.2, 4.6, 5.7 } -- with the balloon

local function leaves(meeting, name, met)
  check(Kit.waitFor(M.Message.isOpen, 900), name .. ": beaten, they speak")
  Kit.press("a", function() return not isThere("jessie") end, 100)
  if meeting.outside then check(Kit.waitFor(hasWind, 60), name .. ": the wind blows") end
  local start = pictures(name .. "-4-away", meeting.outside and AIR or { 0.05, 0.45, 0.8, 1.75 })
  while not M.Message.isOpen() and love.timer.getTime() - start < LONG do coroutine.yield() end
  check(M.Message.isOpen(), name .. ": and are heard far away")
  check(not hasWind(), name .. ": with no wind left")
  Kit.finish("a")
  check(not isThere("jessie") and not isThere("james") and not isThere("meowth"), name .. ": nobody is left")
  equal(var(meeting.var) .. " " .. var(Trio.MET), "1 " .. (met or 0) + 1, name .. ": it is kept")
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

-- The whole of one, as the time number `met` + 1.
local function whole(meeting, name, met)
  team(BLASTOISE, 70, 2)
  meet(meeting, meeting.spots[1], name, met)
  battle(name)
  leaves(meeting, name, met)
  for _, one in ipairs(meeting.instead or {}) do
    check(M.Flags.getFlag(M.Space.store, nil, M.Flags.trainerFlagId(KANTO.trainers + one.trainer)),
      name .. ": GRUNT " .. one.trainer .. " counts as beaten")
  end
end

local function hideout()
  whole(HIDEOUT, "hideout", 1)
  local isOpen = M.Collision.isWalkable(17, 13)
  check(isOpen, "GIOVANNI's door is open")
  Kit.go("FR_ROCKET_HIDEOUT_B3F", 12, 12)
  Kit.go(HIDEOUT.map, 17, 15, "up")
  U.wait(60)
  Kit.shot("hideout-5-door")
  check(M.Collision.isWalkable(17, 13), "and stays so")
end

local function tower() whole(TOWER, "tower", 2) end

local function silph()
  whole(SILPH, "silph", 4)
  Kit.go(SILPH.map, 2, 17, "down")
  Kit.step("down")
  check(not Kit.busy(), "the way to the BOSS is free")
end

-- Hoenn's own flags, by the name they have in the game.
local HOENN = require("src.core.game3.constants").of("emerald").flags.byName
local function story(name, on) Kit.setFlag(assert(HOENN[name], name), on) end

-- One that waits for its moment, which comes while the player is on the map.
local function later(meeting, name, met)
  team(BLASTOISE, 70, 2)
  Kit.finish("b")
  story(meeting.since[1], false)
  M.Flags.setVar(M.Space.store, nil, meeting.var, 2)
  Kit.setFlag(meeting.hidden, true)
  Kit.go(meeting.map, meeting.spots[2].x, meeting.spots[2].y - 1, "down")
  check(not isThere("jessie"), name .. ": nobody before their moment")
  story(meeting.since[1], true)
  U.wait(10)
  check(isThere("jessie") and var(meeting.var) == 0, name .. ": and then they are there")
  whole(meeting, name, met)
end

local function tunnel() later(TUNNEL, "tunnel", 0) end

local function chimney()
  for _, who in ipairs({ "TEAM_AQUA", "TEAM_MAGMA", "TRAINERS" }) do story("FLAG_HIDE_MT_CHIMNEY_" .. who) end
  later(CHIMNEY, "chimney", 3)
end

local function safari()
  story("FLAG_HIDE_ROUTE_121_TEAM_AQUA_GRUNTS")
  whole(SAFARI, "safari", 4)
  Kit.go(SAFARI.map, 37, 8, "up")
  Kit.step("up")
  check(not Kit.busy(), "the way to the SAFARI ZONE is free")
end

local function johto(name, on)
  Kit.setFlag(require("mods.adv_across_the_sea.src.Johto").flags
    + require("mods.adv_across_the_sea.src.JohtoStory").flags[name], on)
end

-- The salesman: from behind, and then his offer with each answer.
local function tail()
  Kit.finish("b")
  again(TAIL)
  Kit.go(TAIL.map, 7, 74, "up")
  Kit.press("a", M.Message.isOpen, 5)
  Kit.finish("a")
  check(Kit.wasSaid("Not from behind") and not isThere("jessie"), "tail: he sells on the other side")
  team(BLASTOISE, 70, 2)
  meet(TAIL, TAIL.spots[2], "tail", 0)
  check(Kit.press("a", M.Boxes.isOpen, 100), "tail: he asks")
  U.wait(30)
  Kit.shot("tail-2-offer")
  Kit.tap("b", 100)
  check(Kit.wasSaid("all day"), "tail: NO is not what he expected")
  check(Kit.press("a", function() return isThere("jessie") end, 100), "tail: and the disguise is off")
  U.wait(90)
  Kit.shot("tail-2-seen")
  check(isThere("meowth") and isThere("james"), "tail: the three of them")
  battle("tail")
  leaves(TAIL, "tail", 0)
end

-- As when LANCE has gone from the LAKE to the shop.
local function afterLance()
  local vars = require("mods.adv_across_the_sea.src.JohtoStory").vars
  johto("RED_GYARADOS_GONE", true)
  johto("LANCE_OFF_LAKE", true)
  M.Flags.setVar(M.Space.store, nil, require("mods.adv_across_the_sea.src.Johto").vars + vars.ROCKETS, 2)
end

-- They come once LANCE has gone, and again for who loses.
local function lake()
  Kit.finish("b")
  johto("RED_GYARADOS_GONE", true)
  johto("LANCE_OFF_LAKE", false)
  Kit.go(LAKE.map, 19, 33, "down")
  equal(var(LAKE.var), 2, "lake: not while LANCE is there")
  johto("LANCE_OFF_LAKE", true)
  equal(var(LAKE.var), 0, "lake: and once he goes, it is time")
  whole(LAKE, "lake", 1)
end

local function losesInJohto()
  local session = Kit.session()
  Kit.finish("b")
  session.healMap, session.healX, session.healY = unpack(HEALED_AT)
  afterLance()
  for _, meeting in ipairs({ TAIL, LAKE }) do
    team(MAGIKARP, 2, 1)
    meet(meeting, meeting.spots[3], meeting.id .. "-lost")
    battle(meeting.id .. "-lost")
    check(Kit.waitFor(function() return M.Map.current ~= meeting.map end, 3000), "who loses goes back: " .. Kit.where())
    Kit.press("a", function() return not Rush.isActive() and not Kit.busy() end, 300)
    Kit.go(meeting.map, meeting.spots[1].x, meeting.spots[1].y - 1, "down")
    waits(meeting, meeting.id .. " after losing")
    equal(var(meeting.var), 0, meeting.id .. ": and it can be played again")
  end
end

local function radio()
  Kit.finish("b")
  johto("RADIO_ROCKETS_OFF", true)
  Kit.go(RADIO.map, 14, 23, "up")
  check(not isThere("jessie") and var(RADIO.var) == 2, "radio: nobody before the TOWER is taken")
  johto("RADIO_ROCKETS_OFF", false)
  U.wait(10)
  check(isThere("jessie") and isThere("james") and isThere("meowth"), "radio: and then there they are")
  team(BLASTOISE, 70, 2)
  Kit.setFlag(RADIO.hidden, false)
  Kit.go(RADIO.map, 14, 22, "up")
  Kit.shot("radio-1-wait")
  Kit.step("up")
  check(Kit.waitFor(M.Message.isOpen, 900), "radio: they speak")
  U.wait(100)
  Kit.shot("radio-2-hello")
  fights = {}
  M.Flags.setVar(M.Space.store, nil, Trio.MET, 0)
  battle("radio")
  leaves(RADIO, "radio", 0)
  Kit.go(RADIO.map, 14, 21, "up")
  Kit.step("up")
  Kit.step("up")
  check(M.Map.current ~= RADIO.map or Kit.waitFor(function() return M.Map.current ~= RADIO.map end, 300),
    "radio: the way into the TOWER is free")
end

local function past()
  Kit.finish("b")
  again(MOON)
  Kit.go("FR_PEWTER_CITY", 20, 20)
  Kit.setFlag(KANTO.flags + 562)
  Kit.saveAndContinue()
  Kit.go(MOON.map, 13, 21, "up")
  check(not isThere("jessie"), "who has the fossil does not find them")
  Kit.step("up")
  check(not Kit.busy(), "nor the scene")
end

local PARTS = { two = two, alone = alone, loses = loses, past = past,
  hideout = hideout, tower = tower, silph = silph,
  tunnel = tunnel, chimney = chimney, safari = safari,
  tail = Kit.inJohto(tail), lake = Kit.inJohto(lake), radio = Kit.inJohto(radio), again = Kit.inJohto(losesInJohto) }
local ALL = { two, alone, loses, past, hideout, tower, silph, tunnel, chimney, safari,
  PARTS.tail, PARTS.lake, PARTS.radio, PARTS.again }
local shard, shards = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local only = PARTS[os.getenv("PART") or ""] or shards == "14" and ALL[shard % #ALL + 1]
return Kit.run("rocket", only and { begin, only } or { begin, unpack(ALL) })
