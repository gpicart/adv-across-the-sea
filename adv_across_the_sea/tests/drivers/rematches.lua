-- The trainers of Kanto in the PHONE: every one is where the table says, and
-- their words fit; the number one gives when beaten; calling them; one who
-- calls, waits with a hand up, fights with a stronger team and then rests
-- until another day; one with no number, who comes back with the VS. SEEKER;
-- and the save.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/rematches.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local LAB = "VAR_MAP_SCENE_PALLET_TOWN_PROFESSOR_OAKS_LAB"
local ROUTE, MEGAN, MEGAN_AGAIN = "FR_ROUTE_8", 8130, 8648
local GLENN = 8172 -- he gives no number
local OPEN = { 0x2292, 0x2896, 0x2897 } -- the VS. SEEKER, CELADON and FUCHSIA CITY
local POKEDEX, POKEMON = 0x861, 0x860
local BOX, CARD, NAME = 208, 101, 72 -- pixels: a line of the call box, the card's small line and a road's name
local kanto, calls, trainers, Seeker, Trainers, Sight

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end
local function layer() return (M.Stack.top() or {}).id end

local function setup()
  local exports = Kit.game.mods.exports.adv_across_the_sea
  calls = exports.tests.calls
  if calls.own.radio then calls.own.radio.give() end -- nobody calls about it
  trainers = calls.own.trainers.kanto
  Seeker, Trainers = require("src.core.game3.vs_seeker"), require("src.core.game3.scripting.trainers")
  Sight = require("src.core.game3.trainer_sight")
  for _, row in ipairs(exports.regions()) do
    if row.id == "kanto" then kanto = row end
  end
  M.Party.giveMon(Kit.session(), 6, 60)
  Kit.setFlag(POKEDEX)
  Kit.setFlag(POKEMON)
  M.Space.store.vars[kanto.var(LAB)] = 6
end

