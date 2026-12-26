-- Everyone the player can be, from NEW GAME on: the choice, the professor's
-- speech, and every way they are seen in the three regions, with a picture of each.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=6 DRIVER_SPEED=3 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/characters.lua
--
-- Each copy plays one of them, most of them in a region that is not theirs.
local U = require("tests.drivers.util")
local S = require("tests.drivers.em_story_util")

local SHARD = tonumber((os.getenv("SHARD") or "0/6"):match("^%d+")) + 1
-- `region`: where they begin, by its place in the first screen, and `steps`
-- from who is pointed at first there.
local CAST = {
  { id = "red", region = 3, steps = -4, gender = 0, front = 89, back = 2 },
  { id = "leaf", region = 2, steps = -1, gender = 1, front = 90, back = 3 },
  { id = "ethan", region = 1, steps = 2, gender = 0, front = 30003, back = 30003 },
  { id = "lyra", region = 2, steps = 1, gender = 1, front = 30004, back = 30004 },
  { id = "brendan", region = 1, steps = 4, gender = 0, front = 71, back = 0 },
  { id = "may", region = 3, steps = 1, gender = 1, front = 72, back = 1 },
}
local HAS_JOHTO = require("mods.adv_across_the_sea.src.Johto").open
if not HAS_JOHTO then -- those who begin there do it in Kanto
  CAST[1].region, CAST[6].region = 2, 2
  CAST[2].region, CAST[2].steps = 1, 1
  CAST[4].region, CAST[4].steps = 1, 3
end
local HOENN = { map = "EM_OLDALE_TOWN", x = 10, y = 11 }
local KANTO = { map = "FR_PALLET_TOWN", x = 8, y = 16 }
local JOHTO = { map = "JO_NEW_BARK_TOWN", x = 30, y = 12 }
local POND = { map = "EM_PETALBURG_CITY", x = 5, y = 13 }
local who = CAST[SHARD]
local M = {}
local d = S.new("characters " .. (who and who.id or ""), os.getenv("SHOT_DIR") or "/tmp")

local function shot(game, name) d.shot(game, who.id .. "_" .. name) end

local function must(ok, what)
  if not d.check(ok, what) then error(what .. " (" .. tostring(S.mapNow()) .. ")", 0) end
end

local function load()
  io.stdout:setvbuf("line") -- all the copies tell as they go
  for name, path in pairs({
    Battle = "core.game3.battle", Boot = "ui.game3.boot", BootModules = "ui.game3.boot_modules",
    Bridge = "core.game3.battle_bridge", Card = "ui.game3.trainer_card", Field = "core.game3.field",
    Map = "core.game3.map", Naming = "ui.game3.naming", Player = "core.game3.player",
    Runtime = "core.game3.runtime", Sprites = "core.game3.ow_sprites", Warp = "core.game3.warp",
    CableCar = "ui.game3.rse.cable_car", Contest = "core.game3.rse.contest_util",
    Effects = "core.game3.field_effects_rse", HallOfFame = "ui.game3.hall_of_fame", Stack = "ui.game3.stack",
    TownMap = "ui.game3.rse.region_map",
    Oak = "ui.game3.new_game_scene", TrainerPic = "core.game3.trainer_pic",
  }) do M[name] = require("src." .. path) end
end

local function waitFor(test, frames)
  for _ = 1, frames or 2500 do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function writeName(game)
  U.wait(40)
  shot(game, "naming")
  U.tap(game, "a")
  U.wait(8)
  U.tap(game, "start")
  U.wait(20)
  U.tap(game, "a")
  waitFor(function() return not M.Naming.isOpen() end)
end

local function choose(game)
  U.wait(60)
  for _ = 2, who.region do U.tap(game, "right") U.wait(30) end
  U.tap(game, "a")
  U.wait(80)
  for _ = 1, math.abs(who.steps) do U.tap(game, who.steps < 0 and "left" or "right") U.wait(20) end
  shot(game, "choice")
  U.tap(game, "a")
