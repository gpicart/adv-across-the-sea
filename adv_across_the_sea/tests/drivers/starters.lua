-- The first POKéMON of each region: every one of the nine, from the question
-- to the rival's first battle, in Professor Oak's laboratory, with Professor
-- Birch's bag and on Professor Elm's table.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 DRIVER_SPEED=3 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/starters.lua
--
-- The copies share out the thirty cases (twenty with Johto closed), each in a game started again: it
-- ends with 75 (tools/driver.sh) until its last one.  They start where the
-- first POKéMON is given: opening.lua walks there from NEW GAME.  FIRST=19
-- plays from that case on.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")

local HAS_JOHTO = require("mods.adv_across_the_sea.src.Johto").open
local AGAIN, CASES = 75, HAS_JOHTO and 30 or 20
local SHARD, SHARDS = (os.getenv("SHARD") or "0/1"):match("^(%d+)/(%d+)$")
local PROGRESS = ("%s/starters_%s_%s"):format(os.getenv("SHOT_DIR") or "/tmp", os.getenv("ADV_DRIVER_RUN"), SHARD)

-- Which case this start plays, and whether one failed before.
local function progress()
  local file = io.open(PROGRESS)
  if not file then return tonumber(SHARD) + tonumber(os.getenv("FIRST") or 0), false end
  local case, failed = file:read("*n", "*l", "*l")
  file:close()
  return case, failed == "failed"
