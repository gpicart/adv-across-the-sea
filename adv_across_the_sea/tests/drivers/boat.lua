-- Takes the boat between the three regions with the buttons: the captain who
-- wants three badges and asks where to, the crossing, the professor on the
-- other side, the way back at once, and the story from there to its first
-- badge, going by the places of the opening that was not played.  Then the
-- boat between the piers.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=8 tools/driver.sh adv_across_the_sea/tests/drivers/boat.lua
--
-- Each copy takes one crossing (JOURNEYS): the six there are, and the first
-- two again with a girl, who stops before the way to the badge.  Some give the
-- first POKéMON of the other region a name, and 4 gets there with a full
-- party.  Those that go to Johto go on from its landing to the third region;
-- with it closed only the first four play.
-- The region left behind is not played: it gets its badges by hand.  With
-- `../adv-challenge/adv_scaling` as one more argument it looks at its options
-- too.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local M = Play.M

local SHARD = tonumber((os.getenv("SHARD") or "0/4"):match("^%d+")) + 1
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
local JOHTO = {
  name = "JOHTO", flags = 0x3000, vars = 0x30000, badge = 0x100, begun = { 0x20, 5 }, starter = 0x21,
  pier = { "JO_OLIVINE_CITY", 20, 25 }, landing = "JO_NEW_BARK_TOWN", rest = "JO_CHERRYGROVE_CENTER",
}
local JOURNEYS = {
  { KANTO, HOENN, isNamed = true }, { HOENN, KANTO }, { KANTO, HOENN, isGirl = true },
  { HOENN, KANTO, isGirl = true, isNamed = true, isFull = true },
  { KANTO, JOHTO, HOENN }, { HOENN, JOHTO, KANTO, isGirl = true, isNamed = true },
  { JOHTO, KANTO }, { JOHTO, HOENN, isGirl = true },
}
local TRIP = JOURNEYS[SHARD]
local HAS_JOHTO = require("mods.adv_across_the_sea.src.Johto").open
local IS_GIRL, IS_NAMED, IS_FULL = TRIP.isGirl, TRIP.isNamed == true, TRIP.isFull == true
-- The first POKéMON there: Hoenn's own, or Johto's in Kanto and in Johto.  `number` is how
-- the region counts its type; `trio` and `slot`, the steps to it on the screen.
local GRASS = {
  [KANTO] = { number = 0, trio = 1, slot = 0, species = 152 },
  [JOHTO] = { number = 0, trio = 0, slot = 0, species = 152, stolen = 0x3004 },
  [HOENN] = { number = 0, trio = 0, slot = 0, species = 277 },
}
local FIRE = {
  [KANTO] = { number = 2, trio = 1, slot = 1, species = 155 },
  [JOHTO] = { number = 1, trio = 0, slot = 1, species = 155, stolen = 0x3005 },
  [HOENN] = { number = 1, trio = 0, slot = 1, species = 280 },
}
-- In the third region Johto's is taken, and the lists are one shorter.
local THIRD = {
  [KANTO] = { number = 0, trio = 0, slot = 0, species = 1 },
  [HOENN] = { number = 0, trio = 0, slot = 0, species = 277 },
}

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

-- Whether, since `spoken` boxes, the captain told that the boat stops elsewhere.
local function wasWarned(spoken)
  for i = spoken + 1, #Play.said do
    if Play.said[i]:find("I'll leave you", 1, true) then return true end
  end
  return false
end

-- From beside the captain to `map`, in the region `to`.
local function sail(game, to, map, shot)
  local crossed, spoken = false, #Play.said
  Play.must(talkToCaptain(game, to.name, function()
    if M.Seagallop.isActive() and not crossed then
      crossed = true
      U.wait(60)
      if shot then d.shot(game, shot) end
    end
    return S.mapNow() == map and not M.Warp._busy
  end), "sails to " .. map)
  d.check(crossed, "with the crossing seen")
  d.check(wasWarned(spoken) == (map == to.landing), "a word before it only when it is not the pier: " .. map)
end

