-- The boat between the regions: who may sail, where it lands, what the first
-- arrival leaves in the save, and the captain's and the professors' scenes.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kantoRow = { region = Kit.kanto(), numbers = Kit.numbers() }
local Shores, Voyage, Scenes = Kit.module("Shores"), Kit.module("Voyage"), Kit.module("VoyageScenes")
local Flags = require("src.core.game3.scripting.flags")
local KANTO, HOENN, JOHTO = Shores[1], Shores[2], Shores[3]
local KANTO_FLAGS, KANTO_VARS = 0x2000, 0x20000
local JOHTO_FLAGS, JOHTO_VARS, ELM = 0x3000, 0x30000, 0x30020
local johto = Kit.module("Johto")
local ELMS_PICTURE = 30001

-- As much of src/OwnStory.lua as the boat asks for.
local story = { region = johto, flags = {}, vars = {}, sprite = function(_, who)
  assert(who == "elm")
  return ELMS_PICTURE, "johto"
end }
for name, id in pairs(johto.story.flags) do story.flags[name] = JOHTO_FLAGS + id end
for name, id in pairs(johto.story.vars) do story.vars[name] = JOHTO_VARS + id end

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
  Player = {}, Multichoice = { LISTS = {} },
  TextIR = { fromAscii = function(text) return text end },
}
local Second, options = Kit.module("SecondRegion"), { levelScaling = "bosses", wildScaling = "off" }
local scaling = { exports = {
  option = function(key) return options[key] end, setOption = function(key, value) options[key] = value end,
} }
local function find(id) return id == "adv_scaling" and scaling or nil end
local badgesRaise, isLocked = false, false
local levels = { isRaised = function() return badgesRaise end, isLocked = function() return isLocked end }
local ROWS = { kantoRow, { region = johto, story = story } }
local voyage = Voyage.new(engine, Shores, ROWS, function() return Second.news(find, levels) end)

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
t.check(not voyage:hasSailed(), "and it was not made")
voyage:sail({}, KANTO, HOENN)
t.check(voyage:hasSailed(), "it was")
t.check(voyage:cameTo("hoenn", "hoenn") and not voyage:cameTo("kanto", "hoenn"), "Hoenn is not where the story began")
for _, shore in ipairs(Shores) do
  t.check(voyage:badges(shore) == 0 and voyage:canSail(shore, shore.harbour), "from any pier: " .. shore.name)
end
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
voyage:sail({}, KANTO, HOENN)
t.check(store.vars[0x4084] == 6 and store.vars[0x2FF10] == 0 and rested == nil, "the second trip changes nothing")
giveBadges(store, 0x867, 3)
voyage:sail({}, KANTO, HOENN)
t.equal(warped.map, "EM_SLATEPORT_CITY", "with three badges there, the pier")

-- Once the pier is open and the player knows the way there, nobody waits on the landing.
local space = { objectVisible = function(person) return not engine.Space.store.flags[person.flag] end }
voyage:installMove(space)
local function waits(shore) return space.objectVisible({ flag = shore.own.noBoat }) end
t.check(waits(HOENN), "three badges, but Slateport City was never seen: the way back stays")
store.flags[0x877] = true
t.check(not waits(HOENN), "seen: the boat is at the pier only")
t.check(voyage:hasSailed(), "and the trip is not forgotten")
t.check(space.objectVisible({ flag = 0x2F12 }) and space.objectVisible({ flag = 0 }), "nobody else goes")
store = newGame(0)
voyage:sail({}, KANTO, HOENN)
t.check(waits(HOENN), "with no badges the boat waits on the landing")
store.flags[0x877] = true
t.check(not waits(HOENN), "and once Slateport City is seen, only at its pier")
voyage:sail({}, KANTO, HOENN)
t.equal(warped.map, "EM_SLATEPORT_CITY", "where it goes then, with no badges")
store = newGame(0)
voyage:sail({}, KANTO, JOHTO)
giveBadges(store, JOHTO_FLAGS + 0x100, 3)
t.check(waits(JOHTO), "in Johto the odd tree still closes the way to Olivine City")
store.flags[story.flags.TREE_FELL] = true
t.check(not waits(JOHTO), "until it falls")
voyage:sail({}, JOHTO, KANTO)
t.check(waits(KANTO), "Vermilion City was not seen yet")
store.flags[KANTO_FLAGS + 0x895] = true
t.check(not waits(KANTO), "once it is, the landing is empty")

-- A girl: hers is the house next door.
store = newGame(1)
voyage:sail({}, KANTO, HOENN)
t.check(store.flags[0x2E0] and not store.flags[0x2DF] and store.vars[0x4082] == 2 and not store.vars[0x408C],
  "the neighbour is Brendan")
t.check(store.flags[0x2F9] and store.flags[0x2FA], "both trucks are gone all the same")

-- From Hoenn to Kanto.
store = newGame(0)
store.vars[0x4084] = 5
voyage:sail({}, HOENN, KANTO)
t.check(warped.map == "FR_PALLET_TOWN" and warped.from == 8 and warped.to == 0, "east, to Pallet Town")
t.check(store.vars[KANTO_VARS + 0x4055] == 6 and store.flags[KANTO_FLAGS + 0x258], "Kanto's story after its opening")
t.check(store.flags[KANTO_FLAGS + 0x2B] == false and rested == 1001, "Oak is in his lab, and home is the place to rest")

