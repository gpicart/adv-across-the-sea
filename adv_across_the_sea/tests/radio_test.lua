-- The RADIO without the game: the pages of what is said, the dial and its
-- hours, and who gives it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RadioTalk, RadioDial = Kit.module("RadioTalk"), Kit.module("RadioDial")

-- The pages: here every letter is a pixel.
local function measure(text) return #text end
local function pages(sentences) return RadioTalk.pages(sentences, 10, measure) end
local cut = pages({ "one two three four five six", "end" })
t.equal(#cut, 3, "two lines a page, and a sentence begins one")
t.equal(table.concat(cut[1], "|") .. "/" .. table.concat(cut[2], "|"), "one two|three four/five six", "the lines")
t.equal(pages({ "extraordinary" })[1][1], "extraordinary", "a long word is not lost")

-- The dial.
local hour, rounds = 5, 0
local function program(name, from, to)
  return { name = name, from = from, to = to, picture = function() return name end, round = function()
    rounds = rounds + 1
    return { name, "bye" }
  end }
end
local stations = { { at = 4.5, programs = { program("early", 4, 10), program("later") } },
  { at = 7.5, programs = { program("night", 18, 24) } } }
local dial = RadioDial.new({ hour = function() return hour end, pages = pages, count = string.len })
dial:open("johto", stations)
t.equal(dial.program.name .. dial:revealed(), "early0", "what is on at five")
dial:hurry()
t.check(dial:isSaid() and dial.page == 1, "A shows the page whole")
dial:hurry()
t.equal(dial.page, 2, "and then goes on")
dial:tick(60)
t.equal(dial.page .. " " .. rounds, "1 2", "a program begins again by itself")
hour = 10
dial:next()
t.equal(dial.program.name, "later", "another begins at its hour")
t.check(dial:turn(1) and dial.program == nil, "a station with nothing on the air")
dial:tick(60)
dial:hurry()
hour = 18
dial:next()
t.equal(dial.program.name, "night", "until its program begins")
dial:open("kanto", {})
t.check(dial.program == nil and not dial:turn(1) and #dial:lines() == 0, "no station at all")
dial:hurry()
dial:open("johto", stations)
t.equal(dial:station().at, 7.5, "a region's dial stays where it was")
dial:turn(1)
t.equal(dial:station().at, 4.5, "round the dial")

-- Who gives it in the other regions: right after what the game gives there.
local RadioGivers = Kit.module("RadioGivers")
local key, scripts, texts = RadioGivers.scripts(RadioGivers.LIST[1], 77)
local bundle = { events = { LAB = { objects = { { scriptKey = "oak" } } }, TOWN = {} }, scripts = {
  oak = { { op = "goto", target = "dex", [1] = "dex" } },
  dex = { { op = "setflag", [1] = 5 }, { op = "special", [1] = 9 }, { op = "setvar", [1] = 1, [2] = 1 },
    { op = "loadword", value = "text" }, { op = "end" } },
  other = { { op = "setflag", [1] = 5 } } } }
t.equal(RadioGivers.insert(bundle, "LAB", 5, key), 1, "the scene that sets the flag")
t.equal(bundle.scripts.dex[4].target, "radio:kanto", "once all of it is written down")
t.equal(#bundle.scripts.other, 1, "and no other place")
t.equal(RadioGivers.insert(bundle, "TOWN", 5, key), 0, "nobody there")
local function isWritten(row, hasJohto)
  local _, rows, words = RadioGivers.scripts(row, 77, hasJohto)
  for _, steps in pairs(rows) do
    for _, one in ipairs(steps) do
      if one.op == "loadword" then t.check(words[one.value], one.value .. " is written") end
    end
  end
  for name, said in pairs(words) do
    for line in (said:gsub("\\p", "\n") .. "\n"):gmatch("(.-)\n") do t.check(#line <= 40, name .. ": " .. line) end
    t.check(hasJohto or not said:find("JOHTO"), name .. ": nothing of JOHTO while it is closed")
  end
end
for _, row in ipairs(RadioGivers.LIST) do
  isWritten(row, true)
  isWritten(row, false)
end
t.check(scripts[key .. ":held"] and texts[key .. ":has"], "whoever has one is told of the stations")

t.finish()
