-- JESSIE, JAMES and MEOWTH: their pictures, their scenes, the battle against
-- two and how they leave.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Trio, Scenes, TwoFoes = Kit.module("RocketTrio"), Kit.module("RocketScenes"), Kit.module("TwoFoes")
local Sheets, BlastOff = Kit.module("PersonSheets"), Kit.module("BlastOff")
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
engine.Flags = { loadInto = function(into, saved) into.flags, into.vars = saved.flags, saved.vars end }
engine.Space = { ensureBundle = function() return bundle end, attachEventsToMaps = function() end }
for _, meeting in ipairs(Trio.meetings) do
  bundle.events[meeting.map] = { objects = { { x = meeting.instead.x, y = meeting.instead.y }, { x = 1, y = 1 } } }
end
local scenes = Scenes.new(engine, { region = region, numbers = numbers }, foes, { install = function() end })
scenes:addAll({})
for name, rows in pairs(bundle.scripts) do
  for _, row in ipairs(rows) do
    if row.op == "goto" then t.check(bundle.scripts[row.target], name .. " goes to " .. row.target) end
    if row.op == "loadword" then t.check(bundle.text[row.value], name .. " says " .. row.value) end
    if row.op == "special" then t.check(engine.Natives.ALLOW["special:" .. row[1]], name .. " can do " .. row[1]) end
  end
end
local seen = {}
for i, meeting in ipairs(Trio.meetings) do
  local events = bundle.events[meeting.map]
  t.equal(#events.objects, 4, meeting.id .. ": the three, and one less of the region's")
  t.equal(#events.coordEvents, #meeting.spots, meeting.id .. ": a trigger a cell")
  t.check(not seen[meeting.var] and not seen[meeting.hidden], meeting.id .. ": numbers of its own")
  seen[meeting.var], seen[meeting.hidden] = true, true
  for _, who in ipairs({ "jessie", "james" }) do
    local trainer = pack.trainers[scenes:trainer(i, who)]
    t.check(#trainer.party >= 1 and #trainer.party <= 3, meeting.id .. ": a team for " .. who)
    t.equal(trainer.className, "TEAM ROCKET", meeting.id .. ": of TEAM ROCKET")
  end
end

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

-- The way out.
local x, y, size = BlastOff.flight(-1, 1)
t.check(x == 0 and y == 0 and size == 1, "each waits for their turn")
x, y, size = BlastOff.flight(9, -1)
t.check(x < 0 and y < -100 and size < 0.5, "and ends far away")
t.finish()
