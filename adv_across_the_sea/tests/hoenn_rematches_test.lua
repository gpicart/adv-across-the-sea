-- When the trainers of Hoenn want to fight again, on the engine's own rules:
-- by the badges, by their next team, on the road, in a call and when talked to.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants()
local HoennRematches = Kit.module("HoennRematches")
local Rematch = require("src.core.game3.rse.rematch")

local EASY, HARD, SPECIAL = 0, 1, 64
local ACES = { 15, 19, 24, 29, 31, 33 }
-- By trainer: the best level of their team.
local LEVELS = { [10] = 11, [11] = 22, [12] = 25, [13] = 28, [14] = 31, [20] = 9, [21] = 30, [22] = 33 }
local ROWS = { [EASY] = { 10, 11, 12, 13, 14 }, [HARD] = { 20, 21, 22, 22, 22 }, [SPECIAL] = { 30, 31, 31, 31, 31 } }
local badges, beaten, ready, asked = 0, {}, {}, nil
local own = { flags = Rematch.BADGE_FLAGS }

Rematch.trainerIds = function(number) return ROWS[number] end
Rematch.count = function() return SPECIAL + 1 end
Rematch.table = function()
  return setmetatable({}, { __index = function(_, number) return { trainers = ROWS[number] or { 0 } } end })
end
Rematch.hasTrainerBeenFought = function(_, id) return beaten[id] == true end
Rematch.flag = function() return true end
Rematch.get = function(_, number) return ready[number] or 0 end

local engine = {
  Rematch = Rematch,
  Runtime = { getSession = function() return {} end },
  Trainers = { get = function(id) return { party = { { level = 2 }, { level = LEVELS[id] } } } end },
  MatchCall = { shouldTrainerRequestBattle = function(_, number)
    asked = Rematch.BADGE_FLAGS
    if number == HARD and badges == 4 then error("a fault") end
    return true
  end },
}
HoennRematches.new(engine, function() return badges end, function() return ACES[badges + 1] end):install()
local session = {}
local function onTheRoad(number) return not Rematch.isForbidden(session, number) end
local function calls(number) return engine.MatchCall.shouldTrainerRequestBattle(session, number) end

beaten[10], beaten[20] = true, true
t.check(Rematch.hasAtLeastFiveBadges(session), "the steps count from the start")
for count = 0, 1 do
  badges, asked = count, nil
  t.check(not onTheRoad(EASY) and not calls(EASY) and not asked, count .. " badges: nobody asks")
end
badges = 2
t.check(onTheRoad(EASY), "two badges: a team below WATTSON's best")
t.check(calls(EASY), "and in a call")
t.equal(#asked, 5, "which counts five badges")
t.equal(Rematch.BADGE_FLAGS, own.flags, "only while it asks")
t.check(not onTheRoad(HARD) and not calls(HARD), "not one above it")

beaten[11] = true
t.check(not onTheRoad(EASY), "their third team waits for another badge")
badges = 3
t.check(onTheRoad(EASY), "and comes with it")

beaten[12] = true
badges = 2
t.check(not Rematch.shouldTryRematchBattle(session, 10), "who lost twice does not fight above it when talked to")
badges = 3
t.check(Rematch.shouldTryRematchBattle(session, 10), "but does once it is time")
t.check(not Rematch.shouldTryRematchBattle(session, 20), "and who does not ask never fights")
ready[HARD] = 1
t.check(not Rematch.shouldTryRematchBattle(session, 20), "nor above the next LEADER")
badges = 4
t.check(Rematch.shouldTryRematchBattle(session, 20), "who asked fights")
t.check(not Rematch.shouldTryRematchBattle(session, 99), "a trainer who is not on the list never does")

t.check(not pcall(calls, HARD), "a fault in the call is told")
t.equal(Rematch.BADGE_FLAGS, own.flags, "and the badges are back")

badges, beaten[21] = 5, true
t.check(onTheRoad(HARD) and calls(HARD), "with the fifth badge anybody asks, as in Emerald")
t.equal(asked, own.flags, "with the game's own badges")

badges = 0
t.check(onTheRoad(SPECIAL), "WALLY has the game's own rule")

t.finish()
