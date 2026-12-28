-- The mapmaker's later story: the meetings that wait for the BADGES, and the
-- end of it, in the middle of the sea.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 tools/driver.sh adv_across_the_sea/tests/drivers/finale.lua
--
-- Copies 1 and 3 play Kanto's meetings and leave from its pier, 2 and 4
-- Hoenn's.  1 and 2 win every battle; 3 and 4 lose them, turn back once on the
-- deck, and have a full party when they win at last.  The player's first is
-- grass in 1, fire in 2 and water in 3 and 4.  With VIA=johto all of them play
-- Johto's, and 1 goes on with a map that was finished before it had JOHTO.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local Songs = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/songs.lua")
local M = Play.M

local SHARD = tonumber((os.getenv("SHARD") or "0/4"):match("^%d+")) + 1
local IS_LOSING = SHARD > 2
local RIVAL, PARTNER = 111, 113
local STATE, SCENE, GAVE = 0x2FF26, 0x2FF27, 0x2F29
local BABIES = { [0] = 116, 228, 246 } -- by the player's first in Kanto: grass, water, fire
local BABIES_HOENN = { [0] = 116, 246, 228 } -- grass, fire, water
local d = S.new("finale " .. SHARD, "/tmp")

local KANTO = {
  starter = 0x20000 + 0x4031, badge = 0x2000 + 0x820, won = 0x2000 + 0x82C, babies = BABIES,
  pier = { map = "FR_VERMILION_CITY", x = 36, y = 28 },
  { map = "FR_ROUTE_12", badges = 4, from = 3, cells = { { 11, 6 }, { 12, 6 } }, var = 0x2FF22, size = 5 },
  { map = "FR_ROUTE_23", badges = 8, from = 62, cells = { { 12, 59 }, { 13, 59 } }, var = 0x2FF24, size = 6 },
}
local HOENN = {
  starter = 0x4023, badge = 0x867, won = 0x864, babies = BABIES_HOENN,
  pier = { map = "EM_SLATEPORT_CITY", x = 34, y = 40 },
  { map = "EM_ROUTE119", badges = 5, from = 29, cells = { { 27, 27 }, { 28, 27 } }, var = 0x2FF23, size = 5 },
  { map = "EM_EVER_GRANDE_CITY", badges = 8, from = 46, cells = { { 18, 42 }, { 18, 42 } }, var = 0x2FF25, size = 6 },
}
local Johto = require("mods.adv_across_the_sea.src.Johto")
local JOHTO = {
  starter = Johto.vars + Johto.story.vars.STARTER, badge = Johto.flags + Johto.story.flags.ZEPHYR_BADGE,
  won = Johto.flags + Johto.story.flags.CHAMPION, babies = BABIES_HOENN,
  pier = { map = "JO_OLIVINE_CITY", x = 23, y = 24, talk = { 26, 25 } },
  { map = "JO_ROUTE_39", badges = 4, from = 33, cells = { { 12, 36 }, { 15, 36 } }, var = 0x2FF2A, size = 5 },
  { map = "JO_ROUTE_26", badges = 8, from = 23, cells = { { 14, 20 }, { 15, 20 } }, var = 0x2FF2B, size = 6 },
}
local Heist = require("mods.adv_across_the_sea.src.HeistStory")
local FINISHED = Johto.open and 3 or 2
local FIRST = ({ 0, 1, 1, 2 })[SHARD] -- as the region counts them
local LARVITAR = 246 -- the prize of who fights in the sand
local foes, sand = {}, false

local function var(id) return M.Space.store.vars[id] or 0 end
local function isHere(localId)
  local person = S.object(localId)
  return person ~= nil and person.visible and not person.hidden
end
local function isOn(map) return S.mapNow() == map and not M.Warp._busy end

local function strong()
  S.session().party = {}
  S.giveMon("SPECIES_BLASTOISE", 100, { "MOVE_SURF", "MOVE_EARTHQUAKE", "MOVE_ICE_BEAM", "MOVE_STRENGTH" })
  S.giveMon("SPECIES_MEWTWO", 100, { "MOVE_PSYCHIC", "MOVE_THUNDERBOLT", "MOVE_ICE_BEAM", "MOVE_FLAMETHROWER" })
  S.giveMon("SPECIES_GROUDON", 100, { "MOVE_EARTHQUAKE", "MOVE_ROCK_SLIDE", "MOVE_FIRE_BLAST", "MOVE_SLASH" })
end

local function begin(game, region)
  Play.must(Play.waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  game:_handleBootAction({ action = "new_game", name = "AAA", gender = IS_LOSING and 1 or 0 })
  Play.must(Play.waitFor(function() return S.session() and game.phase == "field" end), "a new game")
  U.wait(60)
  if IS_LOSING then S.giveMon("SPECIES_MAGIKARP", 2, { "MOVE_SPLASH" }) else strong() end
  S.setFlag("FLAG_SYS_POKEMON_GET")
  S.setFlag("FLAG_SYS_POKEDEX_GET")
  M.Space.store.vars[region.starter] = FIRST
end

local function warp(game, map, x, y)
  Play.waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, map, x, y, "down")
  U.wait(20)
  Play.must(Play.waitFor(function() return isOn(map) end), "to " .. map)
  U.wait(90)
