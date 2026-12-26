-- LEVELS BY BADGES in real battles: a Gym's LEADER and the wild Pokemon of
-- each region with badges of the other, every trainer of both with a League
-- won, and the page REGIONS of OPTIONS, which is kept in the save.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/levels.lua
--
-- With `../adv-challenge/adv_scaling` as one more argument that mod says the
-- levels, and with adv_difficulty its teams come on top of these.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal

local PAGE = "group.adv_across_the_sea"
local LEADERS = {
  hoenn = { trainer = "TRAINER_ROXANNE_1", map = "EM_RUSTBORO_CITY_GYM", at = { 5, 3 }, was = 15 },
  kanto = { trainer = "TRAINER_LEADER_BROCK", map = "FR_PEWTER_CITY_GYM", at = { 6, 6 }, was = 14 },
}
-- What they are with these badges, or with 9 for the League, of the other.
local LEVELS = { hoenn = { [3] = 29, [9] = 58 }, kanto = { [3] = 29, [9] = 57 } }
local GRASS = { hoenn = { "EM_ROUTE101", 10, 10 }, kanto = { "FR_ROUTE_1", 12, 20 } }
local OTHER = { hoenn = "kanto", kanto = "hoenn" }
local Trainers, Encounters, Pokemon
local hasScaling, hasDifficulty = false, false

local function region(id)
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == id then return row end
  end
end

-- `points` badges of a region alone, and its League with 9.
local function give(id, points)
  for _, name in ipairs({ "hoenn", "kanto" }) do
    local row, count = region(name), name == id and points or 0
    for number = 1, 8 do row.setBadge(number, number <= count) end
    Kit.setFlag(row.flag("FLAG_SYS_GAME_CLEAR"), count == 9)
  end
end

local function top(party)
  local best = 0
  for _, mon in ipairs(party) do best = math.max(best, mon.level) end
  return best
end

local function leaderTop(id) return top(Trainers.foeFromId(region(id).trainer(LEADERS[id].trainer)).party) end

local function begin()
  Trainers, Encounters = require("src.core.game3.scripting.trainers"), require("src.core.game3.encounters")
  Pokemon = require("src.core.game3.pokemon")
  hasScaling = Kit.game.mods.exports.adv_scaling ~= nil
  hasDifficulty = Kit.game.mods.exports.adv_difficulty ~= nil
  M.Party.giveMon(Kit.session(), 25, 60)
end

local function fight(id, points, name)
  Kit.U.wait(600)
  Kit.shot(name)
  local mon = M.Battle.getState().enemy.mon
  check(mon.hp > 0 and mon.maxHp > 0 and #mon.moves > 0, ("%s with %d: %s L%d, %d HP"):format(
    id, points, tostring(Pokemon.keyName(mon.species)), mon.level, mon.maxHp))
  return mon
end

local function leaveBattle()
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end)
  Kit.finish()
end

-- Talks to the LEADER as the player does.
local function meetLeader(id, points)
  local leader = LEADERS[id]
  give(OTHER[id], points)
  Kit.go(leader.map, leader.at[1], leader.at[2], "up")
  Kit.press("a", M.Battle.isActive, 300)
  if not check(M.Battle.isActive(), leader.trainer .. " fights") then return end
  fight(id, points, ("levels-%s-%d"):format(id, points))
  local best = top(M.Battle.getState().foeParty)
  if hasDifficulty then check(best >= LEVELS[id][points], "the best of the team: " .. best)
  else equal(best, LEVELS[id][points], "the best of the team") end
  leaveBattle()
end

local function meetWild(id, points)
  give(OTHER[id], points)
  Kit.go(unpack(GRASS[id]))
  local found = Encounters.rollSweetScent(GRASS[id][1], "land")
  local was, species = found.level, found.species
  M.Bridge.startWild(M.Runtime._mod, Kit.game, found, {})
  Kit.waitFor(M.Battle.isActive)
  local mon = fight(id .. "'s grass", points, ("levels-wild-%s-%d"):format(id, points))
  check(mon.level > was + 10 and mon.species == species, ("it was L%d"):format(was))
  leaveBattle()
end

local function builtTeams()
  for id, leader in pairs(LEADERS) do
    give(id, 9)
    equal(leaderTop(id), leader.was, leader.trainer .. " with badges of the region alone")
    for points, level in pairs(LEVELS[id]) do
      give(OTHER[id], points)
      equal(leaderTop(id), level, leader.trainer .. " with " .. points)
    end
  end
end

-- Every trainer of a region is built, and nobody goes down.
local function everyone(id)
  give(OTHER[id], 9)
  local own, count, wrong = region(id), 0, 0
  for number, trainer in pairs(Trainers.pack().trainers) do
    if own.ownTrainer(number) and #(trainer.party or {}) > 0 then
      count = count + 1
      for i, mon in ipairs(Trainers.foeFromId(number).party) do
        local first = trainer.party[i]
        local isRight = mon.level > first.level or first.level > 60
        if not isRight or not Pokemon.keyName(mon.species) or #(mon.moves or {}) > 4 then wrong = wrong + 1 end
      end
    end
  end
  check(count > 300 and wrong == 0, ("%d trainers of %s, %d wrong"):format(count, id, wrong))
end

local function openPage()
  require("src.ui.game3.screens").get("option", Kit.session()).show({ session = Kit.session(), game = Kit.game })
  Kit.U.wait(60)
  local menu = require("src.ui.game3.rse.option_menu")
  local function page() return menu._st.pages[#menu._st.pages] end
  local at
  for i, row in ipairs(page().rows) do if row.id == PAGE then at = i end end
  if not at then return false end
  Kit.waitFor(function()
    if page().index ~= at then Kit.tap(page().index < at and "down" or "up", 3) end
    return page().index == at
  end)
  Kit.tap("a", 20)
  return true
end

local function closePage()
  for _ = 1, 3 do Kit.tap("b", 20) end
  Kit.finish()
end

local function options()
  check(openPage(), "OPTIONS has the page REGIONS")
  Kit.shot("levels-page")
  Kit.tap("right", 20)
  Kit.shot("levels-page-original")
  closePage()
  give("kanto", 3)
  equal(leaderTop("hoenn"), 15, "ORIGINAL leaves them as they were")
  Kit.saveAndContinue()
  equal(leaderTop("hoenn"), 15, "and it is kept")
  openPage()
  Kit.tap("right", 20)
  closePage()
  equal(leaderTop("hoenn"), 29, "BY BADGES again")
end

local function scalingRules()
  give("kanto", 9)
  equal(leaderTop("hoenn"), 15, "with Advance Scaling the badges change nothing")
  local rows = require("src.ui.game3.option_rows").build({ game = Kit.game, options = Kit.session().options })
  for _, row in ipairs(rows) do check(row.id ~= "adv_across_the_sea.levels", "and OPTIONS has no LEVELS") end
end

return Kit.run("levels", {
  begin,
  function()
    if hasScaling then return scalingRules() end
    if not hasDifficulty then builtTeams() end
    everyone("hoenn")
    everyone("kanto")
    for _, id in ipairs({ "hoenn", "kanto" }) do
      meetWild(id, 3)
      meetLeader(id, 3)
    end
    if not hasDifficulty then options() end
  end,
})