-- By the maps of the game.
local function places()
  local wrong = {}
  for _, person in ipairs(trainers.people) do
    local found = false
    for _, object in ipairs((Kit.game.data.maps[person.map] or {}).objects or {}) do
      found = found or Sight.getTrainerId({ def = object, scriptKey = object.scriptKey }) == person.id
    end
    if not found then wrong[#wrong + 1] = person.key .. " " .. person.map end
  end
  equal(table.concat(wrong, ", "), "", "everyone is where the table says")
end

local function widest(words)
  local most = 0
  for line in (words:gsub("\\p", "\n") .. "\n"):gmatch("(.-)\n") do
    line = line:gsub("{PLAYER}", "WWWWWWW")
    most = math.max(most, require("src.ui.game3.frlg_font").measure(line))
  end
  return most
end

local function fits()
  local voices, wide = require("mods.adv_across_the_sea.src.PhoneVoices"), {}
  local function look(person, words)
    if widest(trainers:fill(words, person)) > BOX then wide[#wide + 1] = person.key .. ": " .. words end
  end
  for _, person in ipairs(trainers.people) do
    local voice = voices[person.voice]
    for _, words in ipairs({ person.says, voice.waits, voice.sees, voice.asks[1], voice.asks[2], voice.talks[1],
      voice.talks[2] }) do look(person, words) end
    local small = require("src.ui.game3.frlg_font").measure(person.place, { small = true })
    check(small <= CARD, person.place .. " fits in the card")
  end
  for _, row in ipairs(calls.list) do
    if widest(row.words) > BOX then wide[#wide + 1] = row.id end
  end
  equal(table.concat(wide, "\n"), "", "every line fits in the box")
end

local function trainer(id)
  for _, lid in ipairs(M.Objects.listActive()) do
    local person = M.Objects.find(lid)
    if person and Sight.getTrainerId(person) == id then return person end
  end
end

-- Beside a trainer of the route, looking at them.
local function stand(id)
  Kit.go(ROUTE, 40, 6)
  local her = trainer(id)
  for _, side in ipairs({ { 1, 0, "left" }, { 0, 1, "up" }, { -1, 0, "right" }, { 0, -1, "down" } }) do
    local x, y = her.cellX + side[1], her.cellY + side[2]
    if M.Collision.canEnter(Kit.game, x, y, {}) and not M.Objects.at(x, y) then
      Kit.go(ROUTE, x, y, side[3])
      return trainer(id)
    end
  end
end

local function win()
  Kit.press("a", function() return M.Battle.isActive() end)
  local state = M.Battle.getState()
  U.wait(200)
  M.Battle.abort("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  return state and state.trainerId
end

-- Nobody else on the route stops the player.
local function firstWin()
  for id = 8089, 8500 do
    if id ~= MEGAN then Kit.setFlag(M.Flags.trainerFlagId(id), id == 8172 or id == 8264) end
  end
  Kit.go("FR_ROUTE_1", 12, 20)
  Kit.finish()
  check(not trainers:hasNumber(trainers.byId[MEGAN]), "Megan has not given her number")
  for id = 8089, 8500 do Kit.setFlag(M.Flags.trainerFlagId(id), id ~= MEGAN) end
  stand(MEGAN)
  equal(win(), MEGAN, "the first battle with her")
  check(Kit.waitFor(function() return Kit.wasSaid("We should swap numbers") end, 900), "first she says so herself")
  check(not Kit.wasSaid("number is now"), "before the number is given")
  U.wait(240)
  Kit.shot("rematches-1-gives")
  Kit.press("a", function() return Kit.wasSaid("number is now") end, 20)
  U.wait(300)
  Kit.shot("rematches-1-number")
  check(Kit.wasSaid("MEGAN's number is now in the PHONE"), "and her number is in the PHONE")
  Kit.finish()
  check(trainers:hasNumber(trainers.byId[MEGAN]), "it is")
end

local function openPhone()
  local menu = require("src.ui.game3.start_menu")
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu.ENTRIES) do
    if entry.id == "phone" then menu.cursor = index end
  end
  Kit.tap("a", 20)
  return check(layer() == "adv_phone", "the PHONE opens")
end

local function listen(name, shot)
  if not check(call(), "it rings: " .. name) then return end
  equal(call().name, name, "the tab says")
  Kit.waitFor(function() return call().phase == "talk" end, 900)
  U.wait(330)
  Kit.shot(shot)
  check(Kit.press("a", function() return not call() end, 200), "and it ends")
end

local function phoneList()
  openPhone()
  Kit.tap("left", 10)
  Kit.shot("rematches-2-roads")
  Kit.tap("a", 10)
  Kit.shot("rematches-2-list")
  Kit.tap("a", 4)
  listen(trainers:contacts()[1].name, "rematches-3-talks")
  Kit.tap("b", 20)
  equal(layer(), "adv_phone", "B closes the road first")
  Kit.tap("b", 20)
  Kit.tap("b", 20)
end

-- Only Megan may call, and today she wants a battle.
local function sheCalls()
  for _, flag in ipairs(OPEN) do Kit.setFlag(flag) end
  local people = trainers.people
  trainers.people = { trainers.byId[MEGAN] }
  function trainers:wantsBattle(person) return self:hasStrongerTeam(person) end
  local random = calls.own.random
  function calls.own.random() return 1 end
  calls.list = {}
  Kit.go("FR_PALLET_TOWN", 12, 9)
  calls.steps = 898
  for number = 1, 14 do
    if call() then break end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  listen("MEGAN", "rematches-4-asks")
  Kit.finish()
  calls.own.random, trainers.people, trainers.wantsBattle = random, people, nil
  check(trainers:isReady(trainers.byId[MEGAN]), "she waits for a battle")
  Kit.saveAndContinue()
  check(trainers:isReady(trainers.byId[MEGAN]), "after CONTINUE too")
  openPhone()
  Kit.tap("right", 10)
  Kit.shot("rematches-5-ready")
  Kit.tap("a", 4)
  listen("MEGAN", "rematches-6-waits")
  Kit.tap("b", 20)
  Kit.tap("b", 20)
end

local function again()
  local her = stand(MEGAN)
  check(Seeker.isRaiseHand(her.movementType), "on her route she has a hand up")
  check(Kit.waitFor(function() return (her.raiseY or 0) ~= 0 end, 600), "and jumps to be seen")
  Kit.shot("rematches-7-hand")
  equal(win(), MEGAN_AGAIN, "she fights with her second team")
  Kit.finish()
  check(not Kit.wasSaid("number is now"), "the number is not given twice")
  check(not trainers:isReady(trainers.byId[MEGAN]), "she does not wait any more")
  check(not Seeker.isRaiseHand(trainer(MEGAN).movementType), "and her hand is down")
  check(not trainers:wantsBattle(trainers.byId[MEGAN]), "until another day")
  Kit.tap("a", 60)
  Kit.finish()
  check(not M.Battle.isActive(), "she only talks")
end

-- The VS. SEEKER finds three in ten asleep, so it may take more than one use.
local function seek(person)
  local session = Kit.session()
  for _ = 1, 8 do
    Seeker.setBattery(session, Seeker.MAX_CHARGE)
    local done = false
    Seeker.use(session, Kit.game, function() done = true end)
    Kit.waitFor(function() return done or Kit.wasSaid("not ready") end, 600)
    Kit.finish()
    if Seeker.getRematch(Seeker.state(session), person.localId) ~= 0 then return true end
  end
  return false
end

local function bySeeker()
  check(not trainers.byId[GLENN], "Glenn is not in the PHONE's list")
  Kit.setFlag(M.Flags.trainerFlagId(GLENN), false)
  stand(GLENN)
  equal(win(), GLENN, "the first battle with him")
  Kit.finish()
  U.wait(300)
  check(not Kit.wasSaid("GLENN's number is now"), "he gives no number")
  Kit.tap("a", 60)
  Kit.finish()
  check(not M.Battle.isActive(), "and then he only talks")
  check(seek(stand(GLENN)), "the VS. SEEKER finds him")
  Kit.shot("rematches-7-seeker")
  local team = Seeker.rematchTrainerId(GLENN)
  check(team ~= GLENN and team ~= 0, "with a stronger team")
  equal(win(), team, "and he fights with it")
  Kit.finish()
  Kit.go(ROUTE, 40, 6)
  Kit.finish()
end

-- Every road, with its picture, and the longest names.
local function everybody()
  local Font, roads, names = require("src.ui.game3.frlg_font"), 0, {}
  for _, person in ipairs(trainers.people) do Kit.setFlag(M.Flags.trainerFlagId(person.id)) end
  for _, person in ipairs(trainers.people) do
    if not names[person.place] then roads, names[person.place] = roads + 1, true end
    check(Font.measure(person.place, { small = true }) <= NAME, person.place .. " fits in a row")
  end
  openPhone()
  Kit.tap("right", 10)
  Kit.shot("rematches-8-battle")
  Kit.tap("right", 10)
  for number = 1, roads do
    if number % 3 == 0 then Kit.shot(("rematches-8-road-%02d"):format(number)) end
    Kit.tap("down", 4)
  end
  Kit.shot("rematches-8-road-01")
  Kit.tap("b", 20)
  Kit.tap("b", 20)
end

-- What it costs to open the PHONE with all of them.
local function cost()
  local from = os.clock()
  for _ = 1, 100 do trainers:contacts() end
  local each = (os.clock() - from) * 10
  check(each < 8, ("the list takes %.2f ms"):format(each))
  check(Trainers.get(MEGAN_AGAIN), "and the teams are there")
end

return Kit.run("rematches", { setup, places, fits, firstWin, phoneList, sheCalls, again, bySeeker, everybody, cost })
