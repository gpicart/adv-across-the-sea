-- Meets the mapmaker, the rival of every region, everywhere he waits: the two
-- meetings of a region with their battles, and on the other side of the sea.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 tools/driver.sh adv_across_the_sea/tests/drivers/rival.lua
--
-- Copies 1 and 3 begin in Kanto, 2 and 4 in Hoenn; 1 and 2 win the battles,
-- 3 and 4 lose them, step on another cell, and are a girl.  The player's first
-- is grass in 1, fire in 2 and water in 3 and 4.  With Advance
-- Difficulty beside it (its folder after the driver's name) odd copies play on
-- HARD and even ones on ULTRA, where his team is bigger.  With VIA=johto the
-- odd ones begin in Johto, and the even ones sail there.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")
local Play = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/play.lua")
local Songs = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/songs.lua")
local M = Play.M

local SHARD = tonumber((os.getenv("SHARD") or "0/4"):match("^%d+")) + 1
local IS_LOSING = SHARD > 2
local RIVAL, LANDED, CAPTAIN = 111, 112, 101
local STAGE = 0x2FF20
local HORSEA, MAREEP, LOTAD = 116, 179, 295
local HOUNDOUR, EXEGGCUTE, BAGON, HERACROSS = 228, 102, 395, 214
local Johto = require("mods.adv_across_the_sea.src.Johto")
local LARVITAR, BALTOY, BELDUM, SKARMORY = 246, 318, 398, 227
local d = S.new("rival " .. SHARD, "/tmp")

-- `cells` are where the scene starts, `from` the row that the player walks from
-- (`fromX` the column, along the cell's own row);
-- `teams[n]` who he has when the region's variable of the player's first is `n`,
-- with his own first at the end: the one of the trio that loses to the player's.
local KANTO = {
  starter = 0x20000 + 0x4031, badge = 0x2000 + 0x820, pier = { "FR_VERMILION_CITY", 24, 25 },
  landing = "FR_PALLET_TOWN",
  { map = "FR_ROUTE_2", from = 74, cells = { { 9, 69 }, { 10, 69 } }, teams = {
    [0] = { normal = { HORSEA, 7 }, hard = { HORSEA, MAREEP, 7 } },
    [1] = { normal = { HOUNDOUR, 4 }, hard = { HOUNDOUR, EXEGGCUTE, 4 } },
  } },
  { map = "FR_ROUTE_4", from = 9, cells = { { 19, 6 }, { 19, 6 } }, teams = {
    [0] = { normal = { HORSEA, MAREEP, 7 }, hard = { HORSEA, LOTAD, MAREEP, 7 } },
    [1] = { normal = { HOUNDOUR, EXEGGCUTE, 4 }, hard = { HOUNDOUR, BAGON, EXEGGCUTE, 4 } },
  } },
}
local HOENN = {
  starter = 0x4023, badge = 0x867, pier = { "EM_SLATEPORT_CITY", 27, 40 }, landing = "EM_ROUTE104",
  { map = "EM_ROUTE104", fromX = 39, cells = { { 36, 61 }, { 36, 63 } }, teams = {
    [1] = { normal = { LARVITAR, 277 }, ultra = { LARVITAR, BALTOY, 277 } },
    [2] = { normal = { HOUNDOUR, 280 }, ultra = { HOUNDOUR, EXEGGCUTE, 280 } },
  } },
  { map = "EM_SLATEPORT_CITY", from = 8, cells = { { 16, 5 }, { 20, 5 } }, teams = {
    [1] = { normal = { LARVITAR, BALTOY, 278 }, ultra = { LARVITAR, BELDUM, SKARMORY, BALTOY, 278 } },
    [2] = { normal = { HOUNDOUR, EXEGGCUTE, 281 }, ultra = { HOUNDOUR, BAGON, HERACROSS, EXEGGCUTE, 281 } },
  } },
}

local JOHTO = {
  starter = Johto.vars + Johto.story.vars.STARTER, badge = Johto.flags + Johto.story.flags.ZEPHYR_BADGE,
  pier = { "JO_OLIVINE_CITY", 23, 24 }, landing = "JO_NEW_BARK_TOWN",
  { map = "JO_ROUTE_30", says = { "thicker pen", "In pencil" }, from = 20, cells = { { 4, 17 }, { 5, 17 } }, teams = {
    [0] = { normal = { HORSEA, 158 }, hard = { HORSEA, MAREEP, 158 } },
    [1] = { normal = { LARVITAR, 152 }, hard = { LARVITAR, BALTOY, 152 } },
  } },
  { map = "JO_ROUTE_34", says = { "little crown", "bad turn" }, from = 14, cells = { { 16, 10 }, { 14, 10 } }, teams = {
    [0] = { normal = { HORSEA, MAREEP, 158 }, hard = { HORSEA, LOTAD, MAREEP, 158 } },
    [1] = { normal = { LARVITAR, BALTOY, 153 }, hard = { LARVITAR, BELDUM, BALTOY, 153 } },
  } },
}

local FIRST = ({ 0, 1, 1, 2 })[SHARD] -- as the region counts them
local foes, level = {}, "normal"

local function stage() return M.Space.store.vars[STAGE] or 0 end
local function isHere(localId)
  local person = S.object(localId)
  return person ~= nil and person.visible and not person.hidden
end

local function begin(game, region)
  Play.must(Play.waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  game:_handleBootAction({ action = "new_game", name = "AAA", gender = IS_LOSING and 1 or 0 })
  Play.must(Play.waitFor(function() return S.session() and game.phase == "field" end), "a new game")
  U.wait(60)
  if IS_LOSING then S.giveMon("SPECIES_MAGIKARP", 2, { "MOVE_SPLASH" })
  else S.giveMon("SPECIES_BLASTOISE", 50, { "MOVE_SURF", "MOVE_BITE", "MOVE_ICE_BEAM", "MOVE_STRENGTH" }) end
  S.setFlag("FLAG_SYS_POKEMON_GET")
  S.setFlag("FLAG_SYS_POKEDEX_GET")
  M.Space.store.vars[region.starter] = FIRST
  local other = game.mods and game.mods.exports and game.mods.exports.adv_difficulty
  if other then
    level = SHARD % 2 == 1 and "hard" or "ultra"
    other.setOption("difficulty", level)
  end
end

local function warp(game, map, x, y)
  Play.waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, map, x, y, "down")
  U.wait(20)
  Play.must(Play.waitFor(function() return not M.Warp._busy and S.mapNow() == map end), "to " .. map)
  U.wait(90)
end

local function startOf(at, cell) return at.fromX or cell[1], at.from or cell[2] end

local function facesHim(localId)
  local him, me = S.object(localId), M.Player
  local dx, dy = him.cellX - me.cellX, him.cellY - me.cellY
  local side = dx == 1 and "right" or dx == -1 and "left" or dy == 1 and "down" or dy == -1 and "up"
  return math.abs(dx) + math.abs(dy) == 1 and me.facing == side
end

-- He comes over and speaks.
local function comesOver(game, localId, shot)
  Play.must(Play.waitFor(M.Message.isOpen, 900), "he comes and speaks")
  d.check(facesHim(localId), "beside the player, face to face")
  U.wait(90)
  d.check(Songs.isHeard(Songs.MEETING), "with his song")
  d.shot(game, shot)
end

local function checkTeam(want)
  local foe = foes[#foes]
  for i, species in ipairs(want) do
    local mon = foe.party[i]
    local got = mon and mon.species
    d.check(got == species, ("his number %d is %s: %s"):format(i, species, tostring(got)))
  end
  d.check(#foe.party == #want, "and no more")
end

local function meet(game, at, index)
  local name = ("rival_%s%d"):format(at.map, SHARD)
  local cell = at.cells[IS_LOSING and 2 or 1]
  warp(game, at.map, startOf(at, cell))
  d.check(isHere(RIVAL), "he waits on " .. at.map)
  local count = #foes
  S.goTo(game, cell)
  comesOver(game, RIVAL, name)
  local pictured
  Play.must(S.settle(game, { limit = 40000, until_ = function()
    if #foes > count and not pictured then
      pictured = true
      U.wait(330)
      d.check(Songs.isHeard(Songs.BATTLE), "his battle has its own song")
      d.shot(game, name .. "_battle")
    end
    return stage() == index and not S.busy()
  end }), "the battle, and the story goes on")
  d.check(#foes == count + 1 and foes[#foes].trainerName == "ATLAS", "one battle, with ATLAS")
  checkTeam(at.teams[FIRST][level])
  local mon = S.session().party[1]
  d.check(S.mapNow() == at.map and mon.hp == mon.maxHp, "on the same map and in health")
  d.check(Songs.hasHealed(), "with the music of a CENTER, and the one before it goes on")
  local says = at.says and at.says[IS_LOSING and 2 or 1]
  d.check(Play.wasSaid(says or IS_LOSING and (index == 1 and "upside down" or "finger away")
    or (index == 1 and "off the scale" or "capital")), "he says who won")
  d.check(not isHere(RIVAL), "and goes")
  d.check(Play.waitFor(Songs.isTheMaps), "and the map's song comes back")
  d.shot(game, name .. "_after")
  Play.continue(game)
  d.check(not isHere(RIVAL) and stage() == index, "also after continuing")
end

local function cross(game, from, to)
  for i = 0, 2 do M.Space.store.flags[from.badge + i] = true end
  warp(game, unpack(from.pier))
  S.talkTo(game, S.object(CAPTAIN))
  local name = to == KANTO and "KANTO" or to == HOENN and "HOENN" or "JOHTO"
  local function where(choice) return #(choice.options or {}) > 2 and name or "yes" end
  Play.must(S.settle(game, { limit = 6000, choice = where,
    until_ = function() return S.mapNow() == to.landing and not M.Warp._busy end }), "sails")
  Play.chooseTrio(game, 0, 0)
  local function no() return "no" end
  if to == KANTO then
    Play.must(S.settle(game, { limit = 6000, choice = no, until_ = M.Naming.isOpen }), "Oak asks for a name")
    Play.writeName(game, 2, 2)
  end
  d.check(isHere(LANDED), "he is on the other side already")
  local function hasSpoken() return Play.wasSaid(to == JOHTO and "slept on the boat" or "knew that boat") end
  Play.must(S.settle(game, { limit = 9000, choice = no, until_ = hasSpoken }), "after the professor he speaks")
  comesOver(game, LANDED, "rival_landing" .. SHARD)
  Play.must(S.settle(game, { limit = 6000, until_ = M.MapScreen.active }), "shows his map")
  U.wait(60)
  d.shot(game, "rival_map" .. SHARD)
  Play.must(S.settle(game, { limit = 6000, watch = Play.closeMap(game) }), "and leaves the player free")
  U.wait(30)
  d.shot(game, "rival_landed" .. SHARD)
  d.check(not isHere(LANDED) and stage() == 2, "he goes")
  d.check(Play.waitFor(Songs.isTheMaps), "and the map's song comes back")
  Play.continue(game)
  d.check(not isHere(LANDED), "and is not there after continuing")
end

local function journey(game)
  local from, to = KANTO, HOENN
  if SHARD % 2 == 0 then from, to = to, from end
  if os.getenv("VIA") == "johto" then
    if SHARD % 2 == 1 then from = JOHTO else to = JOHTO end
    if from == JOHTO then to = KANTO end
  end
  begin(game, from)
  for index, at in ipairs(from) do meet(game, at, index) end
  cross(game, from, to)
  warp(game, to[1].map, startOf(to[1], to[1].cells[1]))
  d.check(not isHere(RIVAL), "nobody waits for the first meeting any more")
end

return function(game)
  Play.start(d)
  M.Warp, M.Runtime = require("src.core.game3.warp"), require("src.core.game3.runtime")
  M.MapScreen = require("src.ui.game3.rse.region_map")
  Songs.listen()
  local start = M.Bridge.start
  function M.Bridge.start(mod, owner, foe, ...)
    foes[#foes + 1] = foe
    return start(mod, owner, foe, ...)
  end
  local ok, why = xpcall(function() journey(game) end,
    function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) d.shot(game, "rival_failed" .. SHARD) end
  d.finish()
end
