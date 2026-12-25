-- LEVELS BY BADGES as a rule: what a region's levels are for who comes from
-- another one.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BadgeLevels = Kit.module("BadgeLevels")

local function raised(levels, points)
  local out = {}
  for i, level in ipairs(levels) do out[i] = BadgeLevels.raised(level, points) end
  return table.concat(out, " ")
end

-- The leaders' best and the League's: Hoenn's and Kanto's.
local HOENN = { 15, 19, 24, 29, 31, 33, 42, 46, 58 }
local KANTO = { 14, 21, 24, 29, 43, 43, 47, 50, 63 }
t.equal(raised(HOENN, 0), table.concat(HOENN, " "), "without badges from elsewhere, the game's own")
t.equal(raised({ 5 }, 3), "22", "the first trainers with three badges")
t.equal(raised(HOENN, 3), "29 32 36 40 41 43 50 53 62", "Hoenn with three of Kanto's")
t.equal(raised(HOENN, 9), "58 59 61 63 64 65 68 70 74", "and with its League won")
t.equal(raised(KANTO, 3), "29 34 36 40 50 50 53 56 65", "Kanto with three of Hoenn's")
t.equal(raised({ 2, 3, 5 }, 1), "9 10 12", "under level 5 a level is a level")

for points = 0, 20 do
  local before = 0
  for level = 1, 100 do
    local new = BadgeLevels.raised(level, points)
    t.check(new >= level and new <= 100 and new >= before, ("%d with %d: %d"):format(level, points, new))
    t.check(new >= BadgeLevels.raised(level, math.max(0, points - 1)), "a badge more is never less")
    before = new
  end
end
t.equal(BadgeLevels.raised(5, 30), BadgeLevels.raised(5, 9), "past the last row they stay")

local function region(id, badges, isWon)
  return { id = id, badges = function() return badges end, league = function() return isWon end }
end
local list = { region("kanto", 8, true), region("hoenn", 3, false), region("johto", 2, false) }
t.equal(BadgeLevels.points(list, "kanto"), 5, "the badges of the others add up")
t.equal(BadgeLevels.points(list, "hoenn"), 11, "and a League won is one more than its eight")

t.finish()
