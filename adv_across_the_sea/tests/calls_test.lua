-- The calls without the game: what is taken out of Emerald's texts, how a
-- call goes from the first ring to the end, and when one may ring.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local CallWords, CallBox, Calls = Kit.module("CallWords"), Kit.module("CallBox"), Kit.module("Calls")
Kit.constants() -- the engine's folder
local TextIR = require("src.core.game3.scripting.text_ir")

-- The words.
local DOTS = "… … … … … …\n… … … … … "
local function read(source)
  local words, name = CallWords.read(TextIR.fromAscii(source))
  return TextIR.toAscii(words, { playerName = "MAY" }), name
end
local function same(source, words, name, what)
  local got, who = read(source)
  t.equal(got, TextIR.toAscii(TextIR.fromAscii(words), { playerName = "MAY" }), what)
  t.equal(who, name, what .. ", the name")
end
same(DOTS .. "Beep!\\pWALLY: Hello, {PLAYER}!\\pBye!\\p" .. DOTS .. "Click!", "Hello, {PLAYER}!\\pBye!", "WALLY",
  "a call of a script")
same(DOTS .. "Beep!\\pMR. BO: {PLAYER}?\\p… … …\nWhere are you?\\lBye.\\p" .. DOTS .. "Click!",
  "{PLAYER}?\\p… … …\nWhere are you?\\lBye.", "MR. BO", "dots that are said")
same("Hey, {PLAYER}!\nROSE here.\\pListen: bye.", "Hey, {PLAYER}!\nROSE here.\\pListen: bye.", nil, "a trainer's")
same("Hi!", "Hi!", nil, "one page")
local source = TextIR.fromAscii("DAD: Hi!")
CallWords.read(source)
t.equal(source[1].s, "DAD: Hi!", "the game's own text is not changed")

-- The box.
local played, closed, shown = {}, 0, nil
local printer = {
  isActive = function(self) return self.left > 0 end,
  run = function(self) self.left = self.left - 1 end,
}
local window = {}
function window.start(opts)
  shown = { session = opts.session, text = opts.text, message = opts.message }
  return shown
