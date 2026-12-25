-- Takes the boat from each region to the other with the buttons: the captain
-- who wants three badges, the crossing, the professor on the other side, the
-- way back at once, and the story from there to its first badge, going by the
-- places of the opening that was not played.  Then the boat between the piers.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 tools/driver.sh adv_across_the_sea/tests/drivers/boat.lua
--
-- Copies 1 and 3 leave Kanto, 2 and 4 Hoenn; 3 and 4 are a girl, and stop
-- before the way to the badge.  1 and 4 give the first POKéMON of the other
-- region a name, and 4 gets there with a full party.  The region left behind is not played: it gets
-- its badges by hand.  With `../adv-challenge/adv_scaling` as one more argument
-- it looks at its options too.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local M = Play.M

local SHARD = tonumber((os.getenv("SHARD") or "0/4"):match("^%d+")) + 1
local IS_GIRL = SHARD > 2
local CAPTAIN, PROFESSOR = 101, 103
local POKE_BALL = 4
local d = S.new("boat " .. SHARD, "/tmp")

local KANTO = {
  name = "KANTO", flags = 0x2000, vars = 0x20000, badge = 0x820, begun = { 0x4055, 6 }, starter = 0x4031,
  pier = { "FR_VERMILION_CITY", 24, 25 }, landing = "FR_PALLET_TOWN", rest = "FR_PLAYERS_HOUSE_1F",
}
local HOENN = {
  name = "HOENN", flags = 0, vars = 0, badge = 0x867, begun = { 0x4084, 5 }, starter = 0x4023,
  pier = { "EM_SLATEPORT_CITY", 27, 40 }, landing = "EM_ROUTE104", rest = "EM_PETALBURG_CITY",
}
-- The first POKéMON there: Hoenn's own, or Johto's in Kanto.  `number` is how
-- the region counts its type; `trio` and `slot`, the steps to it on the screen.
local GRASS = {
  [KANTO] = { number = 0, trio = 1, slot = 0, species = 152 },
  [HOENN] = { number = 0, trio = 0, slot = 0, species = 277 },
}
local FIRE = {
  [KANTO] = { number = 2, trio = 1, slot = 1, species = 155 },
  [HOENN] = { number = 1, trio = 0, slot = 1, species = 280 },
}
local IS_NAMED, IS_FULL = SHARD == 1 or SHARD == 4, SHARD == 4

local function var(region, id) return M.Space.store.vars[region.vars + id] or 0 end
local function balls() return M.Bag.get(S.session().bag, POKE_BALL) end

-- Is this one of a map's people to be seen?
local function isHere(localId)
  local person = S.object(localId)
  return person ~= nil and person.visible and not person.hidden
end

local function badges(region, count)
  for i = 0, count - 1 do M.Space.store.flags[region.flags + region.badge + i] = true end
end

local function begin(game, from)
  Play.must(Play.waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  game:_handleBootAction({ action = "new_game", name = "AAA", gender = IS_GIRL and 1 or 0 })
  Play.must(Play.waitFor(function() return S.session() and game.phase == "field" end), "a new game")
  U.wait(60)
  local store = M.Space.store
  store.vars[from.vars + from.begun[1]] = from.begun[2]
  S.giveMon("SPECIES_BLASTOISE", 50, { "MOVE_SURF", "MOVE_BITE", "MOVE_ICE_BEAM", "MOVE_STRENGTH" })
  for _ = 1, IS_FULL and 5 or 0 do S.giveMon("SPECIES_ZIGZAGOON", 5, { "MOVE_TACKLE" }) end
  S.setFlag("FLAG_SYS_POKEMON_GET")
  S.setFlag("FLAG_SYS_POKEDEX_GET")
end

local function warp(game, map, x, y)
  Play.waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, map, x, y, "down")
  U.wait(20)
  Play.must(Play.waitFor(function() return not M.Warp._busy and S.mapNow() == map end), "to " .. map)
  U.wait(60)
end