-- Told where the boat stops, the player stays.
local function changeOfMind(game, to)
  local map, spoken, isAsked = S.mapNow(), #Play.said, false
  S.talkTo(game, S.object(CAPTAIN))
  S.settle(game, { limit = 6000, choice = function()
    if not isAsked then
      isAsked = true
      return to.name
    end
    d.shot(game, "boat_warning_" .. to.name .. SHARD)
    return "no"
  end })
  d.check(wasWarned(spoken) and S.mapNow() == map and Play.said[#Play.said]:find("Take your time"),
    "told where the boat stops, the player can stay")
end

local function refusals(game, from, to)
  badges(from, 2)
  warp(game, unpack(from.pier))
  local map = S.mapNow()
  talkToCaptain(game, "yes")
  d.check(S.mapNow() == map and Play.wasSaid("three BADGES"), "with two badges the captain does not sail")
  badges(from, 3)
  for _, answer in ipairs({ "STAY", "b" }) do
    local before = #Play.said
    talkToCaptain(game, answer)
    d.check(S.mapNow() == map and Play.said[#Play.said]:find("Take your time") and #Play.said > before,
      "nor when the player stays: " .. answer)
  end
  changeOfMind(game, to)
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
  d.check(not gift.stolen or M.Space.store.flags[gift.stolen], "and took the one that beats it")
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
    d.check(Play.wasSaid("called LEVELS") == isOn and not Play.wasSaid("keep up"),
      "the badges make it stronger" .. (isOn and "" or ": not yet"))
    return
  end
  local now = scaling.option("levelScaling") .. " " .. scaling.option("wildScaling")
  local isRight = now == (isOn and "all on" or "off off")
  d.check(isRight and Play.wasSaid("keep up") == isOn, "LEVEL and WILD SCALING: " .. now)
end

local function welcome(game, to, gift)
  local before, isRaised = balls(), Play.wasSaid("called LEVELS") or Play.wasSaid("keep up")
  Play.must(Play.waitFor(M.Message.isOpen), "the professor speaks at once")
  d.check(M.Player.facing == "up" and isHere(PROFESSOR), "in front of the player")
  U.wait(90)
  d.shot(game, "boat_welcome_" .. to.name)
  levels(game, isRaised)
  takeGift(game, to, gift)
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
  sail(game, from, from.pier[1])
  d.check(isHere(CAPTAIN), "back at the pier")
  sail(game, to, to.landing)
  local spoken = #Play.said
  U.wait(120)
  d.check(not S.busy() and #Play.said - spoken <= 6, "the second landing has no welcome")
  Play.continue(game)
  d.check(isHere(CAPTAIN) and not isHere(PROFESSOR), "the captain is there after continuing")
end

local LITTLEROOT = "EM_LITTLEROOT_TOWN"
local HOUSES = { LITTLEROOT .. "_BRENDANS_HOUSE_", LITTLEROOT .. "_MAYS_HOUSE_" }

-- MOM does not stand at the door as when she waits with the RUNNING SHOES,
-- nor in a save where an older version had left her there.
local MOM_OUTSIDE, MOM_INSIDE = 4, 1
local function theDoorIsFree(game)
  d.check(not isHere(MOM_OUTSIDE), "MOM does not stand at the door")
  S.setFlag("FLAG_HIDE_LITTLEROOT_TOWN_MOM_OUTSIDE", false)
  Play.continue(game)
  d.check(not isHere(MOM_OUTSIDE), "nor when an old save goes on")
end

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
    theDoorIsFree(game)
    for i, house in ipairs(HOUSES) do
      Play.go(game, house .. "1F")
      d.check(isHere(MOM_INSIDE) == (i == (IS_GIRL and 2 or 1)), "MOM is in the player's house, not in the other")
      Play.go(game, house .. "2F")
      d.shot(game, "boat_" .. house .. "2F" .. SHARD)
      Play.go(game, house .. "1F")
      d.shot(game, "boat_" .. house .. "1F" .. SHARD)
      Play.go(game, LITTLEROOT)
    end
    Play.go(game, LITTLEROOT .. "_PROFESSOR_BIRCHS_LAB")
    d.shot(game, "boat_lab_" .. HOENN.name .. SHARD)
    Play.go(game, LITTLEROOT, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE102", "EM_PETALBURG_CITY")
  end,
  [JOHTO] = function(game)
    Play.go(game, "JO_PLAYERS_HOUSE_1F", "JO_PLAYERS_HOUSE_2F", "JO_PLAYERS_HOUSE_1F", "JO_NEW_BARK_TOWN",
      "JO_FRIENDS_HOUSE", "JO_NEW_BARK_TOWN", "JO_ELMS_LAB")
    Play.talkTo(game, 1)
    d.check(Play.wasSaid("It doesn't hatch"), "Elm has the EGG")
    d.shot(game, "boat_lab_" .. JOHTO.name .. SHARD)
    Play.go(game, "JO_NEW_BARK_TOWN")
  end,
}

local FALKNER = 0x3100
local function falkner()
  for _, person in ipairs(require("mods.adv_across_the_sea.src.PlaceVioletInsides")) do
    if person.id == "JO_VIOLET_GYM" then
      for number, row in ipairs(person.people) do
        if row[1] == "falkner" then return number end
      end
    end
  end
end

local function johtoBadge(game)
  Play.go(game, "JO_ROUTE_29", "JO_CHERRYGROVE_CITY", "JO_ROUTE_30", "JO_ROUTE_31", "JO_ROUTE_31_GATE",
    "JO_VIOLET_CITY", "JO_VIOLET_GYM")
  warp(game, "JO_VIOLET_GYM", 11, 5) -- walking there, the driver steps off the boards and falls
  Play.talkTo(game, falkner())
  Play.must(M.Space.store.flags[FALKNER], "FALKNER gives the ZEPHYR BADGE")
  d.shot(game, "badge_" .. S.mapNow())
  Play.go(game, "JO_VIOLET_CITY")
  Play.continue(game)
end

local BADGE = { [KANTO] = Play.kantoBadge, [HOENN] = Play.hoennBadge, [JOHTO] = johtoBadge }

local BOAT, TREE_FELL = 102, 0x3000 + 79
local AT_LANDING = {
  FR_PALLET_TOWN = { 9, 16 }, EM_ROUTE104 = { 16, 57 }, JO_NEW_BARK_TOWN = { 32, 17 },
}

-- Until the tree on Route 36 falls, nobody gets to Olivine City by land.
local function fellTree(game)
  warp(game, JOHTO.landing, unpack(AT_LANDING[JOHTO.landing]))
  d.check(isHere(CAPTAIN) and isHere(BOAT), "with the tree on Route 36 the way back stays")
  M.Space.store.flags[TREE_FELL] = true
end

-- With the pier open nobody waits where the first trip ended.
local function landingIsEmpty(game, to)
  warp(game, to.landing, unpack(AT_LANDING[to.landing]))
  d.check(not isHere(CAPTAIN) and not isHere(BOAT), "nobody waits on the landing any more")
  d.shot(game, "boat_gone_" .. to.name .. SHARD)
  Play.continue(game)
  d.check(not isHere(CAPTAIN) and not isHere(BOAT), "nor after continuing")
  warp(game, unpack(to.pier))
  d.check(isHere(CAPTAIN), "the captain is at the pier")
end

local function countBadges(region)
  local count = 0
  for i = 0, 7 do count = count + (M.Space.store.flags[region.flags + region.badge + i] and 1 or 0) end
  return count
end

local function piers(game, from, to)
  if to == JOHTO then fellTree(game) end
  d.check(countBadges(to) < 3, "fewer than three badges there: " .. countBadges(to))
  warp(game, unpack(to.pier))
  sail(game, from, from.pier[1])
  sail(game, to, to.pier[1])
  d.check(isHere(CAPTAIN), "from pier to pier, whatever badges there are")
  landingIsEmpty(game, to)
  Play.continue(game)
end

-- From Johto's landing, where nobody asks for badges.
local function goOn(game, there)
  sail(game, there, there.landing, "boat_crossing_third_" .. there.name)
  d.check(var({ vars = 0 }, 0x2FF21) ~= 2, "ATLAS knows the player from Johto's landing")
  welcome(game, there, THIRD[there])
  sail(game, JOHTO, JOHTO.landing)
end

local function journey(game)
  local from, to, third = unpack(TRIP)
  local starter = IS_GIRL and FIRE or GRASS
  begin(game, from)
  refusals(game, from, to)
  sail(game, to, to.landing, "boat_crossing_" .. to.name)
  welcome(game, to, starter[to])
  thereAndBack(game, from, to)
  if third then goOn(game, third) end
  OLD_PLACES[to](game)
  if not IS_GIRL then BADGE[to](game) end
  piers(game, from, to)
end

return function(game)
  if not HAS_JOHTO and (TRIP[1] == JOHTO or TRIP[2] == JOHTO) then os.exit(0) end
  Play.start(d)
  M.Warp, M.Runtime = require("src.core.game3.warp"), require("src.core.game3.runtime")
  M.Bag, M.Seagallop = require("src.core.game3.bag"), require("src.ui.game3.seagallop")
  local ok, why = xpcall(function() journey(game) end,
    function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, "boat_failed" .. SHARD) end
  d.finish()
end