end
function window.frame(call) if call.state == 8 then closed = closed + 1 end end
local engine = {
  Font = {}, CallWindow = window, Options = { textSpeed = function() return 1 end },
  Kit = { playSe = function(id) played[#played + 1] = id end, textSpeedDelay = function() return 1 end,
    printer = function(words) printer.words, printer.left = words, 5 return printer end },
  RomText = { ir = function(key) return TextIR.fromAscii(key) end, translate = function(ir) return ir end },
  MatchCall = { lastCall = { trainerId = 7 }, matchCallId = function(id) return id + 1 end,
    trainerName = function(_, id) return "TRAINER " .. id end },
}
local started = 0
local box = CallBox.new(engine)
box:install(function() started = started + 1 end)
local NONE, A = { new = {} }, { new = { a = true } }
local function frames(count, input) for _ = 1, count do window.frame(shown, input or NONE) end end
local function untilPhase(phase, input)
  for count = 1, 500 do
    if shown.phase == phase then return count end
    window.frame(shown, input or NONE)
  end
end

box:start({ session = {}, text = { ir = TextIR.fromAscii("MOM: Hi!"), ctx = {} } })
t.equal(shown.name .. started, "MOM1", "the name in the text, and the start is told")
t.check(shown.drop > 0, "it starts out of sight")
untilPhase("ring")
t.equal(shown.drop, 0, "and comes up")
local waited = untilPhase("talk")
t.check(waited > 120 and waited < 180, "it rings for two or three seconds: " .. waited)
t.equal(table.concat(played, " "), "SE_POKENAV_CALL", "the second ring; the first is the engine's")
frames(10)
t.equal(shown.phase, "talk", "the words wait for a button")
frames(1, A)
t.equal(shown.phase .. " " .. played[2], "fall SE_POKENAV_HANG_UP", "A hangs up")
untilPhase("over")
t.equal(closed, 1, "and the engine closes its window")
box:start({ session = {}, name = "ELM", text = { ir = TextIR.fromAscii("Hi!"), ctx = {} } })
t.equal(shown.name, "ELM", "a name that is given")
untilPhase("ring")
frames(2)
frames(1, A)
t.equal(shown.phase, "talk", "A cuts the ring short")
window.start({ session = {}, message = function() return { key = "Hi!", ctx = {} } end })
t.equal(shown.name, "TRAINER 8", "one of Emerald's trainers")

-- When.
local bucket, clock, flags, asked, queued = {}, { weekday = 3, hour = 12 }, {}, 0, {}
local outside = true
engine.Map = { current = "FR_PALLET_TOWN" }
engine.Flags = { getFlag = function(_, _, id) return flags[id] end }
engine.Space = { getStore = function() end }
engine.TextIR = TextIR
engine.StepEvents = { queueEvent = function(event) queued[#queued + 1] = event end }
engine.MatchCall.textCtx = function() return {} end
engine.MatchCall.mapAllowsMatchCall = function() return outside end
engine.MatchCall.tryStartMatchCall = function() asked = asked + 1 return false end
local won = { badges = 0, league = false }
local kanto = {
  owns = function(map) return map:sub(1, 3) == "FR_" end, flag = function(name) return "k" .. name end,
  badges = function() return won.badges end, league = function() return won.league end,
}
local list, known, mapmaker, caller, luck = {}, {}, nil, nil, 1
local hasTMs, hasSailed, eggs = false, false, {}
local isHers = true
local mothers = { NAME = "MOM", name = function() return isHers and "MOM" or "RED's MOM" end,
  words = function(_, _, own, elsewhere) return isHers and own or elsewhere end }
local calls = Calls.new(engine, {
  contacts = { eggCall = function(_, id) return eggs[id] end, hasNumber = function(_, id) return known[id] == true end,
    whereIsMapmaker = function() return mapmaker end },
  trainers = { kanto = { caller = function(_, isTime) return caller and isTime(caller) and caller or nil end } },
  hasSailed = function() return hasSailed end, mothers = mothers,
  random = function() return luck end, has = { newTMs = function() return hasTMs end },
  box = { install = function() end, start = function(_, opts) queued.started = opts end }, list = list,
  save = { get = function(_, key) return bucket[key] end, set = function(_, key, value) bucket[key] = value end },
  clock = function() return clock end, region = function(id) return id == "kanto" and kanto or nil end,
})
calls:install()
local function walk(steps)
  local before = #queued
  for _ = 1, steps do engine.MatchCall.tryStartMatchCall({}, {}) end
  return #queued - before
end
local function only(row)
  row.id, row.region, row.words, row.name = row.id or "one", row.region or "kanto", "Hi!", "MOM"
  list[1], bucket.calls = row, nil
  calls:restart()
  return walk(Calls.GAP)
end

calls:restart()
t.equal(walk(Calls.GAP - 1) + asked, 0, "nobody calls in the gap, not even Emerald's")
walk(1)
t.equal(asked, 1, "after it Emerald is asked")
t.equal(only({}), 1, "a call with nothing to wait for")
queued[#queued].run("done")
t.equal(queued.started.name .. queued.started.onDone, "MOMdone", "goes to the box with its name")
t.equal(walk(Calls.GAP * 3), 0, "once in a save")
isHers = false
only({ elsewhere = "Hello!" })
queued[#queued].run()
t.equal(queued.started.name .. TextIR.toAscii(queued.started.text.ir), "RED's MOMHello!", "of somebody else's MOM")
isHers = true
outside = false
t.equal(only({}), 0, "never inside")
outside = true
t.equal(only({ region = "johto" }), 0, "a region that is not there")
engine.Map.current = "EM_LITTLEROOT_TOWN"
t.equal(only({}) .. only({ anywhere = true }), "01", "in its region, unless it is told to ring anywhere")
engine.Map.current = "FR_PALLET_TOWN"
t.equal(only({ flags = { "MET" } }), 0, "waits for a flag")
flags.kMET = true
t.equal(only({ flags = { "MET" } }) .. only({ without = { "MET" } }), "10", "of its region")
t.equal(only({ badges = 2 }) .. only({ league = true }), "00", "and for badges and the League")
won.badges, won.league = 2, true
t.equal(only({ badges = 2 }) .. only({ league = true }), "11", "when they are won")
t.equal(only({ most = 1 }) .. only({ most = 2 }), "01", "old news are not told")
t.equal(only({ contact = "kanto.mom" }), 0, "a number that the player has not")
known["kanto.mom"] = true
t.equal(only({ contact = "kanto.mom" }), 1, "and has")
t.equal(only({ waits = "route12" }), 0, "ATLAS is not there")
t.equal(only({ met = true }) .. only({ met = false }), "01", "nor has the player met him")
mapmaker = "route12"
t.equal(only({ met = true }) .. only({ met = false }), "10", "and has")
t.equal(only({ waits = "route12" }), 1, "and is")
t.equal(only({ needs = "newTMs" }), 0, "of another mod, which is not there")
hasTMs = true
t.equal(only({ needs = "newTMs" }), 1, "and is, whatever the badges since")
t.equal(only({ ashore = true }), 1, "about the boat, to who has not taken it")
hasSailed = true
t.equal(only({ ashore = true }), 0, "and to nobody else")
t.equal(only({ league = true, beyond = true }), 0, "of the other regions' LEAGUES, when there is no other")
local isHoennWon, ofKanto = false, calls.own.region
function calls.own.region(id)
  return id == "hoenn" and { league = function() return isHoennWon end } or ofKanto(id)
end
t.equal(only({ league = true, beyond = true }), 1, "when one is still to be won")
isHoennWon = true
t.equal(only({ league = true, beyond = true }), 0, "and not when all are")
calls.own.region = ofKanto
t.equal(only({ radio = true }), 0, "no RADIO to give")
local isSold = false
function calls.own.isSold(name) return name == "HOUSE" and isSold end
local function forSale(map) return { map = map, sells = "HOUSE" } end
t.equal(only(forSale("FR_CELADON_CITY")) .. only(forSale("FR_PALLET_TOWN")), "01", "for sale, on its street alone")
isSold = true
t.equal(only(forSale("FR_PALLET_TOWN")), 0, "and not to who has bought it")
only({ id = "one", tells = "news" })
list[1] = { id = "other", tells = "news", region = "kanto", words = "Hi!", name = "OAK" }
t.equal(walk(Calls.GAP * 2), 0, "nobody tells what somebody else has told")
local hasRadio = false
calls.own.radio = { isHeld = function() return hasRadio end, give = function() hasRadio = true end }
t.equal(only({ radio = true }), 1, "the call of the RADIO")
t.check(hasRadio, "gives it")
t.equal(only({ radio = true }), 0, "to whoever has none")
t.equal(only({ days = { "monday" } }) .. only({ days = { "monday", "tuesday" } }), "01", "its days")
t.equal(only({ hours = { 6, 12 } }) .. only({ hours = { 12, 13 } }), "01", "its hours")
clock.hour = 2
t.equal(only({ hours = { 20, 4 } }) .. only({ hours = { 4, 20 } }), "10", "past midnight")
t.equal(only({ daily = true }) + walk(Calls.GAP * 2), 1, "a daily one, once a day")
bucket.calls = { one = 1 }
t.equal(walk(Calls.GAP), 1, "and again on another")
only({ id = "one" })
list[2] = { id = "two", region = "kanto", words = "Hi!", name = "OAK" }
t.equal(walk(Calls.GAP - 1) .. walk(1), "01", "the next one waits for the gap")
t.check(bucket.calls.one and bucket.calls.two, "both are remembered")

-- What just happened.
list[1], list[2] = { id = "one", region = "kanto", words = "Hi!", name = "MOM" },
  { id = "two", region = "kanto", words = "Hi!", name = "ATLAS", soon = true }
bucket.calls = nil
calls:restart()
t.equal(walk(Calls.SOON_GAP - 1) .. walk(1), "01", "it is told soon after another call")
t.check(bucket.calls.two and not bucket.calls.one, "before what can wait")
t.equal(walk(Calls.GAP - 1) .. walk(1), "01", "which waits for the gap")
bucket.calls, outside = nil, false
walk(Calls.SOON_GAP)
outside = true
t.equal(walk(1), 1, "with the first step in the street")
bucket.calls = { two = 1 }
calls:open()
t.equal(walk(Calls.SETTLE - 1) .. walk(1), "01", "a save that is opened does not wait for all of the gap")
bucket.calls = nil
calls:open()
t.equal(walk(Calls.SETTLE - 1) .. walk(1), "01", "nor rings on its first steps, whatever it is")

-- The trainers.
list[1], list[2], bucket.calls = nil, nil, nil
caller = { id = "kanto.trainer1", name = "BEN", words = "Hi!", daily = true }
calls:restart()
t.equal(walk(Calls.TRAINERS_GAP - 1) .. walk(1), "01", "a trainer waits longer")
t.equal(walk(Calls.TRAINERS_GAP * 2), 0, "and calls once a day")
bucket.calls, luck = nil, 4
t.equal(walk(Calls.TRAINERS_GAP * 2), 0, "with bad luck, never")
luck, engine.Map.current = 1, "EM_LITTLEROOT_TOWN"
t.equal(walk(Calls.TRAINERS_GAP * 2), 0, "only in their region")

-- The DAY-CAREs.
engine.Map.current, luck = "FR_PALLET_TOWN", 4
eggs.kanto = { name = "DAY-CARE MAN", words = "Hi!", heard = function() eggs.kanto = nil end }
calls:restart()
t.equal(walk(Calls.GAP) .. walk(Calls.GAP), "10", "an EGG is told once")
eggs.hoenn = { name = "DAY-CARE MAN", words = "Hi!", heard = function() end }
t.equal(walk(Calls.GAP * 2), 0, "in its own region")

-- The list that is played.
local firered, emerald = Kit.constants()
local story = Kit.module("Johto").story
local function isFlag(region, name)
  if region == "johto" then return story.flags[name] ~= nil end
  return (region == "hoenn" and emerald or firered):flag(name) ~= nil
end
local homes = {}
for _, name in ipairs({ "CeladonHouse", "Route40House" }) do
  local house = Kit.module(name)
  homes[house.SOLD] = house.MAP
end
local ids, people = {}, { atlas = true }
for _, rows in pairs(Kit.module("PhoneContacts").PEOPLE) do
  for _, person in ipairs(rows) do people[person.id] = true end
end
for _, row in ipairs(Kit.module("CallList")) do
  t.check(not ids[row.id], row.id .. " is there once")
  ids[row.id] = true
  -- Hoenn's contacts are Emerald's, and who calls from another region may be a
  -- stranger.
  t.check(row.region == "hoenn" or row.anywhere or people[row.contact], row.id .. " is of somebody in the PHONE")
  for _, names in ipairs({ row.flags or {}, row.without or {} }) do
    for _, name in ipairs(names) do t.check(isFlag(row.region, name), row.id .. " asks for " .. name) end
  end
  if row.sells then t.equal(homes[row.sells], row.map, row.id .. " is of a house of that street") end
  Kit.fits(t, row.words, row.id)
end

-- PROF. OAK's BALL: he only introduces himself to who does not know him.
local whole = Kit.module("CallList")
local oak = { hasNumber = function(_, id) return known[id] == true end, whereIsMapmaker = function() end }
local asking = Calls.new(engine, { list = whole, contacts = oak, box = {},
  has = setmetatable({ gsBall = function() return true end }, { __index = function() return function() end end }),
  save = { get = function(_, key) return bucket[key] end }, clock = function() return clock end,
  region = function(id) return id == "kanto" and kanto or nil end })
engine.Map.current, bucket.calls = "EM_LITTLEROOT_TOWN", nil
known["kanto.professor"] = true
t.equal(asking:due(true).id, "oak.gsBall.known", "PROF. OAK, to whoever has his number")
known["kanto.professor"] = nil
t.equal(asking:due(true).id, "oak.gsBall", "and to whoever has not")
bucket.calls, known["kanto.professor"] = { ["oak.gsBall"] = 1 }, true
t.equal(asking:due(true), nil, "one of the two, once in a save")

t.finish()
