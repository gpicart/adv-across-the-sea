-- The boat between the regions: who may sail, where it lands, what the first
-- arrival leaves in the save, and the captain's and the professors' scenes.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kantoRow = { region = Kit.kanto(), numbers = Kit.numbers() }
local Shores, Voyage, Scenes = Kit.module("Shores"), Kit.module("Voyage"), Kit.module("VoyageScenes")
local Flags = require("src.core.game3.scripting.flags")
local KANTO, HOENN = Shores[1], Shores[2]
local KANTO_FLAGS, KANTO_VARS = 0x2000, 0x20000

local session, rested, warped = { gender = 0 }, nil, nil
local bundle = { scripts = {}, text = {}, events = {} }
local maps, attached = {}, {}
for _, shore in ipairs(Shores) do
  for _, place in ipairs({ shore.harbour, shore.landing }) do
    bundle.events[place.map] = { objects = {}, mapScripts = { onFrame = { { var = 1, value = 1, script = "old" } } } }
    maps[place.map] = {}
  end
end
local engine = {
  Space = {
    ensureBundle = function() return bundle end,
    attachEventsToMaps = function(touched) for id in pairs(touched) do attached[id] = true end end,
  },
  Runtime = { getSession = function() return session end },
  HealLocations = { applyToSession = function(_, id) rested = id end },
  Natives = { ALLOW = {}, awaitState = function(ctx, task) ctx.waits = task end },
  Seagallop = { start = function(from, to, onWarp) warped = { from = from, to = to } onWarp() end },
  Warp = { scripted = function(_, _, _, map, x, y, _, done) warped.map, warped.x, warped.y = map, x, y done() end },
  Player = {},
  TextIR = { fromAscii = function(text) return text end },
}
local Second, options = Kit.module("SecondRegion"), { levelScaling = "bosses", wildScaling = "off" }
local scaling = { exports = {
  option = function(key) return options[key] end, setOption = function(key, value) options[key] = value end,
} }
local function find(id) return id == "adv_scaling" and scaling or nil end
local badgesRaise = false
local levels = { isRaised = function() return badgesRaise end }
local voyage = Voyage.new(engine, Shores, { kantoRow }, function() return Second.news(find, levels) end)

local function newGame(gender)
  local store = Flags.newStore()
  voyage:seed(store)
  engine.Space.store, session.gender, rested, warped = store, gender, nil, nil
  return store
end
local function giveBadges(store, first, count)
  for i = 0, count - 1 do store.flags[first + i] = true end
end

-- Who sails.
local store = newGame(0)
giveBadges(store, KANTO_FLAGS + 0x820, 2)
t.check(not voyage:canSail(KANTO, KANTO.harbour), "two badges are not enough")
giveBadges(store, 0x867, 8)
t.check(not voyage:canSail(KANTO, KANTO.harbour), "and Hoenn's do not count in Kanto")
giveBadges(store, KANTO_FLAGS + 0x820, 3)
t.check(voyage:canSail(KANTO, KANTO.harbour), "three are")
store = newGame(0)
t.check(voyage:canSail(KANTO, KANTO.landing) and voyage:canSail(HOENN, HOENN.landing), "a landing asks for none")

-- From Kanto to Hoenn.
t.check(store.flags[0x2F11] and store.flags[0x2F12], "nobody waits in Hoenn before the first trip")
voyage:sail({}, KANTO)
t.check(warped.map == "EM_ROUTE104" and warped.from == 0 and warped.to == 8, "west, to Route 104")
t.check(store.vars[0x4084] == 5 and store.vars[0x4050] == 4 and store.flags[0x861] == nil,
  "Hoenn's story after its opening")
t.check(store.flags[0x2DF] and not store.flags[0x2E0] and store.vars[0x408C] == 2, "the neighbour is May")
t.check(store.flags[0x2F11] == false and store.flags[0x2F12] == false, "the captain and Birch wait there")
t.check(store.vars[0x2FF10] == 1 and rested == 3, "Birch has something to say, and Petalburg is the place to rest")
t.equal(store.vars[KANTO_VARS + 0x4055], nil, "Kanto's story is left as it was")
t.equal(engine.Player.facing, "up", "the player looks at the professor")

-- Again: nothing starts over, and with three badges the boat goes to the pier.
store.vars[0x4084], store.vars[0x2FF10], rested = 6, 0, nil
voyage:sail({}, KANTO)
t.check(store.vars[0x4084] == 6 and store.vars[0x2FF10] == 0 and rested == nil, "the second trip changes nothing")
giveBadges(store, 0x867, 3)
voyage:sail({}, KANTO)
t.equal(warped.map, "EM_SLATEPORT_CITY", "with three badges there, the pier")

