-- Silver after the LEAGUE: where he is each day (src/SilverWeek.lua), and
-- that the places have him there.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, SilverWeek = Kit.module("Johto"), Kit.module("SilverWeek")

local flags, vars, time = {}, {}, 0
local engine = {
  Space = {},
  Flags = {
    getFlag = function(_, _, id) return flags[id] == true end,
    getVar = function(_, _, id) return vars[id] or 0 end,
    setVar = function(_, _, id, value) vars[id] = value end,
  },
}
local week = SilverWeek.new(Johto, engine, function() return time end)
local handlers = week:handlers()
local function asked(name)
  handlers[name]()
  return vars[0x800D]
end
local function on(day) time = os.time({ year = 2026, month = 11, day = day, hour = 12 }) end -- the 1st is a Sunday
local function set(name) flags[Johto.flags + Johto.story.flags[name]] = true end

on(3)
t.equal(asked("whereSilver"), SilverWeek.AWAY, "nowhere before the LEAGUE")
set("CHAMPION")
for day = 1, 7 do
  on(day)
  t.equal(asked("whereSilver"), SilverWeek.ANSWER, "with his answer, any day: " .. day)
end
set("SILVER_ANSWERED")
for day, where in ipairs({ "AWAY", "LEAGUE", "DEN", "LEAGUE", "DEN", "AWAY", "AWAY" }) do
  on(day)
  t.equal(asked("whereSilver"), SilverWeek[where], "then by the day: " .. day)
end
on(2)
t.equal(asked("silverRests"), 0, "he waits on MONDAY")
handlers.silverFought()
t.equal(asked("silverRests"), 1, "once")
on(4)
t.equal(asked("silverRests"), 0, "and again on WEDNESDAY")

local hidden = {}
for _, place in ipairs(Johto.places) do
  for _, person in ipairs(place.people or {}) do
    if person[1] == "silver" then hidden[person.hidden or ""] = place.id end
  end
end
t.equal(hidden.SILVER_OFF_DEN, "JO_DRAGONS_DEN_B1F", "in the DRAGON'S DEN")
t.equal(hidden.SILVER_OFF_CENTER, "JO_LEAGUE_CENTER", "and by the ELITE FOUR's door")

t.finish()