end

-- Whether the professor asks what is already known.
local function asksGender(game)
  local scene = game.boot and game.boot.custom.newGame and game.boot.custom.newGame.telling
  return scene and (scene.genderMenu or scene.win and scene.win.menu and scene.win.menu.kind == "gender") and true
end

-- Whether the professor shows the player already.
local function isShown(game)
  local scene = game.boot and game.boot.custom.newGame and game.boot.custom.newGame.telling
  if not scene then return false end
  if who.region > 1 then return scene.main.func == "WaitForWhatsYourNameToPrint" end
  return scene.tasks[1] and scene.tasks[1].func == M.Oak.Task_OakSpeech_YourNameWhatIsIt
end

local function newGame(game)
  must(waitFor(function() return game.phase == "boot" and game.boot end), "the game starts")
  M.BootModules.startNewGame(M.Boot, game.boot)
  choose(game)
  local asked, shown = false, false
  for i = 1, 14000 do
    if game.phase == "field" then break end
    asked = asked or asksGender(game)
    if not shown and isShown(game) then
      shown = true
      U.wait(90)
      shot(game, "speech")
    end
    if M.Naming.isOpen() then writeName(game)
    elseif i % 20 == 0 then U.tap(game, "a") else coroutine.yield() end
  end
  must(game.phase == "field", "the professor's speech ends")
  d.check(not asked, "and does not ask whether they are a boy or a girl")
  d.check(S.session().gender == who.gender, "their gender is known")
end

local function known(game, when)
  d.check(game.mods.exports.adv_across_the_sea.character() == who.id, who.id .. " is who is played " .. when)
end

local function go(game, place)
  waitFor(function() return not M.Warp._busy end)
  M.Warp.request(M.Runtime._mod, game, place.map, place.x, place.y, "down")
  U.wait(20)
  must(waitFor(function() return not M.Warp._busy and M.Map.current == place.map end), "gets to " .. place.map)
  U.wait(60)
end

-- What each state changes, and how it ends.
local STATES = {
  { "walk", {} },
  { "mach", { biking = true, bikeType = "mach" } },
  { "acro", { biking = true, bikeType = "acro" } },
  { "surf", { surfing = true } },
  { "dive", { underwater = true } },
  { "water", { watering = true } },
  { "throw", { fieldMoveAnim = 24, fieldMoveTotal = 40 } },
  { "seeker", { fieldMoveAnim = 30, fieldMoveTotal = 60, fieldMoveKind = "vs_seeker" } },
  { "seekerbike", { fieldMoveAnim = 30, fieldMoveTotal = 60, fieldMoveKind = "vs_seeker_bike", biking = true } },
}

local function states(game, place, region)
  go(game, place)
  local drawn = {}
  for _, state in ipairs(STATES) do
    local before = {}
    for key, value in pairs(state[2]) do before[key], M.Player[key] = M.Player[key] or false, value end
    local number = M.Sprites.playerGraphicsId(game)
    local sheet = M.Sprites.getDraw(number)
    d.check(sheet and not drawn[number], ("%s in %s has a sheet of their own: %s"):format(state[1], region, number))
    drawn[number] = true
    shot(game, region .. "_" .. state[1])
    for key, value in pairs(before) do M.Player[key] = value end
    M.Player.fieldMoveAnim = 0
    U.wait(2)
  end
end

-- With no Pokemon yet, so that nothing bites.
local function fishing(game)
  M.Field.startFishing(1)
  U.wait(30)
  shot(game, "fishing")
  d.check(M.Field.isFishing(), "fishes")
  waitFor(function()
    U.tap(game, "b")
    return not M.Field.isFishing() and not M.Field.isLocked()
  end, 600)
end