local function talkToCaptain(game, answer, until_)
  S.talkTo(game, S.object(CAPTAIN))
  return S.settle(game, { limit = 6000, choice = function() return answer end, until_ = until_ })
end

-- From beside the captain to `map`.
local function sail(game, map, shot)
  local crossed = false
  Play.must(talkToCaptain(game, "yes", function()
    if M.Seagallop.isActive() and not crossed then
      crossed = true
      U.wait(60)
      if shot then d.shot(game, shot) end
    end
    return S.mapNow() == map and not M.Warp._busy
  end), "sails to " .. map)
  d.check(crossed, "with the crossing seen")
end

local function refusals(game, from)
  badges(from, 2)
  warp(game, unpack(from.pier))
  local map = S.mapNow()
  talkToCaptain(game, "yes")
  d.check(S.mapNow() == map and Play.wasSaid("three BADGES"), "with two badges the captain does not sail")
  badges(from, 3)
  talkToCaptain(game, "no")
  d.check(S.mapNow() == map and Play.wasSaid("Take your time"), "nor when the player says no")
end

local function sayNo() return "no" end

-- The last one that was given: in the party, or in the PC.
local function lastGiven()
  local party = S.session().party
  if not IS_FULL then return party[#party] end
  for _, box in ipairs(S.session().storage.boxes) do
    for _, mon in pairs(box.mons or box) do
      if type(mon) == "table" and mon.species then return mon end
    end
  end
end

-- The first POKéMON of the region, with a name or without.
local function takeGift(game, to, gift)
  Play.chooseTrio(game, gift.trio, gift.slot, ("boat_trio_%s%d"):format(to.name, SHARD))
  if IS_NAMED then
    Play.must(S.settle(game, { limit = 6000, until_ = M.Naming.isOpen }), "it can have a name")
    d.shot(game, "boat_nickname" .. SHARD)
    Play.writeName(game, 1, 2)
  else
    Play.must(S.settle(game, { limit = 6000, choice = sayNo, until_ = function() return Play.wasSaid("nickname") end }),
      "or none")
  end
  local mon = lastGiven()
  d.check(mon and mon.species == gift.species, "gets " .. gift.species .. ": " .. tostring(mon and mon.species))
  d.check(mon and (mon.nickname == "BB") == IS_NAMED, "called " .. tostring(mon and mon.nickname))
  d.check(var(to, to.starter) == gift.number, "the rival there knows its type")
  d.check(Play.wasSaid("went to the PC") == IS_FULL, "in the PC only with a full party")
end

local function nameRival(game)
  Play.must(S.settle(game, { limit = 6000, choice = sayNo, until_ = M.Naming.isOpen }), "Oak asks for the rival's name")
  U.wait(60)
  d.shot(game, "boat_naming")
  Play.writeName(game, 2, 2)
end

-- What the professor says of them.  With Advance Scaling installed too, its
-- options, off until then; without it, the badges.
local function levels(game, isOn)
  local scaling = game.mods.exports.adv_scaling
  if not scaling then
    d.check(Play.wasSaid("REGIONS page") == isOn and not Play.wasSaid("keep up"),
      "the badges make it stronger" .. (isOn and "" or ": not yet"))
    return
  end
  local now = scaling.option("levelScaling") .. " " .. scaling.option("wildScaling")
  local isRight = now == (isOn and "all on" or "off off")
  d.check(isRight and Play.wasSaid("keep up") == isOn, "LEVEL and WILD SCALING: " .. now)
end

local function welcome(game, to, starter)
  local before = balls()
  Play.must(Play.waitFor(M.Message.isOpen), "the professor speaks at once")
  d.check(M.Player.facing == "up" and isHere(PROFESSOR), "in front of the player")
  U.wait(90)
  d.shot(game, "boat_welcome_" .. to.name)
  levels(game, false)
  takeGift(game, to, starter[to])
  if to == KANTO then nameRival(game) end
  Play.must(S.settle(game, { limit = 9000, choice = sayNo, watch = Play.closeMap(game) }),
    "and leaves the player free")
  U.wait(30)
  levels(game, true)
  d.shot(game, "boat_landed_" .. to.name)
  d.check(balls() == before + 5, "with five POKé BALLS more: " .. balls())
  d.check(not isHere(PROFESSOR) and isHere(CAPTAIN), "the professor goes, the captain stays")
  d.check(var(to, to.begun[1]) >= to.begun[2], "the opening is behind")
  d.check(S.session().healMap == to.rest, "losing goes back to " .. tostring(S.session().healMap))
  if to == KANTO then
    d.check(S.session().rivalName == "CC" and Play.wasSaid("It's CC!"), "the rival is CC")
  end
end

local function thereAndBack(game, from, to)
  sail(game, from.pier[1])
  d.check(isHere(CAPTAIN), "back at the pier")
  local spoken = #Play.said
  sail(game, to.landing)
  U.wait(120)
  d.check(not S.busy() and #Play.said - spoken <= 6, "the second landing has no welcome")
  Play.continue(game)
  d.check(isHere(CAPTAIN) and not isHere(PROFESSOR), "the captain is there after continuing")
end

local LITTLEROOT = "EM_LITTLEROOT_TOWN"
local HOUSES = { LITTLEROOT .. "_BRENDANS_HOUSE_", LITTLEROOT .. "_MAYS_HOUSE_" }

-- Every place of the opening, to see that nothing of it is left to happen.
local OLD_PLACES = {
  [KANTO] = function(game)
    Play.go(game, "FR_PLAYERS_HOUSE_1F", "FR_PLAYERS_HOUSE_2F", "FR_PLAYERS_HOUSE_1F", "FR_PALLET_TOWN",
      "FR_RIVALS_HOUSE", "FR_PALLET_TOWN", "FR_OAKS_LAB")
    Play.talkTo(game, 4)
    d.shot(game, "boat_lab_" .. KANTO.name .. SHARD)
    Play.go(game, "FR_PALLET_TOWN")
  end,
  [HOENN] = function(game)
    Play.go(game, "EM_PETALBURG_CITY", "EM_ROUTE102", "EM_OLDALE_TOWN", "EM_ROUTE103", "EM_OLDALE_TOWN", "EM_ROUTE101",
      LITTLEROOT)
    for _, house in ipairs(HOUSES) do
      Play.go(game, house .. "1F", house .. "2F")
      d.shot(game, "boat_" .. house .. "2F" .. SHARD)
      Play.go(game, house .. "1F")
      d.shot(game, "boat_" .. house .. "1F" .. SHARD)
      Play.go(game, LITTLEROOT)
    end
    Play.go(game, LITTLEROOT .. "_PROFESSOR_BIRCHS_LAB")
    d.shot(game, "boat_lab_" .. HOENN.name .. SHARD)
    Play.go(game, LITTLEROOT, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE102", "EM_PETALBURG_CITY")
  end,
}

local function piers(game, from, to)
  badges(to, 3)
  warp(game, unpack(to.pier))
  sail(game, from.pier[1])
  sail(game, to.pier[1])
  d.check(isHere(CAPTAIN), "from pier to pier, with three badges in both")
  Play.continue(game)
end

local function journey(game)
  local from, to = KANTO, HOENN
  if SHARD % 2 == 0 then from, to = to, from end
  local starter = IS_GIRL and FIRE or GRASS
  begin(game, from)
  refusals(game, from)
  sail(game, to.landing, "boat_crossing_" .. to.name)
  welcome(game, to, starter)
  thereAndBack(game, from, to)
  OLD_PLACES[to](game)
  if not IS_GIRL then
    if to == KANTO then Play.kantoBadge(game) else Play.hoennBadge(game) end
  end
  piers(game, from, to)
end

return function(game)
  Play.start(d)
  M.Warp, M.Runtime = require("src.core.game3.warp"), require("src.core.game3.runtime")
  M.Bag, M.Seagallop = require("src.core.game3.bag"), require("src.ui.game3.seagallop")
  local ok, why = xpcall(function() journey(game) end,
    function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, "boat_failed" .. SHARD) end
  d.finish()
end
