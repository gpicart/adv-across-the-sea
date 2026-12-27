-- Kanto's RADIO without the game: a program that asks something, the WARDEN
-- with and without his GOLD TEETH, BILL's three names with their prizes, and
-- what LILY tells by the BADGES.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RadioDial, Johto = Kit.module("RadioDial"), Kit.module("Johto")
local rounds
local dial = RadioDial.new({ hour = function() return 5 end, count = string.len, pages = function(sentences)
  local out = {}
  for i, words in ipairs(sentences) do out[i] = { words } end
  return out
end })

-- What it asks.
local answered
dial:open("quiz", { { at = 1, programs = { { name = "quiz", picture = function() return answered end,
  round = function() return { "listen" } end,
  ask = function()
    if answered then return end
    return { names = { "A", "B", "C" }, cry = function() rounds = "cry" end, answer = function(choice)
      answered = choice
      return { "it was B" }
    end }
  end } } } })
t.check(not dial:choose(1), "nothing to choose yet")
dial:hurry()
dial:hurry()
t.check(dial.question and rounds == "cry" and #dial:lines() == 0, "it asks once it has been said")
dial:tick(60)
t.check(dial.question ~= nil, "and waits")
dial:choose(-1)
dial:choose(-1)
dial:hurry()
t.equal(dial:lines()[1] .. dial.picture, "it was B2", "the answer, and what is said to it")
dial:hurry()
dial:hurry()
t.check(not dial.question, "only once")

-- Kanto's.
local RadioKanto, RadioQuiz, LilysNotes = Kit.module("RadioKanto"), Kit.module("RadioQuiz"), Kit.module("LilysNotes")
local badges, hasTeeth, metBill, day, store, sent, isFull = 0, false, false, 20000, {}, {}, false
local names = setmetatable({}, { __index = function(_, name) return name end })
local wilds = { pick = function() return { species = 1, place = "on ROUTE 35" } end }
local engine = { Space = {}, Pokemon = { name = function(species) return "MON" .. species end },
  Flags = { getVar = function(_, _, id) return store[id] or 0 end, setVar = function(_, _, id, n) store[id] = n end },
  Constants = { of = function() return { items = { byName = names } } end },
  GameVersion = { get = function() end }, Runtime = { getSession = function() end },
  Audio = { playCry = function() end },
  Storage = { addPcItem = function(_, item)
    if not isFull then sent[#sent + 1] = item end
    return not isFull
  end } }
local quiz = RadioQuiz.new(Johto, engine, { day = function() return day end })
local weekday = 1
local kantos = RadioKanto.stations({ songs = names, weekday = function() return weekday end,
  fronts = 10000, quiz = quiz, random = function() return 1 end, wilds = wilds,
  name = function() return "ABRA" end, hasTeeth = function() return hasTeeth end,
  hasMetBill = function() return metBill end,
  badges = function() return badges end, isChampion = function() return badges > 8 end,
  player = function() return "RED" end })
local function sings()
  for _, station in ipairs(kantos()) do
    if station.at == 18.5 then return station.programs[1].note end
  end
end
t.equal(sings(), "Fewer wild POKéMON!", "FERN's lullaby on SUNDAY")
weekday = 2
t.equal(sings(), "More wild POKéMON!", "and the march on MONDAY")
local function heard(at)
  for _, station in ipairs(kantos()) do
    if station.at == at then return table.concat(station.programs[1].round(), " "), station.programs[1] end
  end
end
t.check(heard(6):find("HELPER: He means ABRA, on ROUTE 35!"), "nobody understands the WARDEN")
hasTeeth = true
t.check(heard(6):find("WARDEN: My helpers saw ABRA on ROUTE 35") and not heard(6):find("HELPER:"), "with his teeth")
t.check(heard(12.5):find("I'm a POKéMON") and not select(2, heard(12.5)).ask, "BILL before he is helped")
metBill = true
local function reply(isRight)
  local _, program = heard(12.5)
  local _, which = quiz:today()
  return table.concat(program.ask().answer(isRight and which or which % 3 + 1), " "), program
end
local said, program = reply(false)
t.check(said:find("Too bad") and program.picture().mon and not program.ask(), "a wrong one, and no more today")
t.check(heard(12.5):find("That's all for today"), "until tomorrow")
for number = 1, 15 do
  day = day + 1
  said = reply(true)
  t.equal(#sent, math.floor(number / 3), "a prize every third: " .. said)
end
t.equal(table.concat(sent, " "), "ITEM_RARE_CANDY ITEM_PP_UP ITEM_MOON_STONE ITEM_NUGGET ITEM_SUN_STONE", "each one")
day = day + 1
reply(true)
day = day + 1
reply(true)
isFull, day = true, day + 1
t.check(reply(true):find("PC is full"), "no room")
isFull, day = false, day + 1
t.check(reply(true):find("a RARE CANDY"), "it is not lost")
local answers = {}
for _ = 1, 300 do
  day = day + 1
  local three, which = quiz:today()
  answers[which] = (answers[which] or 0) + 1
  if three[1] == three[2] or three[2] == three[3] or three[1] == three[3] then t.check(false, "three names") end
end
t.check(answers[1] > 60 and answers[2] > 60 and answers[3] > 60, "in any of the three places")
for number = 0, 9 do
  badges = number
  t.check(#LilysNotes.known(number, number == 9) >= 5, "LILY has five for " .. number)
  if number == 9 then break end
  for _ = 1, 20 do t.check(not heard(16.5):find("RED"), "only the CHAMPION") end
end
local all = ""
for _ = 1, 12 do all = all .. heard(16.5) end
t.check(all:find("somebody special: RED!"), "LILY speaks of the CHAMPION")

t.finish()
