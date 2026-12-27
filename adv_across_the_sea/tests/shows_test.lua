-- The shows of the RADIO TOWER that give prizes, without the game: the days
-- they go by, the LUCKY NUMBER and BUENA's PASSWORD.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RadioDays, LuckyNumber = Kit.module("RadioDays"), Kit.module("LuckyNumber")
local BuenaShow, Johto = Kit.module("BuenaShow"), Kit.module("Johto")
local OwnScripts, OwnCalendar = Kit.module("OwnScripts"), Kit.module("OwnCalendar")
local _, emerald = Kit.constants()

-- The days.
local date, hour = { year = 2026, month = 12, day = 24, hour = 23 }, 23
local days = RadioDays.new(function() return os.time(date) end, function() return hour end)
local function on(day, at) date.day, date.hour, hour = day, at, at end
local thursday = days:week()
on(25, 0)
t.equal(days:week() - thursday, 1, "a new week on Friday")
on(31, 23)
t.equal(days:week() - thursday, 1, "until Thursday")
on(27, 17)
local before = days:show()
on(27, 18)
t.equal(days:show() - before, 1, "a new show at 18")
on(28, 17)
t.equal(days:show() - before, 1, "good until 18 of the next day")
local seen, count = {}, 0
for week = 1, 500 do
  local value = RadioDays.mix(week, 13)
  if value % 1 ~= 0 or value < 0 or value > 0xFFFF then t.check(false, "out of range: " .. value) end
  if not seen[value % 10] then seen[value % 10], count = true, count + 1 end
end
t.equal(count, 10, "it ends in any digit")

-- A save, and what the engine gives.
local vars, flags, session = {}, {}, { trainerId = 1234, party = {}, bag = {} }
local boxes, lists = {}, {}
for number = 1, 14 do boxes[number] = { mons = {} } end
local engine = {
  Flags = { getVar = function(_, _, id) return vars[id] or 0 end, getFlag = function(_, _, id) return flags[id] end,
    setVar = function(_, _, id, value) vars[id] = value end },
  Space = {}, Runtime = { getSession = function() return session end }, Multichoice = { LISTS = lists },
  Storage = { TOTAL_BOXES_COUNT = 14, ensure = function() return { boxes = boxes } end },
  Pokemon = { isEgg = function(mon) return mon.isEgg end, displayName = function(mon) return mon.name end },
  Bag = { has = function(bag, id) return bag[id] == true end },
  Lottery = { matchingDigits = function(number, id)
    local same = 0
    while same < 5 and math.floor(number / 10 ^ same) % 10 == math.floor(id / 10 ^ same) % 10 do same = same + 1 end
    return same
  end },
}
local ctx = { stringVars = {} }
local function call(show, name, argument, result)
  vars[OwnScripts.ARGUMENT], vars[OwnCalendar.RESULT] = argument, result
  show:handlers()[name](ctx)
  return vars[OwnCalendar.RESULT]
end

-- The LUCKY NUMBER.
local lucky = LuckyNumber.new(Johto, engine, days)
local number = lucky:number()
local function mon(name, same, more)
  local out = { species = 1, name = name, otId = (number + (same < 5 and 10 ^ same or 0)) % 0x10000 }
  for key, value in pairs(more or {}) do out[key] = value end
  return out
end
t.equal(call(lucky, "luckyOpen") .. " " .. ctx.stringVars[1], ("1 %05d"):format(number), "this week's")
t.equal(call(lucky, "luckyLook"), 0, "nobody at all")
session.party = { mon("AIPOM", 1) }
boxes[9].mons[30] = mon("NATU", 3)
boxes[2].mons[4] = mon("EGG", 5, { isEgg = true })
t.equal(call(lucky, "luckyLook") .. table.concat(ctx.stringVars, ","), "3NATU,in a BOX", "the best, and no EGG")
session.party[2] = mon("MEW", 5)
t.equal(call(lucky, "luckyLook") .. table.concat(ctx.stringVars, ","), "5MEW,in your team", "the five")
call(lucky, "luckyDone")
t.equal(call(lucky, "luckyOpen"), 0, "once a week")
date.month, date.year = 1, 2027
on(1, 9)
t.equal(call(lucky, "luckyOpen"), 1, "and again on Friday")

-- BUENA.
local buena = BuenaShow.new(Johto, engine, days, 976)
for _, row in ipairs(BuenaShow.WORDS) do t.equal(#row, 4, "three words: " .. row[1]) end
t.check(not buena:hasCard(), "no BLUE CARD yet")
session.bag[976] = true
t.check(buena:hasCard(), "and then there is")
local function right()
  local word = buena:password()
  call(buena, "buenaWords")
  local labels = lists[buena.list].labels
  t.equal(#labels, 4, "three to choose from, and one to leave")
  for line, label in ipairs(labels) do if label == word then return line - 1 end end
end
t.equal(call(buena, "buenaOpen"), BuenaShow.OPEN, "she asks")
t.equal(call(buena, "buenaTold", nil, 127), BuenaShow.LEFT, "who goes back has not told")
t.equal(call(buena, "buenaTold", nil, right()), BuenaShow.RIGHT, "the right one")
t.equal(call(buena, "buenaOpen") .. ctx.stringVars[1], "01", "one a day, and it is a point")
on(1, 18)
t.equal(call(buena, "buenaOpen"), BuenaShow.OPEN, "at 18 there is another")
t.equal(call(buena, "buenaTold", nil, (right() + 1) % 3), BuenaShow.WRONG, "a wrong one")
t.equal(call(buena, "buenaOpen") .. buena:points(), "01", "ends the day, too")
vars[Johto.vars + Johto.story.vars.BUENA_POINTS] = 29
on(2, 18)
t.equal(call(buena, "buenaTold", nil, right()), BuenaShow.LAST_POINT, "the last point of the card")
on(3, 18)
t.equal(call(buena, "buenaOpen"), BuenaShow.CARD_FULL, "there is no room for more")
t.equal(call(buena, "buenaCan", 5) .. call(buena, "buenaCan", 31), "10", "what can be paid")
call(buena, "buenaPay", 5)
t.equal(buena:points() .. ctx.stringVars[1], "2525", "and is")
flags[Johto.flags + Johto.story.flags.BUENA_NUMBER] = true
t.check(buena:isFriend(), "her number")
for name, rows in pairs(BuenaShow.LISTS) do
  call(buena, name)
  t.equal(#lists[buena.list].labels, #rows + 1, "the lines of " .. name)
  for _, row in ipairs(rows) do
    t.check(row.list and BuenaShow.LISTS[row.list] or emerald.items.byName[row.item], row.name .. " is something")
  end
end

t.finish()
