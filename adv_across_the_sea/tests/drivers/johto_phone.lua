-- Johto in the PHONE: every trainer is where the table says, and their words
-- fit; JOEY's number for beating him; the battle he wants, his hand up, and
-- his grown team; and who calls as the story goes on, with their pictures.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> [PART=table|joey|story|list] tools/driver.sh \
--     adv_across_the_sea/tests/drivers/johto_phone.lua
local JohtoKit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = JohtoKit.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ROAD, TOWN, BOX, CARD = "JO_ROUTE_30", "JO_NEW_BARK_TOWN", 208, 101 -- pixels, as rematches.lua says
local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE",
  "GLACIER_BADGE", "RISING_BADGE" }
local calls, trainers, joey, Sight, Font

local function call() return require("src.ui.game3.rse.pokenav.call_window").active() end

local function setup()
  calls = Kit.game.mods.exports.adv_across_the_sea.tests.calls
  trainers = calls.own.trainers.johto
  for _, person in ipairs(trainers.people) do
    if person.key == "joey" then joey = person end
  end
  Sight, Font = require("src.core.game3.trainer_sight"), require("src.ui.game3.frlg_font")
  JohtoKit.begin(TOWN, 10, 12)
end

local function setBadges(count)
  for number, name in ipairs(BADGES) do Kit.setFlag(JohtoKit.flagId(name), number <= count) end
end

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
    most = math.max(most, Font.measure((line:gsub("{PLAYER}", "WWWWWWW"))))
  end
  return most
end