end
local CASE, FAILED = progress()
local REGIONS = HAS_JOHTO and { "kanto", "hoenn", "johto" } or { "kanto", "hoenn" }
local HERE = REGIONS[CASE % #REGIONS + 1]
local TRIOS = {
  { id = "kanto", { 1, "BULBASAUR" }, { 4, "CHARMANDER" }, { 7, "SQUIRTLE" } },
  { id = "johto", { 152, "CHIKORITA" }, { 155, "CYNDAQUIL" }, { 158, "TOTODILE" } },
  { id = "hoenn", { 277, "TREECKO" }, { 280, "TORCHIC" }, { 283, "MUDKIP" } },
}
-- By the type of the player's, in the order above.
local RIVALS = ({ kanto = { 4, 7, 1 }, hoenn = { 280, 283, 277 }, johto = { 155, 158, 152 } })[HERE]
local LAB, BALLS = "FR_OAKS_LAB", { 5, 7, 6 }
local SCENE = 0x24055 -- of the laboratory
local BAG = { map = "EM_ROUTE101", x = 7, y = 15 }
local LONG = 7000
local M, said, foes = {}, {}, {}
local d = S.new("starters " .. HERE, os.getenv("SHOT_DIR") or "/tmp")

local function must(ok, what)
  if not d.check(ok, what) then error(what .. " (" .. tostring(S.mapNow()) .. ", " .. S.vmWhere() .. ")", 0) end
end

local function waitFor(test, frames)
  for _ = 1, frames or 3000 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function listen()
  io.stdout:setvbuf("line")
  for name, path in pairs({
    Bridge = "core.game3.battle_bridge", Message = "ui.game3.message", Runtime = "core.game3.runtime",
    Space = "core.game3.scripting.space", Stack = "ui.game3.stack", Starter = "ui.game3.rse.starter_choose",
    TextIR = "core.game3.scripting.text_ir", Warp = "core.game3.warp", Choice = "ui.game3.choice",
    Trainers = "core.game3.scripting.trainers", Battle = "core.game3.battle",
  }) do M[name] = require("src." .. path) end
  local show, start = M.Message.show, M.Bridge.start
  function M.Message.show(text, ...)
    said[#said + 1] = type(text) == "table" and M.TextIR.toAscii(text, {}) or tostring(text)
    return show(text, ...)
  end
  function M.Bridge.start(mod, game, foe, opts, ...)
    foes[#foes + 1] = foe
    return start(mod, game, foe, opts, ...)
  end
end

local function wasSaid(text)
  for _, line in ipairs(said) do
    if line:gsub("%s+", " "):find(text, 1, true) then return true end
  end
  return false
end

local function asking()
  local top = M.Stack.top()
  return top and top.id == "across_the_sea_trio"
end

local function newGame(game)
  game:_handleBootAction({ action = "new_game", name = "RED", gender = 0 })
  must(waitFor(function() return M.Runtime.getSession() and game.phase == "field" end), "a new game")
  U.wait(60)
  said, foes = {}, {}
end

local function go(game, map, x, y)
  waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, map, x, y, "up")
  U.wait(20)
  must(waitFor(function() return not M.Warp._busy and S.mapNow() == map end), "gets to " .. map)
end

-- Goes from the region's own trio, where it points at first, to `index`.
local function chooseTrio(game, index, from)
  must(S.settle(game, { limit = LONG, until_ = asking }), "asks for the region")
  U.wait(60)
  for _ = 1, math.abs(index - from) do U.tap(game, index > from and "right" or "left") U.wait(30) end
  d.shot(game, ("%s_%s"):format(HERE, TRIOS[index].id))
  U.tap(game, "a")
  must(waitFor(function() return not asking() end, 300), "and leaves with " .. TRIOS[index].id)
  d.check(game.mods.exports.adv_across_the_sea.trio(HERE) == TRIOS[index].id, "which other mods can know")
end

-- Takes it, gives it no name, and says yes to the rest.
local function noNickname()
  local asked = false
  return function()
    if not S.session().party[1] then return "yes" end
    if asked then return "yes" end
    asked = true
    return "no"
  end
end

-- Kanto ---------------------------------------------------------------------

local function toLab(game)
  M.Space.getStore().vars[SCENE] = 1
  go(game, LAB, 6, 12)
end

local function reaches(game, scene, choice)
  return S.settle(game, { limit = LONG, choice = choice, until_ = function()
    return M.Space.getStore().vars[SCENE] == scene and not S.busy()
  end })
end

local function kantoOne(game, trio, slot)
  local own, name = TRIOS[trio][slot][1], TRIOS[trio][slot][2]
  toLab(game)
  chooseTrio(game, trio, 1)
  must(reaches(game, 2), "Oak lets the player choose")
  if trio > 1 then d.check(wasSaid("come from " .. TRIOS[trio].id:upper()), "and says where they are from") end
  S.talkTo(game, S.object(BALLS[slot]))
  must(reaches(game, 3, noNickname()), "a ball is taken")
  must(S.session().party[1].species == own, name .. " is in it")
  d.check(wasSaid(name .. " is your choice"), "Oak calls it by its name")
  S.setLevel(S.session().party[1], 40)
  S.goTo(game, { 6, 8 }, { settle = { limit = LONG } })
  S.settle(game, { limit = LONG })
end

-- Oak asks again until a ball is taken, also after the game is closed.
local function kantoAgain(game)
  toLab(game)
  chooseTrio(game, 2, 1)
  must(reaches(game, 2), "Oak lets the player choose")
  must(game:saveGame() ~= false, "saves")
  game:_handleBootAction({ action = "continue" })
  U.wait(60)
  S.settle(game)
  d.check(game.mods.exports.adv_across_the_sea.trio(HERE) == "johto", "the save knows the trio")
  S.talkTo(game, S.object(4))
  chooseTrio(game, 3, 2)
  S.settle(game, { limit = LONG })
  S.talkTo(game, S.object(BALLS[1]))
  must(reaches(game, 3, noNickname()), "a ball is taken")
  d.check(S.session().party[1].species == 277, "from the trio chosen last")
end

-- Hoenn ---------------------------------------------------------------------

local function toBag(game)
  S.setVar("VAR_LITTLEROOT_INTRO_STATE", 7)
  S.setVar("VAR_ROUTE101_STATE", 2)
  S.setFlag("FLAG_HIDE_ROUTE_101_BIRCH_STARTERS_BAG", false)
  go(game, BAG.map, BAG.x, BAG.y)
  U.wait(60)
  S.face(game, "up")
  U.tap(game, "a")
end

local function atBag() return M.Starter.isOpen() and M.Starter.active().state == "input" end

local function hoennOne(game, trio, slot)
  local own, name = TRIOS[trio][slot][1], TRIOS[trio][slot][2]
  toBag(game)
  chooseTrio(game, trio, 3)
  must(waitFor(atBag, 600), "the bag opens")
  if slot == 1 then
    U.tap(game, "b")
    chooseTrio(game, trio, trio)
    must(waitFor(atBag, 600), "again after going back")
  end
  while M.Starter.active().selection ~= slot - 1 do
    U.tap(game, M.Starter.active().selection < slot - 1 and "right" or "left")
    U.wait(10)
  end
  U.wait(40)
  d.shot(game, "hoenn_bag_" .. name)
  waitFor(function()
    if not M.Battle.isActive() then U.tap(game, "a") U.wait(20) end
    return M.Battle.isActive()
  end, 200)
  must(S.session().party[1].species == own, name .. " is in it")
  must(S.settle(game, { limit = LONG, choice = noNickname(), until_ = function()
    return S.var("VAR_BIRCH_LAB_STATE") == 3 and not S.busy()
  end }), "Birch gives it")
  d.check(wasSaid(name), "and calls it by its name")
  S.setLevel(S.session().party[1], 40)
  go(game, "EM_ROUTE103", 10, 5)
  S.settle(game)
  S.talkTo(game, S.objectByScript("Route103_EventScript_Rival"))
  must(S.settle(game, { limit = LONG, until_ = function() return S.flag("FLAG_DEFEATED_RIVAL_ROUTE103") end }),
    "the rival is on Route 103")
end

-- The man in Petalburg's Pokemon Center explains the types with the player's own.
local function hoennTypes(game)
  local map, man = "EM_PETALBURG_CITY_POKEMON_CENTER_1F", nil
  hoennOne(game, 2, 2)
  go(game, map, 7, 7)
  for _, person in ipairs(M.Space.bundle.events[map].objects) do
    if person.scriptKey == "g3:08207a1c" then man = person.localId end
  end
  S.talkTo(game, S.object(man))
  S.settle(game, { limit = LONG })
  d.check(wasSaid("example, your CYNDAQUIL"), "with its own name: " .. said[#said])
end

-- Johto ---------------------------------------------------------------------

local ELMS_LAB, TABLE, CITY, GATE = "JO_ELMS_LAB", { 5, 6, 7 }, "JO_CHERRYGROVE_CITY", 42
local ELM = 1

local function story() return require("mods.adv_across_the_sea.src.JohtoStory") end
local function johtoVar(name) return M.Space.getStore().vars[0x30000 + story().vars[name]] or 0 end
local function isTaken(kind) return M.Space.getStore().flags[0x3000 + story().flags[kind .. "_TAKEN"]] == true end

local function elmIs(game, value, choice)
  return S.settle(game, { limit = LONG, choice = choice, until_ = function()
    return johtoVar("ELM") == value and not S.busy()
  end })
end

local function johtoTakes(game, trio, slot)
  local own, name = TRIOS[trio][slot][1], TRIOS[trio][slot][2]
  S.talkTo(game, S.object(TABLE[slot]))
  must(elmIs(game, 2, noNickname()), "a ball is taken")
  must(S.session().party[1].species == own, name .. " is in it")
  d.check(wasSaid("It's " .. name), "and Elm said so")
end

-- Silver is met on the way back; what he took was on the table only when the
-- three were Johto's.
local function johtoOne(game, trio, slot)
  go(game, ELMS_LAB, 6, 10)
  chooseTrio(game, trio, 2)
  must(elmIs(game, 1), "Elm lets the player choose")
  local from = trio == 2 and "My own three" or "from " .. TRIOS[trio].id:upper()
  d.check(wasSaid(from), "and says where they are from")
  johtoTakes(game, trio, slot)
  S.setLevel(S.session().party[1], 40)
  M.Space.getStore().vars[0x30000 + story().vars.ELM] = 3
  go(game, CITY, GATE - 1, 10)
  S.goTo(game, { GATE, 10 }, { settle = { limit = LONG } })
  must(elmIs(game, 4), "Silver goes away")
  local left = 0
  for _, kind in ipairs({ "GRASS", "FIRE", "WATER" }) do left = left + (isTaken(kind) and 0 or 1) end
  d.check(left == (trio == 2 and 1 or 2), "balls left on the table: " .. left)
end

-- Elm shows another three until one is taken, also after the game is closed.
local function johtoAgain(game)
  go(game, ELMS_LAB, 6, 10)
  chooseTrio(game, 3, 2)
  must(elmIs(game, 1), "Elm lets the player choose")
  must(game:saveGame() ~= false, "saves")
  game:_handleBootAction({ action = "continue" })
  U.wait(60)
  S.settle(game)
  d.check(game.mods.exports.adv_across_the_sea.trio(HERE) == "hoenn", "the save knows the trio")
  S.talkTo(game, S.object(ELM), { settle = { limit = LONG, choice = function() return "yes" end, until_ = asking } })
  chooseTrio(game, 1, 3)
  S.settle(game, { limit = LONG })
  johtoTakes(game, 1, 2)
end

local PLAY = {
  kanto = { one = kantoOne, last = kantoAgain }, hoenn = { one = hoennOne, last = hoennTypes },
  johto = { one = johtoOne, last = johtoAgain },
}

local function play(game)
  must(waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  newGame(game)
  local number = math.floor(CASE / #REGIONS)
  if number == 9 then return PLAY[HERE].last(game) end
  local trio, slot = math.floor(number / 3) + 1, number % 3 + 1
  PLAY[HERE].one(game, trio, slot)
  local foe = foes[#foes]
  d.check(foe and foe.party[1].species == RIVALS[slot], "the rival has " .. tostring(foe and foe.party[1].species))
end

-- The next case, or the end.
local function goOn(failed)
  local next = CASE + tonumber(SHARDS)
  if next >= CASES then
    os.remove(PROGRESS)
    os.exit(failed and 1 or 0)
  end
  local file = assert(io.open(PROGRESS, "w"))
  file:write(next, "\n", failed and "failed" or "ok", "\n")
  file:close()
  os.exit(AGAIN)
end

return function(game)
  listen()
  local ok, why = xpcall(function() play(game) end, function(e)
    return type(e) == "string" and e:find("%(") and e or debug.traceback(e)
  end)
  if not ok then d.check(false, ("case %d: %s"):format(CASE, why)) d.shot(game, HERE .. "_failed") end
  print(("[starters] case %d %s"):format(CASE, d.failures == 0 and "passed" or "FAILED"))
  goOn(FAILED or d.failures > 0)
end