end

local function facesHim(localId)
  local him, me = S.object(localId), M.Player
  local dx, dy = him.cellX - me.cellX, him.cellY - me.cellY
  local side = dx == 1 and "right" or dx == -1 and "left" or dy == 1 and "down" or dy == -1 and "up"
  return math.abs(dx) + math.abs(dy) == 1 and me.facing == side
end

local function speaks(game, localId, shot)
  Play.must(Play.waitFor(M.Message.isOpen, 1500), "he speaks")
  d.check(facesHim(localId), "beside the player, face to face")
  U.wait(150)
  d.check(Songs.isHeard(Songs.MEETING), "with his song")
  d.shot(game, shot)
end

local function checkFoe(size)
  local foe, levels = foes[#foes], {}
  for i, mon in ipairs(foe.party) do levels[i] = mon.species .. " L" .. mon.level end
  d.check(#foe.party == size, #foe.party .. " of them: " .. table.concat(levels, ", "))
end

-- Until `done`; a picture of the battle that comes before.
local function settle(game, done, shot, choice)
  local count, pictured = #foes, false
  return S.settle(game, { limit = 60000, choice = choice, until_ = function()
    if #foes > count and not pictured then
      pictured = true
      U.wait(330)
      local onDeck = S.mapNow() == "FR_SEA_DECK"
      d.check(Songs.isHeard(onDeck and Songs.FINAL or Songs.BATTLE), "his battle has its own song")
      if onDeck then d.check(true, "the last one on the deck") end
      if shot then d.shot(game, shot) end
    end
    return done()
  end })
end

local function meet(game, region, at)
  local name = "road_" .. at.map
  local cell = at.cells[IS_LOSING and 2 or 1]
  for i = 0, 7 do M.Space.store.flags[region.badge + i] = i < at.badges - 1 end
  warp(game, at.map, cell[1], at.from)
  d.check(not isHere(RIVAL), "not there without the BADGES")
  warp(game, region.pier.map, region.pier.x, region.pier.y)
  d.check(not isHere(PARTNER), "nor by the boat")
  M.Space.store.flags[region.badge + at.badges - 1] = true
  warp(game, at.map, cell[1], at.from)
  d.check(isHere(RIVAL) and var(at.var) == 1, "he waits on " .. at.map)
  local count = #foes
  S.goTo(game, cell)
  speaks(game, RIVAL, name .. SHARD)
  Play.must(settle(game, function() return var(at.var) == 2 and not S.busy() end, name .. SHARD .. "_battle"),
    "the battle, and he leaves")
  d.check(#foes == count + 1, "one battle")
  checkFoe(at.size)
  d.check(not isHere(RIVAL), "and he goes")
  d.check(Play.waitFor(Songs.isTheMaps), "and the map's song comes back")
  Play.continue(game)
  d.check(not isHere(RIVAL) and var(at.var) == 2, "also after continuing")
end

local function answers(...)
  local list, at = { ... }, 0
  return function()
    at = math.min(at + 1, #list)
    return list[at]
  end
end

local function sheetIsOpen() return M.Stack.has("across_the_sea_sheet") end

local function readSheet(game, shot)
  U.wait(130)
  d.shot(game, shot .. "_drawing")
  U.wait(200)
  d.shot(game, shot)
  U.tap(game, "a")
  Play.must(Play.waitFor(function() return not sheetIsOpen() end), "and is closed")
end

local function talk(game)
  local him = S.object(PARTNER)
  S.goTo(game, S.mapNow() == JOHTO.pier.map and JOHTO.pier.talk or { him.cellX - 1, him.cellY })
  S.talkTo(game, S.object(PARTNER))
end

local function sail(game, shot)
  talk(game)
  Play.must(Play.waitFor(M.Message.isOpen), "he speaks by the boat")
  U.wait(60)
  d.check(Songs.isHeard(Songs.MEETING), "his song by the boat too")
  d.shot(game, shot .. "_pier")
  Play.must(settle(game, function() return isOn("FR_SEA_DECK") end, nil, answers("yes")),
    "sails to the middle of the sea")
  speaks(game, PARTNER, shot .. "_deck")
end

-- Loses, does not want to go on, and comes back to the pier.
local function turnBack(game, region)
  sail(game, "finale_lost" .. SHARD)
  Play.must(settle(game, function() return isOn(region.pier.map) end, nil, answers("no")), "and goes back")
  d.check(Songs.hasHealed(), "after the music of a CENTER on the deck")
  settle(game, function() return not S.busy() end)
  d.check(var(STATE) == 0 and var(SCENE) == 0 and not M.Space.store.flags[GAVE], "with nothing yet")
  d.check(isHere(PARTNER), "where he still waits")
  d.check(Play.waitFor(Songs.isTheMaps), "with the map's song")
end

local function isPerfect(mon)
  for _, value in pairs(mon.ivs) do
    if value ~= 31 then return false end
  end
  return require("src.core.game3.pokemon").isShiny(mon)
end

-- The last one that went to the PC.
local function inPc(species)
  for _, box in pairs(S.session().storage.boxes) do
    for _, mon in pairs(box.mons or box) do
      if type(mon) == "table" and mon.species == species then return mon end
    end
  end
end

local function win(game, region)
  sail(game, "finale" .. SHARD)
  Play.must(settle(game, sheetIsOpen, "finale" .. SHARD .. "_battle", answers("yes")), "wins, and the map opens")
  checkFoe(6)
  if region.babies[FIRST] == LARVITAR then d.check(sand, "TYRANITAR brings the sand") end
  readSheet(game, "finale" .. SHARD .. "_map")
  local count = #S.session().party
  Play.must(settle(game, function() return isOn(region.pier.map) end, nil, answers("no")), "the prize, and back")
  settle(game, function() return not S.busy() end)
  d.check(var(STATE) == FINISHED and M.Space.store.flags[GAVE], "it is written")
  d.check(not Johto.open or var(Heist.STATE) == Heist.READY, "and somebody waits for the map")
  d.check(Play.waitFor(Songs.isTheMaps), "the map's song on the pier")
  local party = S.session().party
  d.check(require("src.core.game3.bag").has(S.session().bag, 950, 1), "the map is in the BAG")
  if count == 6 then d.check(Play.wasSaid("went to the PC"), "the prize is in the PC") end
  local baby = count == 6 and inPc(region.babies[FIRST]) or party[count + 1]
  d.check(baby and baby.species == region.babies[FIRST], "the prize: " .. tostring(baby and baby.species))
  d.check(baby and isPerfect(baby), "is shiny and has the best IVs")
end

local function rematch(game)
  local count = #foes
  talk(game)
  Play.must(settle(game, function() return #foes > count and not S.busy() end, nil, answers("yes")), "a rematch")
  talk(game)
  Play.must(settle(game, function() return Play.wasSaid("need a rest") and not S.busy() end), "and then he rests")
  d.check(#foes == count + 1, "one a visit")
  d.check(Play.waitFor(Songs.isTheMaps), "and the map's song comes back")
end

-- Who finished the map of two regions plays on in Johto.
local function mapGrows(game, region)
  M.Space.store.vars[STATE], M.Space.store.flags[JOHTO.won] = 2, false
  M.Space.store.vars[Heist.STATE] = 0
  warp(game, region[1].map, region[1].cells[1][1], region[1].from)
  warp(game, region.pier.map, region.pier.x, region.pier.y)
  d.check(var(Heist.STATE) == 0, "nobody wants it yet")
  d.check(isHere(PARTNER), "still by the boat, though JOHTO's LEAGUE is not won")
  M.Space.store.flags[JOHTO.won] = true
  talk(game)
  Play.must(settle(game, sheetIsOpen), "he adds JOHTO to the map")
  readSheet(game, "finale" .. SHARD .. "_grown")
  Play.must(settle(game, function() return not S.busy() end), "and says so")
  d.check(var(STATE) == 3 and Play.wasSaid("legends of JOHTO"), "it is written, too")
  d.check(var(Heist.STATE) == Heist.READY, "and now somebody waits for the map")
end

local function othersOf(region)
  local out = {}
  for _, one in ipairs({ KANTO, HOENN, Johto.open and JOHTO or nil }) do
    if one ~= region then out[#out + 1] = one end
  end
  return out
end

local function journey(game)
  local region = SHARD % 2 == 0 and HOENN or KANTO
  if os.getenv("VIA") == "johto" then region = JOHTO end
  begin(game, region)
  for _, at in ipairs(region) do meet(game, region, at) end
  M.Space.store.flags[region.won] = true
  warp(game, region.pier.map, region.pier.x, region.pier.y)
  d.check(not isHere(PARTNER), "not by the boat with one LEAGUE")
  local others = othersOf(region)
  for i, other in ipairs(others) do
    M.Space.store.flags[other.won] = true
    warp(game, region[1].map, region[1].cells[1][1], region[1].from)
    warp(game, region.pier.map, region.pier.x, region.pier.y)
    d.check(isHere(PARTNER) == (i == #others), i + 1 .. " LEAGUES of " .. #others + 1)
  end
  if IS_LOSING then
    turnBack(game, region)
    strong()
    for _ = 1, 3 do S.giveMon("SPECIES_MAGIKARP", 2, { "MOVE_SPLASH" }) end
  end
  win(game, region)
  rematch(game)
  if region == JOHTO and SHARD == 1 then mapGrows(game, region) end
end

return function(game)
  Play.start(d)
  M.Warp, M.Runtime = require("src.core.game3.warp"), require("src.core.game3.runtime")
  Songs.listen()
  local start = M.Bridge.start
  function M.Bridge.start(mod, owner, foe, ...)
    foes[#foes + 1] = foe
    return start(mod, owner, foe, ...)
  end
  local ai = require("src.core.game3.battle.ai")
  local choose = ai.chooseAction
  function ai.chooseAction(battle, ...)
    sand = sand or battle.weather == "SAND"
    return choose(battle, ...)
  end
  local ok, why = xpcall(function() journey(game) end,
    function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, "finale_failed" .. SHARD) end
  d.finish()
end