local function fits()
  local voices, wide = require("mods.adv_across_the_sea.src.PhoneVoices"), {}
  for _, person in ipairs(trainers.people) do
    local voice = voices[person.voice]
    for _, words in ipairs({ person.says, voice.waits, voice.sees, voice.asks[1], voice.asks[2], voice.talks[1],
      voice.talks[2] }) do
      if widest(trainers:fill(words, person)) > BOX then wide[#wide + 1] = person.key .. ": " .. words end
    end
    check(Font.measure(person.place, { small = true }) <= CARD, person.place .. " fits in the card")
  end
  for _, row in ipairs(calls.list) do
    if row.region == "johto" and widest(row.words) > BOX then wide[#wide + 1] = row.id end
  end
  equal(table.concat(wide, "\n"), "", "every line fits in the box")
end

-- Each of the later teams can be read, and says what it is.
local function teams()
  local seeker, get = require("src.core.game3.vs_seeker"), require("src.core.game3.scripting.trainers").get
  local nameOf = require("src.core.game3.pokemon").name
  for _, count in ipairs({ 0, 2, 4, 6, 8 }) do
    setBadges(count)
    local lines = {}
    for _, person in ipairs(trainers.people) do
      local names, team = {}, get(seeker.rematchTrainerId(person.id))
      for _, mon in ipairs(team.party) do
        names[#names + 1] = nameOf(mon.species) .. " " .. mon.level
      end
      lines[#lines + 1] = person.key .. ": " .. table.concat(names, ", ")
    end
    print(("TEAMS %d\n%s"):format(count, table.concat(lines, "\n")))
  end
  setBadges(0)
end

local function person()
  for _, id in ipairs(M.Objects.listActive()) do
    local one = M.Objects.find(id)
    if one and Sight.getTrainerId(one) == joey.id then return one end
  end
end

local function battle(shot)
  Kit.press("a", M.Battle.isActive, 300)
  U.wait(300)
  Kit.shot(shot)
  local state = M.Battle.getState()
  M.Battle.abort("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  return state and state.trainerId
end

local function firstWin()
  check(not trainers:hasNumber(joey), "JOEY has not given his number")
  Kit.setFlag(JohtoKit.flagId("ROAD_BUSY"), false) -- MR. POKéMON's errand is done
  JohtoKit.meet(ROAD, "joey")
  equal(battle("johto-phone-1-battle"), joey.id, "the first battle with him")
  check(Kit.waitFor(function() return Kit.wasSaid("Give me your number") end, 900), "first he says so himself")
  Kit.press("a", function() return Kit.wasSaid("number is now") end, 80)
  check(Kit.wasSaid("number is now"), "his number is in the PHONE")
  U.wait(200)
  Kit.shot("johto-phone-2-number")
  Kit.finish()
end

-- `button`: the one that goes to a tab.
local function openPhone(button)
  local menu = require("src.ui.game3.start_menu")
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu.ENTRIES) do
    if entry.id == "phone" then menu.cursor = index end
  end
  Kit.tap("a", 20)
  check((M.Stack.top() or {}).id == "adv_phone", "the PHONE opens")
  Kit.tap(button, 10)
end

local function closePhone()
  Kit.tap("b", 20)
  Kit.tap("b", 20)
end

local function listen(name, shot)
  if not check(call(), "it rings: " .. name) then return end
  equal(call().name, name, "the tab says")
  Kit.waitFor(function() return call().phase == "talk" end, 900)
  U.wait(330)
  Kit.shot(shot)
  check(Kit.press("a", function() return not call() end, 200), "and it ends")
end

local function again()
  setBadges(2)
  function trainers:wantsBattle(one) return one == joey and not self:isReady(one) and self:hasStrongerTeam(one) end
  openPhone("right")
  Kit.shot("johto-phone-3-list")
  Kit.tap("a", 4)
  listen("JOEY", "johto-phone-4-asks")
  closePhone()
  trainers.wantsBattle = nil
  check(trainers:isReady(joey), "he waits for a battle")
  Kit.saveAndContinue()
  check(trainers:isReady(joey), "after CONTINUE too")
  Kit.go(TOWN, 10, 12)
  JohtoKit.meet(ROAD, "joey")
  local one = person()
  check(Kit.waitFor(function() return (one.raiseY or 0) ~= 0 end, 600), "he jumps to be seen")
  Kit.shot("johto-phone-5-hand")
  local team = require("src.core.game3.vs_seeker").rematchTrainerId(joey.id)
  equal(battle("johto-phone-6-again"), team, "with his second team")
  Kit.finish()
  check(not trainers:isReady(joey), "and he does not wait any more")
  JohtoKit.meet(ROAD, "joey")
  Kit.tap("a", 60)
  Kit.shot("johto-phone-7-talks")
  check(M.Message.isOpen() and not M.Battle.isActive(), "he only talks")
  Kit.finish()
end

-- As the story sets the flags of a row, and nothing before it is new.
local function ringing(row, index)
  setBadges(row.badges or 0)
  local story = require("mods.adv_across_the_sea.src.Johto").story
  for _, name in ipairs(row.flags or {}) do Kit.setFlag(JohtoKit.flagId(name), true) end
  for _, name in ipairs(row.without or {}) do Kit.setFlag(JohtoKit.flagId(name), false) end
  check(story.flags[(row.flags or row.without or { "OAK_LEFT" })[1]], "a flag of the story")
  calls.steps = calls.GAP - 2
  for number = 1, 10 do
    if call() then break end
    Kit.step(number % 2 == 1 and "left" or "right")
    U.wait(10)
  end
  equal(calls.own.save:get("calls", {})[row.id] ~= nil, true, row.id .. " rings")
  listen(row.name, ("johto-phone-story-%02d"):format(index))
  Kit.finish()
  for _, name in ipairs(row.without or {}) do Kit.setFlag(JohtoKit.flagId(name), true) end
end

local function story()
  local index = 0
  Kit.go(TOWN, 10, 12)
  for _, row in ipairs(calls.list) do
    local isElsewhere = row.sells or row.league -- in homecalls.lua and famecalls.lua
    if row.region == "johto" and calls:isThere(row) and not isElsewhere then
      index = index + 1
      ringing(row, index)
    end
  end
end

local function everybody()
  for _, one in ipairs(trainers.people) do Kit.setFlag(M.Flags.trainerFlagId(one.id)) end
  local roads, names = 0, {}
  for _, one in ipairs(trainers.people) do
    if not names[one.place] then roads, names[one.place] = roads + 1, true end
  end
  openPhone("left")
  for number = 1, roads do
    Kit.shot(("johto-phone-all-%02d"):format(number))
    Kit.tap("down", 4)
  end
  closePhone()
end

local PARTS = { table = { places, fits, teams }, joey = { firstWin, again }, story = { story }, list = { everybody } }
local part = os.getenv("PART")
local steps = { setup }
for _, name in ipairs(part and { part } or { "table", "joey", "story", "list" }) do
  for _, step in ipairs(PARTS[name]) do steps[#steps + 1] = step end
end
return Kit.run("johto_phone", steps)
