-- The trainers in the PHONE without the game: who they are, who gave their
-- number, who wants to fight again and when, and what they say.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PhoneTrainers, PhoneVoices = Kit.module("PhoneTrainers"), Kit.module("PhoneVoices")
local Rematches = Kit.module("Rematches")
local firered = Kit.constants()
local data = require("src.core.game3.vs_seeker_data")

-- The table.
local seen, inPlace = {}, {}
for _, row in ipairs(PhoneTrainers.kanto) do
  local name = firered:name("trainers", row.trainer) or "?"
  t.check(not seen[row.trainer], name .. " is there once")
  seen[row.trainer] = true
  local place = PhoneTrainers.place(row.map)
  inPlace[place] = (inPlace[place] or 0) + 1
  t.check(inPlace[place] <= 2, place .. " has two at most")
  t.check(PhoneVoices[row.voice], name .. " has a voice")
  t.check(#PhoneTrainers.place(row.map) <= 15, name .. " is in a place with a short name")
  Kit.fits(t, row.says, name)
end
for _, row in ipairs(data.REMATCHES) do
  local comesBack = false
  for index = 2, #row do comesBack = comesBack or row[index] ~= data.SKIP and row[index] ~= row[1] end
  t.check(comesBack or not seen[row[1]], "in the PHONE only if they come back stronger: " .. row[1])
end
t.equal(PhoneTrainers.place("FR_ROUTE_21_NORTH"), "ROUTE 21", "a route in pieces")
t.equal(PhoneTrainers.place("SEVII_ONE_ISLAND_KINDLE_ROAD"), "KINDLE ROAD", "a place of an island")
for name, voice in pairs(PhoneVoices) do
  for _, list in ipairs({ voice.asks, voice.talks, { voice.waits, voice.sees } }) do
    t.equal(#list, 2, name .. " has two of each")
    for _, words in ipairs(list) do Kit.fits(t, words, name) end
  end
  Kit.fits(t, voice.gives, name)
end

-- Two trainers, on stand-ins for the engine's pieces: BEN with a second team,
-- and MEG, whose second one is not open yet.
local BEN, BEN_AGAIN, MEG = 8089, 8101, 8116
local bucket, flags, day, raised, queued, answer = {}, {}, 1, {}, {}, 1
local teams = { [BEN] = { name = "BEN", pic = 82, party = { { species = "RATTATA" } } },
  [BEN_AGAIN] = { party = { { species = "RATICATE" } } },
  [MEG] = { name = "MEG", pic = 84, party = { { species = "PIDGEY" } } } }
local loaded
local engine = {
  Flags = { getFlag = function(_, _, id) return flags[id] end, trainerFlagId = function(id) return id end },
  Space = { getStore = function() end }, Map = { current = "FR_PALLET_TOWN" },
  Runtime = { getSession = function() return { trainerId = 12345 } end },
  Trainers = { get = function(id) return teams[id] end }, Pokemon = { name = function(species) return species end },
  VsSeekerData = { SKIP = 0xFFFF, REMATCHES = { { BEN, BEN_AGAIN }, { MEG, 0xFFFF, 8507 } },
    byBase = { [BEN] = 1, [MEG] = 2 }, byAny = { [BEN] = 1, [BEN_AGAIN] = 1, [MEG] = 2, [8507] = 2 } },
  VsSeeker = {
    rematchTrainerId = function(id) return id == BEN and BEN_AGAIN or id end,
    isTrainerReadyForRematch = function(id) return id == 5 end,
    gather = function() return { { trainerIdx = BEN, graphicsId = 17 }, { trainerIdx = MEG, graphicsId = 18 } } end,
    runningBehavior = function() return "wave" end, state = function() end, store = function() end,
    startAllRespondantIdleMovements = function(_, responders) raised = responders end,
  },
  Rematch = { onTrainerBattleWon = function() end, onRematchBattleWon = function() end },
  Objects = { loadMap = function() loaded = true return "loaded" end },
  StepEvents = { queueEvent = function(event) queued[#queued + 1] = event end },
}
local rematches = Rematches.new(engine, {
  region = "kanto", id = function(number) return number + 8000 end,
  people = { { trainer = 89, map = "FR_ROUTE_3", voice = "kid", says = "My own {MON}!" },
    { trainer = 116, map = "FR_ROUTE_3", voice = "lass", says = "Mine!" } },
  save = { get = function(_, key) return bucket[key] end, set = function(_, key, value) bucket[key] = value end },
  today = function() return day end, random = function(count) return math.min(answer, count) end,
})
rematches:install()
local ben, meg = rematches.byId[BEN], rematches.byId[MEG]
local function always() return true end

t.equal(#rematches:contacts(), 0, "nobody before a battle")
t.equal(rematches:caller(always), nil, "nor do they call")
engine.Rematch.onTrainerBattleWon({}, BEN)
t.equal(#queued, 1, "beating him gives the number")
local said, locked = {}, 0
engine.Field = { lock = function() locked = locked + 1 end, unlock = function() locked = locked - 1 end }
engine.Audio = { playFanfare = function() said[#said + 1] = "fanfare" end }
engine.Message = { show = function(words, options) said[#said + 1] = words options.done() end }
queued[1].run(function() said[#said + 1] = "done" end)
t.equal(said[1], PhoneVoices.kid.gives, "first he says a word of his own")
t.equal(said[2] .. " " .. said[3]:gsub("\n", " "),
  "fanfare BEN's number is now in the PHONE of the POKéPAD!", "then the number")
t.equal(said[4] .. locked, "done0", "and the player walks again")
engine.Rematch.onTrainerBattleWon({}, 8200)
t.equal(#queued, 1, "somebody else's does not")
flags[BEN], flags[MEG] = true, true
t.equal(rematches:contacts()[1].name .. rematches:contacts()[2].name, "BENMEG", "in the order of the road")

local days, asked = 1000, 0
for number = 1, days do
  day = number
  asked = asked + (rematches:wantsBattle(ben) and 1 or 0)
  t.check(not rematches:wantsBattle(meg), "nobody asks with the same team")
end
t.check(rematches:canAny(), "one of them can fight again")
t.check(asked > days / Rematches.ONE_IN * 0.7 and asked < days / Rematches.ONE_IN * 1.3, "one day in five: " .. asked)
local function dayWhen(wants)
  repeat day = day + 1 until rematches:wantsBattle(ben) == wants
end

dayWhen(false)
t.equal(rematches:speak(ben), "My own RATTATA!", "his own words, with one of his team")
answer = 2
t.equal(rematches:speak(ben), PhoneVoices.kid.talks[2], "or those of his kind")
answer = 1
t.check(not rematches:isReady(ben) and not engine.VsSeeker.isTrainerReadyForRematch(BEN_AGAIN), "he only talks")
dayWhen(true)
t.equal(#rematches:ofToday().asking, 1, "TODAY has who will ask for a battle")
local call = rematches:caller(function(row) return row.id == "kanto.trainer89" end)
t.equal(call.name .. call.id, "BENkanto.trainer89", "he calls")
t.check(call.words:find("at ROUTE 3", 1, true) and rematches:isReady(ben), "wants a battle, and waits")
t.equal(rematches:ofToday().waiting[1], ben, "TODAY has him as waiting")
t.equal(#raised, 0, "far from there no hand is seen")
t.equal(rematches:contacts()[1].battle, "ROUTE 3", "the PHONE says so")
t.check(rematches:speak(ben):find("standing at", 1, true), "he still waits")
engine.Map.current = "FR_ROUTE_3"
t.check(rematches:speak(ben):find("I can see you", 1, true), "and sees the player on his road")
t.check(engine.Objects.loadMap() == "loaded" and loaded, "the map is loaded")
t.equal(#raised .. tostring(raised[1].trainerIdx), "1" .. BEN, "with his hand up")
t.check(engine.VsSeeker.isTrainerReadyForRematch(BEN_AGAIN) and engine.VsSeeker.isTrainerReadyForRematch(5),
  "he is ready, and so are the VS. SEEKER's")
flags[BEN_AGAIN] = true
engine.Rematch.onRematchBattleWon({}, BEN_AGAIN)
t.check(not rematches:isReady(ben) and not rematches:wantsBattle(ben), "beaten, he rests for the day")
local beaten = rematches:ofToday()
t.check(beaten.fought and #beaten.waiting + #beaten.asking == 0, "and TODAY says it is done")
t.equal(#queued, 1, "his number is not given again")
t.equal(rematches:caller(always), nil, "those on the same road do not call to chat")
engine.Map.current = "FR_PALLET_TOWN"
answer = 1
t.equal(#rematches:challengers(rematches.people), 0, "nor does he ask again that day")
dayWhen(false)
answer = 3
rematches:caller(function(row) return row.id == "kanto.trainer89" end)
t.check(not rematches:isReady(ben), "one call in three is to chat")
answer = 2
local again = rematches:caller(always)
t.equal(again.name, "BEN", "the others are of who has a stronger team")
t.check(again.words:find("at ROUTE 3", 1, true) and rematches:isReady(ben), "for a battle, though it is not his day")
t.equal(#rematches:challengers(rematches.people), 0, "and he does not ask twice")
rematches:keep("ready", ben, nil)
engine.Map.current = "FR_ROUTE_3"
answer = 1
t.equal(rematches:fill("{MON}", ben), "RATICATE", "he talks of his new team")
dayWhen(true)
t.check(rematches:wantsBattle(ben), "until another day")

-- What the PHONE needs to put them in its tabs.
rematches:keep("ready", meg, true)
local one, two = rematches:contacts()[1], rematches:contacts()[2]
t.equal(one.name .. two.name, "BENMEG", "the order does not change with who waits")
t.check(one.asks and not one.battle and two.battle and not two.asks, "who will ask, and who waits")
t.equal(one.road .. " " .. one.spot.map .. " " .. one.spot.trainer, "ROUTE 3 FR_ROUTE_3 " .. BEN, "where he is")

t.finish()
