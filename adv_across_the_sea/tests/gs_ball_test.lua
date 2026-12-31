-- The GS BALL from hand to hand: when PROF. OAK has it, KURT's day, the shrine
-- and CELEBI's level, and the way CELEBI flies.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local GsBall, Visit = Kit.module("GsBall"), Kit.module("CelebiVisit")
local Story, JohtoStory = Kit.module("GsBallStory"), Kit.module("JohtoStory")

local vars, DAY = {}, 86400
local clock = os.time({ year = 2026, month = 12, day = 28, hour = 12 })
local engine = { Space = { store = {} }, Flags = {
  getVar = function(_, _, id) return vars[id] end, setVar = function(_, _, id, value) vars[id] = value end } }
local won, badges = { false, false, false }, { 8, 0, 0 }
local regions = {}
for i = 1, 3 do regions[i] = { league = function() return won[i] end, badges = function() return badges[i] end } end
local region = { vars = 1000, story = JohtoStory }
local ball = GsBall.new(region, engine, regions, function() return clock end)
local handlers = ball:handlers()
local STATE = 1000 + JohtoStory.vars.GS_BALL

t.check(not ball:isWaiting(), "nobody has it before a LEAGUE")
won[2] = true
t.check(ball:isWaiting(), "PROF. OAK has it after any of them")
vars[STATE] = GsBall.OAK_GAVE
t.check(not ball:isWaiting(), "and gives it once")
t.equal(ball:withKurt(), 1, "the player takes it to KURT")
vars[STATE] = GsBall.KURT_HAS
handlers.gsToday()
t.equal(ball:withKurt(), 2, "who works on it that day")
clock = clock + DAY
t.equal(ball:withKurt(), 3, "and gives it back the next one")
t.check(not ball:isRestless(), "until then the forest is quiet")
vars[STATE] = GsBall.KURT_GAVE
t.equal(ball:atShrine() .. " " .. ball:withKurt(), "1 0", "then it is for the shrine")
t.check(ball:isRestless() and not ball:isInShrine(), "which waits for it")
vars[STATE] = GsBall.IN_SHRINE
handlers.gsToday()
t.equal(ball:atShrine(), 3, "CELEBI comes once a day")
clock = clock + DAY
t.equal(ball:atShrine(), 2, "and again the next one")
vars[STATE] = GsBall.CAUGHT
t.equal(ball:atShrine(), 4, "until it is caught")
clock = clock + DAY
t.check(ball:atShrine() == 4 and not ball:isRestless() and ball:isInShrine(), "for good")

for _, one in ipairs({ { 8, 0, 0, 30 }, { 8, 4, 0, 40 }, { 8, 8, 1, 50 }, { 8, 8, 8, 60 } }) do
  badges = one
  t.equal(GsBall.LEVELS[ball:level()].level, one[4], one[1] + one[2] + one[3] .. " BADGES")
end

-- What is said, and that whoever loses the battle finds it all kept.
local function lines(steps, visit)
  for _, step in ipairs(steps) do
    if type(step) == "table" then visit(step) lines(step, visit) end
    for _, key in ipairs({ "yes", "no" }) do if type(step) == "table" and step[key] then lines(step[key], visit) end end
    for _, case in ipairs(type(step) == "table" and step.cases or {}) do lines(case, visit) end
  end
end
local wilds, kept = 0, false
local function look(step)
  if step[1] == "var" then kept = step[3] == GsBall.IN_SHRINE end
  if step[1] == "wild" then
    wilds = wilds + 1
    t.check(kept, "it is in the shrine before the battle")
  end
end
lines(Story.SHRINE, look)
t.equal(wilds, 2 * #GsBall.LEVELS, "a battle for each level, the first time and the others")

-- The flight.
local x, y = Visit.way(1)
t.check(math.abs(x - 208) < 1 and math.abs(y - 372) < 1, "it ends before the doors")
local _, high = Visit.way(0)
t.check(high < 250, "and comes from above")
local dark, part = Visit.moment("comes", 0)
t.check(dark == 0 and part == 0, "nothing at first")
dark, part = Visit.moment("comes", 9)
t.check(dark == 1 and part == 1, "it is there at last")
dark, part = Visit.moment("goes", 9)
t.check(dark == 0 and part == 0, "and gone, with the light back")
t.finish()