-- To Johto and from it: which way, and what is left there.
store = newGame(0)
for _, name in ipairs(johto.story.start) do store.flags[story.flags[name]] = true end
voyage:sail({}, KANTO, JOHTO)
t.check(warped.map == "JO_NEW_BARK_TOWN" and warped.from == 0 and warped.to == 8, "west from Kanto, to New Bark Town")
t.check(store.vars[ELM] == 5 and rested == 2001, "Elm's errand is done, and Cherrygrove is the place to rest")
t.check(store.flags[story.flags.SILVER_GONE] and not store.flags[story.flags.FRIEND_OUTSIDE], "nobody waits for it")
t.check(store.flags[0x2F31] == false and store.flags[0x2F32] == false and store.vars[0x2FF30] == 1, "Elm waits there")
voyage:chosen(JOHTO, "grass")
t.check(store.flags[story.flags.FIRE_TAKEN] and not store.flags[story.flags.GRASS_TAKEN], "Silver took what beats it")
voyage:chosen(KANTO, "grass")
t.equal(voyage:badges(JOHTO), 0, "no badges yet")
giveBadges(store, JOHTO_FLAGS + 0x100, 3)
voyage:sail({}, HOENN, JOHTO)
t.check(warped.map == "JO_OLIVINE_CITY" and warped.from == 8, "east from Hoenn, and to the pier with three badges")
voyage:sail({}, JOHTO, HOENN)
t.check(warped.map == "EM_ROUTE104" and warped.from == 0, "west to Hoenn")
voyage:sail({}, JOHTO, KANTO)
t.check(warped.map == "FR_PALLET_TOWN" and warped.from == 8, "east to Kanto")
store.vars[ELM] = 2
voyage:sail({}, KANTO, JOHTO)
t.equal(store.vars[ELM], 2, "a story that began in Johto is left as it is")

-- Every name of a shore is one of its game, and the numbers are its own.
local taken = {}
for _, shore in ipairs(Shores) do
  for _, isGirl in ipairs({ false, true }) do
    Kit.module("Arrival").apply(shore.after, voyage.ids[shore], Flags.newStore(), isGirl)
  end
  for _, id in pairs(shore.own) do
    t.check(not taken[id], shore.name .. "'s numbers are its own")
    taken[id] = true
  end
end

-- A save from before the boat gets it when it is read.
local flags = { loadInto = function(into) into.flags[1] = true return into end }
voyage:installSeed(flags)
local old = flags.loadInto(Flags.newStore(), {})
t.check(old.flags[1] and old.flags[0x2F01] and old.flags[0x2F11], "nobody is on the landings of an old save")
old.flags[0x2F01] = false
t.equal(flags.loadInto(old, {}).flags[0x2F01], false, "who came by boat still finds it")

-- MOM is outside only while she waits with the RUNNING SHOES, in a save of
-- before the boat left her inside too.
local littleroot = voyage.ids[HOENN].var("VAR_LITTLEROOT_TOWN_STATE")
local momInside = voyage.ids[HOENN].flag("FLAG_HIDE_LITTLEROOT_TOWN_MOM_OUTSIDE")
for state = 0, 4 do
  local save = Flags.newStore()
  save.vars[littleroot] = state
  t.equal(flags.loadInto(save, {}).flags[momInside] == true, state == 4, "MOM outside, with the town at " .. state)
end
for _, isGirl in ipairs({ false, true }) do
  local arrived = Flags.newStore()
  Kit.module("Arrival").apply(HOENN.after, voyage.ids[HOENN], arrived, isGirl)
  t.check(arrived.flags[momInside], "whoever comes by boat finds the door free")
end

-- The scenes: every step leads somewhere.
bundle.scripts.first = { { op = "end" } }
local limits = false
Scenes.install(engine, voyage, KANTO, maps, function() return "first" end,
  function(shore) return limits and "Up to Lv. 20 in " .. shore.name end)
local count = 0
for key, rows in pairs(bundle.scripts) do
  count = count + 1
  t.check(({ ["end"] = 1, ["return"] = 1, ["goto"] = 1 })[rows[#rows].op], key .. " ends")
  for at, row in ipairs(rows) do
    if row.op == "goto_if" or row.op == "goto" or row.op == "call" then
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
t.equal(count, 6 * 13 + 3 * 4 + 1, "a captain in six places, three professors, their news of two kinds and their gift")

-- The captain's lists.
local function listOf(key)
  for _, row in ipairs(bundle.scripts[key]) do
    if row.op == "multichoice" then return table.concat(engine.Multichoice.LISTS[row[3]].labels, " ") end
  end
end
t.equal(listOf("sea:KANTO:harbour:talk"), "HOENN JOHTO STAY HERE", "where to, from Kanto")
t.equal(listOf("sea:JOHTO:landing:talk"), "KANTO HOENN STAY HERE", "and from Johto")

-- Whether the captain says first that the boat does not go to the pier.
local function warns(key)
  local _, answer = engine.Natives.ALLOW["special:" .. bundle.scripts[key][4][2]]()
  return answer
end
for _, there in ipairs({ HOENN, JOHTO }) do
  t.equal(warns("sea:KANTO:harbour:to:" .. there.name) == 1, voyage:destination(there) == there.landing,
    "a word before landing in " .. there.name)
end

-- And how high the levels go, when there is a limit.
local pier = "sea:KANTO:harbour:"
local function tells()
  return select(2, engine.Natives.ALLOW["special:" .. bundle.scripts[pier .. "to:HOENN"][1][2]]())
end
t.equal(tells(), 0, "nothing to say of the levels")
limits = true
t.equal(tells() .. bundle.text[pier .. "limit:HOENN"], "1Up to Lv. 20 in HOENN", "the words of that moment")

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
isLocked = true
t.equal(news(), 0, "with FRESH START they do not")
for id, events in pairs(bundle.events) do
  local lands = id == KANTO.landing.map or id == HOENN.landing.map or id == JOHTO.landing.map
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