-- A girl: hers is the house next door.
store = newGame(1)
voyage:sail({}, KANTO)
t.check(store.flags[0x2E0] and not store.flags[0x2DF] and store.vars[0x4082] == 2 and not store.vars[0x408C],
  "the neighbour is Brendan")
t.check(store.flags[0x2F9] and store.flags[0x2FA], "both trucks are gone all the same")

-- From Hoenn to Kanto.
store = newGame(0)
store.vars[0x4084] = 5
voyage:sail({}, HOENN)
t.check(warped.map == "FR_PALLET_TOWN" and warped.from == 8 and warped.to == 0, "east, to Pallet Town")
t.check(store.vars[KANTO_VARS + 0x4055] == 6 and store.flags[KANTO_FLAGS + 0x258], "Kanto's story after its opening")
t.check(store.flags[KANTO_FLAGS + 0x2B] == false and rested == 1001, "Oak is in his lab, and home is the place to rest")

-- A save from before the boat gets it when it is read.
local flags = { loadInto = function(into) into.flags[1] = true return into end }
voyage:installSeed(flags)
local old = flags.loadInto(Flags.newStore(), {})
t.check(old.flags[1] and old.flags[0x2F01] and old.flags[0x2F11], "nobody is on the landings of an old save")
old.flags[0x2F01] = false
t.equal(flags.loadInto(old, {}).flags[0x2F01], false, "who came by boat still finds it")

-- The scenes: every step leads somewhere.
bundle.scripts.first = { { op = "end" } }
Scenes.install(engine, voyage, KANTO, maps, function() return "first" end)
local count = 0
for key, rows in pairs(bundle.scripts) do
  count = count + 1
  t.check(rows[#rows].op == "end" or rows[#rows].op == "return", key .. " ends")
  for at, row in ipairs(rows) do
    if row.op == "goto_if" or row.op == "call" then
      t.check(bundle.scripts[row.target], key .. " goes to a script: " .. row.target)
    end
    if row.op == "loadword" then
      t.check(bundle.text[row.value] and rows[at + 1].op == "callstd", key .. " says a text: " .. row.value)
    end
    if row.op == "special" or row.op == "specialvar" then
      t.check(engine.Natives.ALLOW["special:" .. row[#row]], key .. " calls what is there")
    end
  end
end
t.equal(count, 4 * 3 + 2 * 4 + 1, "a captain in four places, two professors, their news of two kinds and their gift")

-- The levels, for whoever arrives with a team that is far ahead: Advance
-- Scaling's, or without it the ones that the badges make.
local function news()
  local _, number = engine.Natives.ALLOW["special:" .. bundle.scripts["sea:KANTO:news"][1][2]]()
  return number
end
t.equal(news(), 1, "the professor has news of Advance Scaling")
t.check(options.levelScaling == "all" and options.wildScaling == "on", "every trainer and wild Pokemon keeps up")
t.equal(news(), 0, "nothing to say when they already did")
scaling = nil
t.equal(news(), 0, "nor without that mod, when the badges change nothing")
badgesRaise = true
t.equal(news(), 2, "and then that the badges do")
for id, events in pairs(bundle.events) do
  local lands = id == KANTO.landing.map or id == HOENN.landing.map
  t.check(attached[id] and #events.objects == (lands and 3 or 2), "the people of " .. id)
  t.equal(events.mapScripts.onFrame[lands and 2 or 1].script, "old", "its own scenes stay")
end
local oak = bundle.events.FR_PALLET_TOWN.objects[3]
t.check(oak.graphicsId == 10071 and oak.region == "kanto" and oak.flag == 0x2F02, "Oak, from FireRed")
local birch, captain = bundle.events.EM_ROUTE104.objects[3], bundle.events.EM_ROUTE104.objects[1]
t.check(birch.graphicsId == 64 and birch.region == nil, "Birch, from Emerald")
t.check(captain.graphicsId == 10063 and captain.region == "kanto", "the captain, from FireRed also in Hoenn")
for key, text in pairs(bundle.text) do
  for line in text:gsub("\\p", "\n"):gsub("{PLAYER}", "WWWWWWW"):gsub("{RIVAL}", "WWWWWWW"):gmatch("[^\n]+") do
    t.check(#line <= 38 and not line:find("{"), key .. " fits: " .. line)
  end
end
t.finish()
