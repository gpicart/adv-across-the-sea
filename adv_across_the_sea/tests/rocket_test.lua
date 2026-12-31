-- JESSIE, JAMES and MEOWTH: their pictures, their scenes, the battle against
-- two and how they leave.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Trio, Scenes, TwoFoes = Kit.module("RocketTrio"), Kit.module("RocketScenes"), Kit.module("TwoFoes")
local Sheets, BlastOff = Kit.module("PersonSheets"), Kit.module("BlastOff")
local Balloon, BalloonArt = Kit.module("Balloon"), Kit.module("BalloonArt")
local _, emerald = Kit.constants()
local numbers, region = Kit.numbers(), Kit.kanto()

-- Pictures.
for who, picture in pairs(Trio.PICTURES) do
  t.equal(#Sheets.front(picture), 64 * 64 * 4, who .. " in battle")
  t.equal(#Sheets.walk(picture), 32 * 32 * 9 * 4, who .. " on the map")
  for name, colors in pairs({ front = picture.front.colors, walk = picture.colors }) do
    local count = 0
    for _ in pairs(colors) do count = count + 1 end
    t.check(count <= 15, who .. ": fifteen colours at most, " .. name)
  end
end

-- The battle.
local calls, HAS_ONE, HAS_TWO = {}, 1, 0
local engine = {
  Party = { PLAYER_HAS_TWO_USABLE_MONS = HAS_TWO, monsStateToDoubles = function() return HAS_ONE end },
  Runtime = {},
  Trainers = { foeFromId = function(id) return id end },
}
engine.BattleBridge = { start = function(_, _, foe, options)
  if engine.Party.monsStateToDoubles({}) ~= HAS_TWO then return nil, "need two mons" end
  calls[#calls + 1] = { foe = foe, options = options }
  return true
end }
local foes, wins = TwoFoes.new(engine), 0
foes:fight({ number = 1 }, { number = 2 }, function() wins = wins + 1 end)
t.check(calls[1].foe == 1 and calls[1].options.trainerIdB == 2 and calls[1].options.double,
  "both at once, with a single POKéMON too")
t.equal(engine.Party.monsStateToDoubles({}), HAS_ONE, "and for other battles it is still one")
calls[1].options.done("lose")
t.equal(wins, 0, "losing is not winning")
calls[1].options.done("win")
t.equal(wins, 1, "won")

-- Their scenes.
local store = { flags = {}, vars = {} }
local pack = { trainers = { [region.trainers + 351] = { className = "TEAM ROCKET", class = 1085, baseMoney = 8 } } }
local bundle = { scripts = {}, text = {}, events = {} }
engine.Constants = { of = function() return emerald end }
engine.GameVersion = { get = function() return "emerald" end }
engine.Trainers.pack = function() return pack end
engine.TextIR = { fromAscii = function(text) return text end }
engine.Natives = { ALLOW = {} }
engine.Flags = { trainerFlagId = function(id) return "trainer" .. id end,
  loadInto = function(into, saved) into.flags, into.vars = saved.flags, saved.vars end }
engine.Space = { ensureBundle = function() return bundle end, attachEventsToMaps = function() end }
for _, meeting in ipairs(Trio.meetings) do
  local there = { { x = 1, y = 1 } }
  for i, one in ipairs(meeting.instead or {}) do
    there[i + 1] = { x = one.x, y = one.y, scriptKey = "guard" }
  end
  bundle.events[meeting.map] = { objects = there }
end
bundle.scripts.guard = { { op = "lock" }, { op = "trainerbattle", eventScript = "beaten" } }
bundle.scripts.beaten = { { op = "door" }, { op = "release" }, { op = "end" } }
local screen = { install = function() end }
local story = Kit.module("JohtoStory")
local function johto(name) return "johto" .. assert(story.flags[name], name) end
local scenes = Scenes.new(engine, { region = region, numbers = numbers }, foes, screen, screen, johto)
scenes:addAll({})
for name, rows in pairs(bundle.scripts) do
  for _, row in ipairs(rows) do
    local jumps = row.op == "goto" or row.op == "goto_if"
    if jumps then t.check(bundle.scripts[row.target], name .. " goes to " .. row.target) end
    if row.op == "loadword" then t.check(bundle.text[row.value], name .. " says " .. row.value) end
    if row.op == "special" then t.check(engine.Natives.ALLOW["special:" .. row[1]], name .. " can do " .. row[1]) end
  end
end
local function has(meeting, op)
  local times = 0
  for _, row in ipairs(bundle.scripts["rocket:" .. meeting.id .. ":scheme"]) do
    if row.op == op then times = times + 1 end
  end
  return times
end
local seen = {}
for i, meeting in ipairs(Trio.meetings) do
  local events = bundle.events[meeting.map]
  t.equal(#events.objects, 4, meeting.id .. ": the three, and nobody they stand in for")
  t.equal(#events.coordEvents, #meeting.spots, meeting.id .. ": a trigger a cell")
  t.equal(has(meeting, "settrainerflag"), #(meeting.instead or {}), meeting.id .. ": who was there counts as beaten")
  t.equal(has(meeting, "door"), meeting.ending and 1 or 0, meeting.id .. ": the door opens where there is one")
  t.check(not seen[meeting.var] and not seen[meeting.hidden], meeting.id .. ": numbers of its own")
  seen[meeting.var], seen[meeting.hidden] = true, true
  for _, who in ipairs({ "jessie", "james" }) do
    local trainer = pack.trainers[scenes:trainer(i, who)]
    t.check(#trainer.party >= 1 and #trainer.party <= 3, meeting.id .. ": a team for " .. who)
    t.equal(trainer.className, "TEAM ROCKET", meeting.id .. ": of TEAM ROCKET")
  end
end

for times, words in ipairs(Trio.greetings) do Kit.fits(t, words, "greeting " .. times) end
for _, meeting in ipairs(Trio.meetings) do
  for name, words in pairs(meeting.texts) do
    for who, one in pairs(type(words) == "table" and words or { words }) do Kit.fits(t, one, name .. " " .. who) end
  end
end

-- A save that has gone by.
scenes:install()
local moon = Trio.meetings[1]
engine.Flags.loadInto(store, { flags = {}, vars = {} })
t.check(not store.flags[moon.hidden], "in a new save they wait")
engine.Flags.loadInto(store, { flags = { [region.flags + 0x232] = true }, vars = {} })
t.check(store.flags[moon.hidden] and store.vars[moon.var] == 1, "with the fossil they do not")
local hideout = Trio.meetings[2]
local function guards(...)
  local flags = {}
  for _, id in ipairs({ ... }) do flags["trainer" .. numbers:trainer(id)] = true end
  engine.Flags.loadInto(store, { flags = flags, vars = {} })
  return store.flags[hideout.hidden]
end
t.check(not guards(366), "with one of the two guards beaten they are there")
t.check(guards(366, 367), "with both they are not")

-- Those of Hoenn wait for their moment.
local tunnel, safari = Trio.meetings[5], Trio.meetings[7]
local names, came = emerald.flags.byName, {}
engine.Space.store, engine.Map = store, { current = "elsewhere" }
engine.Objects = { addObject = function(id) came[#came + 1] = id end }
function engine.Flags.setFlag(into, _, id, on) into.flags[id] = on or nil end
function engine.Flags.setVar(into, _, id, value) into.vars[id] = value end
engine.Flags.loadInto(store, { flags = {}, vars = {} })
t.check(store.flags[tunnel.hidden] and store.vars[tunnel.var] == 2, "not there before the goods are back")
t.check(not store.flags[safari.hidden], "at the SAFARI ZONE from the start")
local function set(name)
  store.flags[names[name]] = true
  scenes:changed(names[name])
end
engine.Map.current = tunnel.map
set(tunnel.since[1])
t.check(not store.flags[tunnel.hidden] and store.vars[tunnel.var] == 0, "once they are, there they wait")
t.equal(#came, 3, "and whoever is on that map sees them come")
set(tunnel.past)
t.check(store.flags[tunnel.hidden] and store.vars[tunnel.var] == 1, "until the goods are delivered")

-- Those of Johto, who come in with the scene.
local tail, lake, radio = Trio.meetings[8], Trio.meetings[9], Trio.meetings[10]
local Entrances = Kit.module("RocketEntrances")
engine.Flags.loadInto(store, { flags = { [johto("RADIO_ROCKETS_OFF")] = true, [johto("LANCE_OFF_LAKE")] = true },
  vars = {} })
t.check(store.flags[Entrances.flagOf(tail, "jessie")] and not store.flags[Entrances.flagOf(tail, "james")],
  "of the three only the salesman is seen")
t.equal(store.vars[lake.var] .. " " .. store.vars[radio.var], "2 2", "nor is it time at the LAKE or by the TOWER")
came = {}
engine.Map.current = lake.map
local function turn(name, on)
  store.flags[johto(name)] = on or nil
  scenes:changed(johto(name))
end
turn("LANCE_OFF_LAKE", false)
turn("RED_GYARADOS_GONE", true)
t.equal(store.vars[lake.var], 2, "not while LANCE is there")
turn("LANCE_OFF_LAKE", true)
t.equal(store.vars[lake.var] .. " " .. #came, "0 0", "once he goes it is, and nobody is seen yet")
turn("RADIO_ROCKETS_OFF", false)
t.equal(store.vars[radio.var], 0, "by the TOWER while it is taken")
turn("RADIO_ROCKETS_OFF", true)
t.equal(store.vars[radio.var], 2, "and not after")
local shop = Scenes.new(engine, { region = region, numbers = numbers }, foes, screen, screen)
local open = 0
for _ in shop:meetings() do open = open + 1 end
t.equal(open, 7, "without Johto there are seven")

-- The way out.
local blast = BlastOff.new({ FieldView = { _viewW = 256, _viewH = 192 }, Player = { cellX = 10, cellY = 10 },
  Audio = { playSe = function() end } }, {}, function() return 0 end)
blast:start({ {}, {}, {} }, nil)
local way = blast:way(1, -1, 100, 200)
local x, y, size = BlastOff.flight(-1, 1, way)
t.check(x == 0 and y == 0 and size == 1, "each waits for their turn")
x, y, size = BlastOff.flight(0.9999, -1, way)
t.check(math.abs(100 + x - 267) < 1 and math.abs(200 + y - 94) < 1 and size < 0.5, "and ends small, on their star")
t.equal(BlastOff.flight(1, -1, way), nil, "and is not seen after that")
blast:start({ {}, {}, {} }, nil, { balloon = { x = 5, y = 5 } })
t.check(blast:way(1, -1, 100, 200).y < -100 and blast.far.x == 5, "from a balloon, up, and the stars are the balloon's")
t.check(BlastOff.length(3) > BlastOff.length(1), "a star for each")
local corner = Kit.module("OverMap").corner
local screen4x3 = { FieldView = { _viewW = 256, _viewH = 192 }, Player = { cellX = 10, cellY = 10 } }
local right, left = corner(screen4x3, 1, 18), corner(screen4x3, -1, 18)
t.equal(right.x .. " " .. left.x .. " " .. right.y, "278 58 90", "by the corners of the screen, whatever its size")

-- The balloon.
for name, rows in pairs({ back = BalloonArt.back, basket = BalloonArt.basket }) do
  local isWhole = true
  for _, row in ipairs(rows) do
    isWhole = isWhole and #row == #BalloonArt.basket[1]
    for letter in row:gmatch("%a") do isWhole = isWhole and BalloonArt.colors[letter] ~= nil end
  end
  t.check(isWhole, "the balloon's " .. name .. " is of one width, with colours that exist")
end
local aboard, bang = Balloon.times(3)
t.check(Balloon.lift(0, 3) > 160 and Balloon.lift(aboard, 3) == 0, "it comes from above and waits for the three")
t.check(Balloon.lift(bang, 3) > 30, "and takes them up")
local before = Balloon.restFor({ x = 10, y = 5 }, { cellX = 10, cellY = 4 })
local behind = Balloon.restFor({ x = 10, y = 5 }, { cellX = 12, cellY = 4 })
t.check(before > 168 and behind < 168, "beside the player, on the free side")
t.check(Balloon.lift(bang, 3, 170) == 170, "when it only brings them it goes up out of sight")
t.check(Balloon.leak(0) ~= nil and Balloon.leak(5) == nil, "and is gone after the bang")
t.finish()