local function battle(game)
  S.giveMon("SPECIES_PIKACHU", 40)
  local wrong = M.TrainerPic.back(who.gender) ~= M.TrainerPic.back(who.back)
  d.check(not wrong, "their own back")
  M.Bridge.startWild(M.Runtime._mod, game, { species = 16, level = 2 }, { fade = false })
  must(waitFor(function() return M.Battle.isActive() end), "a battle starts")
  U.wait(230)
  shot(game, "battle")
  must(S.settle(game, { limit = 40000 }) ~= false, "and ends")
  waitFor(function() return not M.Battle.isActive() end)
  U.wait(60)
end

local function card(game)
  M.Card.show({ session = S.session() })
  U.wait(60)
  shot(game, "card")
  waitFor(function()
    U.tap(game, "b")
    U.wait(8)
    return not M.Card.isOpen()
  end, 60)
end

-- By a pond of Hoenn, whose water shows whoever stands there.
local function reflection(game)
  go(game, POND)
  local colors = M.Effects.fc().palettes[M.Effects.reflectionPaletteTag(M.Sprites.playerGraphicsId(game), 0)]
  d.check(colors and colors[2][1] ~= colors[4][1], "has a reflection in the water, in colours")
  shot(game, "reflection")
end

local function closeWith(game, button, isOpen)
  must(waitFor(function()
    U.tap(game, button)
    U.wait(8)
    return not isOpen()
  end, 400), "closes")
  U.wait(30)
end

local function map(game, name)
  M.TownMap.show({ session = S.session() })
  U.wait(60)
  shot(game, "map_" .. name)
  closeWith(game, "b", function() return M.Stack.depth() > 0 end)
end

local function screens(game)
  map(game, "hoenn")
  go(game, KANTO)
  map(game, "kanto")
  M.HallOfFame.start({ session = S.session(), warp = false, dontSave = true })
  must(waitFor(function() return M.HallOfFame._phase == "exitwait" end, 4000), "enters the Hall of Fame")
  shot(game, "fame")
  closeWith(game, "a", function() return M.HallOfFame.open end)
  local contestant = M.Contest.contestantFromMon(S.session().party[1], S.session())
  d.check(M.Sprites.getDraw(contestant.trainerGfxId), "goes to a contest as " .. contestant.trainerGfxId)
end

local function cableCar(game)
  M.CableCar.open({ session = S.session(), female = who.gender == 1, goingDown = false, onDone = function() end })
  U.wait(200)
  shot(game, "cable")
  waitFor(function() return M.Stack.depth() == 0 end, 4000)
end

local function continue(game)
  must(game:saveGame() ~= false, "saves")
  game:_handleBootAction({ action = "continue" })
  U.wait(60)
  S.settle(game)
  known(game, "after continuing")
end

-- NEW GAME again, with this one's save there: everyone is themselves in it.
local function everyone(game)
  game:returnToTitle({ skipIntro = true })
  must(waitFor(function() return game.phase == "boot" and game.boot end), "goes back to the title")
  M.BootModules.startNewGame(M.Boot, game.boot)
  U.wait(60)
  U.tap(game, "a")
  U.wait(80)
  shot(game, "everyone")
  local seen, rows = {}, game.boot.custom.newGame.asking.cards
  for _, row in ipairs(rows) do
    local picture = row.picture()
    d.check(not seen[picture], row.name .. " has a picture of their own")
    seen[picture] = true
  end
end

return function(game)
  if not who then os.exit(0) end
  load()
  local ok, why = xpcall(function()
    newGame(game)
    known(game, "from the start")
    card(game)
    states(game, HOENN, "hoenn")
    states(game, KANTO, "kanto")
    fishing(game)
    battle(game)
    reflection(game)
    screens(game)
    cableCar(game)
    if HAS_JOHTO then
      go(game, JOHTO)
      shot(game, "johto")
    end
    continue(game)
    everyone(game)
  end, function(e) return type(e) == "string" and e:find("%(") and e or debug.traceback(e) end)
  if not ok then d.check(false, why) shot(game, "failed") end
  d.finish()
end
