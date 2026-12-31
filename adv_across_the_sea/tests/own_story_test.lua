-- The people, words, doors and rooms of the region written here: that each
-- place of Johto holds together, and what becomes of its steps.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local firered, emerald = Kit.constants()
local Johto, Doorways = Kit.module("Johto"), Kit.module("Doorways")
local OwnScripts, OwnEvents, OwnTrainers = Kit.module("OwnScripts"), Kit.module("OwnEvents"), Kit.module("OwnTrainers")
local OwnImport, OwnPictures, OwnStory = Kit.module("OwnImport"), Kit.module("OwnPictures"), Kit.module("OwnStory")
local FruitTrees = Kit.module("FruitTrees")
local OwnCalendar, OwnWilds = Kit.module("OwnCalendar"), Kit.module("OwnWilds")
local RegionWarps = Kit.module("RegionWarps")
local RegionRanges, kanto = Kit.module("RegionRanges"), Kit.kanto()
local LONGEST = 38 -- letters of a line in the box

-- Whose a number is.
t.check(RegionRanges.owns(kanto, "sprites", kanto.sprites), "a region's first number is its own")
t.check(RegionRanges.owns(kanto, "sprites", tostring(kanto.sprites + 9)), "also written in a path")
t.check(not RegionRanges.owns(kanto, "sprites", Johto.sprites + 1), "Johto's people are not Kanto's")
t.check(not RegionRanges.owns(kanto, "trainers", Johto.trainers + 1), "nor its trainers")
t.check(not RegionRanges.owns(Johto, "trainers", Kit.module("Mapmaker").OWN.trainer), "the mapmaker is of no region")
t.check(not RegionRanges.owns(Johto, "sprites", nil), "no number is nobody's")

-- The doors.
local byId = {}
for _, place in ipairs(Johto.places) do byId[place.id] = place end
for _, place in ipairs(Kit.module("Homes").places) do byId[place.id] = place end -- a door of Route 40 leads there
local TALL, SURF = 0x18, Kit.module("MapGrid").SURF -- tall grass is walked too
local function isOpen(blocks, x, y, swims)
  local coll = blocks:cell(x, y).coll
  if swims then return coll == SURF end
  return coll == 0 or coll == TALL
end
local function around(blocks, x, y, swims)
  for _, step in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
    local cx, cy = x + step[1], y + step[2]
    if cx >= 0 and cy >= 0 and cx < blocks.grid.width and cy < blocks.grid.height
      and isOpen(blocks, cx, cy, swims) then return true end
  end
end
local import = OwnImport.new(Johto, Kit.module("MapThings"), nil, nil)

local function checkDoors(place, blocks)
  for i, door in ipairs(place.doors) do
    local what = place.id .. " door " .. i
    if door.across then goto next end -- to a map of the player's own game
    local back = byId[door.to] and byId[door.to].doors[door.at]
    local here = back and (back.to == place.id or back.to == place.sameAs)
    t.check((here or back and back.lift) and (door.aside or door.lift or back.at == i), what .. " leads back")
    local cell = blocks and blocks:cell(door[1], door[2])
    local does = cell and cell.coll .. " " .. cell.behavior
    if cell then t.equal(does, "0 " .. Doorways.WAYS[door[3]], what .. " is walked into") end
    ::next::
  end
end

-- Whoever and whatever can be talked to, read or picked up.
local function checkReached(place, blocks)
  for i, sign in ipairs(place.signs) do
    t.check(around(blocks, sign[1], sign[2]), place.id .. " sign " .. i .. " can be reached")
  end
  for _, person in ipairs(place.people or {}) do
    local what = ("%s %s at %d,%d"):format(place.id, person[1], person[2], person[3])
    local swims = person.floats or person[1]:find("_WATER$")
    t.check(around(blocks, person[2], person[3], swims), what .. " can be reached")
    local onTable = person[1]:find("ITEM_BALL") and not person.found
    t.check(onTable or isOpen(blocks, person[2], person[3], swims), what .. " stands on open ground")
  end
end

-- What is next to a map leads back, as far the other way.
local OPPOSITE = { north = "south", south = "north", east = "west", west = "east" }
local function checkConnections(place)
  for _, side in ipairs(place.connections or {}) do
    local found
    for _, back in ipairs(byId[side.map] and byId[side.map].connections or {}) do
      found = found or back.map == place.id and back.dir == OPPOSITE[side.dir] and back.offset == -side.offset
    end
    t.check(found, place.id .. " joins " .. side.map .. " and back")
  end
end

for _, place in ipairs(Johto.places) do
  local blocks = import.blocks[place.id]
  checkDoors(place, blocks)
  checkConnections(place)
  if blocks then checkReached(place, blocks) end
end

-- Everything that is said, by the real writer.
local function numbered(list, first)
  local out = {}
  for name, id in pairs(list) do out[name] = first + id end
  return out
end
local function numbers(list)
  local ids = {}
  for i, row in ipairs(list) do ids[row.id] = i end
  return ids
end
local function numbersOf(...)
  local out, last = {}, 0
  for _, list in ipairs({ ... }) do
    for _, name in ipairs(list) do last = last + 1 out[name] = last end
  end
  return out
end
local takesBack
local backs = {}
for _, person in ipairs(Kit.module("PhoneTrainers").johto) do backs[person.trainer] = true end
local function shared(name) return Kit.module("OwnStory").COMMON[name] or emerald.flags.byName[name] end
local names = { flags = setmetatable(numbered(Johto.story.flags, Johto.flags),
    { __index = function(_, name) return shared(name) end }),
  vars = numbered(Johto.story.vars, Johto.vars), firstVar = Johto.vars, firstList = Johto.lists,
  fights = numbered(numbers(Johto.story.fights), Johto.specials),
  trainers = numbered(numbers(Johto.story.fights), Johto.trainers),
  items = setmetatable(Kit.module("JohtoItems").numbers(), { __index = emerald.items.byName }),
  species = emerald.species.byName,
  songs = emerald.songs.byName, specials = emerald.specials.byName,
  own = numbersOf(OwnCalendar.NAMES, Kit.module("BugContest").NAMES, Kit.module("OddWilds").NAMES,
    Kit.module("OddEgg").NAMES, Kit.module("BugsysMachine").NAMES, Kit.module("KenyaLetter").NAMES,
    Kit.module("OwnLeague").NAMES, Kit.module("Haircuts").NAMES, FruitTrees.NAMES, Kit.module("ElmsTable").NAMES,
    Kit.module("RuinSecrets").NAMES, Kit.module("LaprasSong").NAMES,
    Kit.module("KurtsWork").NAMES, Kit.module("CornerPrizes").NAMES, Kit.module("CornerFlip").NAMES,
    Kit.module("JohtoTrades").NAMES, Kit.module("TrainRide").NAMES, Kit.module("SilverPass").NAMES,
    Kit.module("SilverWeek").NAMES, Kit.module("LuckyNumber").NAMES, Kit.module("BuenaShow").NAMES,
    Kit.module("GsBall").NAMES, Kit.module("StoreLift").NAMES, Kit.module("HoleDrop").NAMES,
    Kit.module("BoulderShow").NAMES, Kit.module("OwnSounds").NAMES, Kit.module("DragonGift").NAMES),
  scriptOf = function(map, number) return map .. ":" .. number end,
  signOf = function(map, number) return map .. ":sign" .. number end,
  obstacle = function(who) return Kit.module("OwnObstacles").KINDS[who] and "FR_" .. who end,
  comesBack = function(id) return backs[id] end,
  takesBack = function(...) return takesBack(...) end,
  marts = {}, mapNumber = function(id) return Johto.mapGroups, RegionWarps.numberOf(Johto, id) end,
  gives = function(kind) return { { op = "gives", kind } } end }
function names.fightOf(id) return Johto.story.fights[numbers(Johto.story.fights)[id]] end
local before = {}
function takesBack(id, flag, was) before[id .. " " .. flag] = was end
for name in pairs(Johto.story.marts) do names.marts[name] = "johto:mart:" .. name end
local out = { scripts = {}, texts = {}, elsewhere = {} }
local writer = OwnScripts.new(names, out)
local pictures = OwnPictures.new(Johto.drawn, Johto.sprites)
local function sprite(who)
  if who == FruitTrees.WHO then return emerald.event_objects.byName[FruitTrees.PICTURE], "johto" end
  local own = pictures.numbers[who]
  if own then return Johto.sprites + own, "johto" end
  return kanto.sprites + assert(firered.event_objects.byName[who], who), kanto.id
end
local events = {}
for _, place in ipairs(Johto.places) do events[place.id] = OwnEvents.of(Johto, place, writer, sprite, {}) end
for key, words in pairs(out.elsewhere) do
  Kit.fits(t, words, key)
  t.check(out.texts[key], key .. " has its own words, too")
end
-- Those of Johto who are on Kanto's maps, where there are five people already.
for _, visit in ipairs(Johto.visits) do
  local there = { objects = {}, bgEvents = {} }
  for i = 1, 5 do there.objects[i] = { scriptKey = "theirs" .. i } end
  events[visit.id] = there
end
Kit.module("OwnVisits").add(Johto, events, writer, sprite)
local copycat, club = events[Johto.visits[1].id], events[Johto.visits[2].id]
t.equal(copycat.objects[4].scriptKey .. " " .. copycat.objects[3].scriptKey,
  "johto:" .. Johto.visits[1].id .. ":instead4 theirs3", "the COPYCAT has something else to say, and nobody else")
t.equal(#copycat.objects .. " " .. #club.objects .. " " .. club.objects[6].localId, "5 6 6", "and there is one more")
for key, words in pairs(out.texts) do
  for line in (words:gsub("\\[pl]", "\n") .. "\n"):gmatch("(.-)\n") do
    -- {PLAYER} is up to seven letters, as long as the word.
    t.check(#line:gsub("[\128-\191]", ""):gsub("[{}]", "") <= LONGEST, key .. " fits the box: " .. line)
  end
end
for key, rows in pairs(out.scripts) do
  for _, row in ipairs(rows) do
    t.check(not (row.op == "goto" or row.op == "goto_if") or out.scripts[row.target]
      or row.target:find("^FR_"), key .. " goes on somewhere")
  end
  local last = rows[#rows].op
  t.check(last == "end" or last == "goto" or last == "return", key .. " ends")
end
local town, city = events.JO_NEW_BARK_TOWN, events.JO_CHERRYGROVE_CITY
t.equal(town.objects[1].graphicsId .. " " .. town.objects[1].region, "30002 johto", "Silver is one of ours")
t.equal(town.objects[2].region, "kanto", "a neighbour is FireRed's")
t.equal(town.objects[1].flag, 0x3001, "and leaves with his flag")
t.equal(#town.coordEvents, 8, "nobody goes into the grass without a POKéMON, on any row of the road")
t.equal(#city.coordEvents, 4, "Silver and the guide wait on every row of theirs")
t.equal(#events.JO_CHERRYGROVE_CENTER.coordEvents, 0, "nothing happens by itself in a CENTER")
t.equal(events.JO_ELMS_LAB.mapScripts.onFrame[2].value, 0, "Elm begins when the laboratory is entered")

-- A battle that a scene begins says something also when it is lost.
local function battles(steps, found)
  for _, step in pairs(type(steps) == "table" and steps or {}) do
    if type(step) == "table" then
      if step[1] == "fight" then found[step[2]] = true end
      battles(step, found)
    end
  end
  return found
end
for name in pairs(battles(Johto.places, {})) do
  local one = names.fightOf(name)
  t.check(one.texts.victory, name .. " says something to who loses")
  local other = one.beside and names.fightOf(one.beside)
  t.check(not other or other.texts.victory and #one.party <= 3 and #other.party <= 3,
    name .. " and who is beside them bring all their POKéMON")
  t.check(not one.ally or names.fightOf(one.ally), "and the player's friend is known")
end

-- Steps, one by one.
local rows = out.scripts[writer:scene("x", { elm = 4 }, { { "walk", "elm", "!", "look left", "up" }, { "stop" } })]
t.equal(rows[3].op .. " " .. rows[3].localId .. " " .. table.concat(rows[3].movement, ","),
  "applymovement 4 98,2,17,254", "a walk")
local ok, why = pcall(writer.scene, writer, "x", {}, { { "walk", "nobody", "up" } })
t.check(not ok and why:find("nobody", 1, true), "somebody who is not there is told")
ok, why = pcall(writer.scene, writer, "x", {}, { { "jump" } })
t.check(not ok and why:find("jump", 1, true), "and a step that means nothing")

-- The drawings.
t.equal(#pictures:walk("elm"), 16 * 32 * 9 * 4, "nine frames of Elm")
t.equal(#pictures:front("silver"), 64 * 64 * 4, "Silver in battle")
t.check(pictures:exists("gba/ow/1.rgba") and pictures:exists("gba/ow/2.meta"), "by their number")
t.check(pictures:exists("gba/trainers/front/2.rgba") and not pictures:exists("gba/trainers/front/1.rgba"),
  "Elm has no picture in battle")
t.check(not pictures:exists("gba/ow/99.rgba"), "a number with nobody is not there")

-- The battle: the one that beats the player's.
local kinds = { YOUNGSTER = kanto.trainers + 89, ["BUG CATCHER"] = kanto.trainers + 102,
  ["BLACK BELT"] = kanto.trainers + 200, ["BIRD KEEPER"] = kanto.trainers + 201, LEADER = kanto.trainers + 414,
  PICNICKER = kanto.trainers + 202, CAMPER = kanto.trainers + 203, FISHERMAN = kanto.trainers + 204,
  HIKER = kanto.trainers + 205, ["POKéMANIAC"] = kanto.trainers + 206, BURGLAR = kanto.trainers + 207,
  ["TEAM ROCKET"] = kanto.trainers + 208, TWINS = kanto.trainers + 209, GENTLEMAN = kanto.trainers + 210,
  LASS = kanto.trainers + 211, BEAUTY = kanto.trainers + 212, JUGGLER = kanto.trainers + 213,
  PSYCHIC = kanto.trainers + 214,
  CHANNELER = kanto.trainers + 215, SAILOR = kanto.trainers + 216, ["SWIMMER♂"] = kanto.trainers + 217,
  ["SWIMMER♀"] = kanto.trainers + 218, COOLTRAINER = kanto.trainers + 219, SCIENTIST = kanto.trainers + 220,
  ["YOUNG COUPLE"] = kanto.trainers + 221, ["SIS AND BRO"] = kanto.trainers + 222,
  ["CRUSH KIN"] = kanto.trainers + 223, ["COOL COUPLE"] = kanto.trainers + 224,
  ["ELITE FOUR"] = kanto.trainers + 410, CHAMPION = kanto.trainers + 438 }
local pack = { trainers = { [5] = { className = "YOUNGSTER" } } }
for name, id in pairs(kinds) do pack.trainers[id] = { className = name, pic = id } end
for i, name in ipairs({ "TEAM ROCKET", "COOLTRAINER" }) do
  pack.trainers[kanto.trainers + 300 + i] = { className = name, pic = kanto.trainers + 300 + i }
end
for i, name in ipairs({ "KOGA", "BRUNO", "LANCE" }) do
  pack.trainers[kanto.trainers + 410 + i] = { className = "ELITE FOUR", name = name, pic = 500 + i }
end
local store = { flags = {}, vars = {} }
local engine = { Constants = { of = function() return emerald end }, GameVersion = { get = function() end },
  Space = { store = store }, Trainers = { pack = function() return pack end }, Natives = { ALLOW = {} } }
local firsts = { grass = 152, fire = 155, water = 158 }
local trainers = OwnTrainers.new(Johto, engine, firsts, function() return 30002 end, kanto)
trainers:install()
t.equal(pack.trainers[12001].name, "???", "nobody knows his name yet")
t.equal(pack.trainers[12002].pic, kinds.YOUNGSTER, "JOEY is like Kanto's first of his kind")
t.equal(trainers:like("TEAM ROCKET", true).pic, kanto.trainers + 301, "a woman has another picture")
local _, bruno = trainers:named("bruno")
t.equal(pack.trainers[Johto.trainers + bruno].pic, 502, "BRUNO is seen as in Kanto")
for kind, against in pairs({ [0] = 155, 158, 152 }) do
  store.vars[Johto.vars + Johto.story.vars.STARTER] = kind
  t.equal(trainers:party(Johto.story.fights[1])[1].species, against, "against type " .. kind)
end
local _, second = trainers:named("silver2")
t.equal(pack.trainers[Johto.trainers + second].party[3].species, 156, "Silver's has grown when he is met again")

-- Losing: only the first battle with Silver goes on.
local AZALEA = Johto.flags + Johto.story.flags.SILVER_OFF_AZALEA
t.equal(before["silver2 " .. AZALEA], true, "Silver is not in AZALEA TOWN before he comes")
local lost
engine.TextIR = { fromAscii = function(words) return words end }
engine.Natives.awaitState = function() end
engine.Trainers.foeFromId = function(id) return id end
engine.Flags = { setVar = function() end, setFlag = function(_, _, flag, on) store.flags[flag] = on or nil end }
local adapters = { startTrainerBattle = function(_, done, options) lost = options; done("lose") end }
trainers:takesBack("silver2", AZALEA, true)
trainers:fight(second, {}, adapters)
t.check(not lost.noWhiteout and lost.rivalFlags == 0 and store.flags[AZALEA], "he is hidden again, and waits")
trainers:fight(1, {}, adapters)
t.check(lost.noWhiteout and lost.rivalFlags == 1, "the first one goes on")
store.flags[AZALEA] = nil

-- A step to another place, by numbers that lead back to it.
local catalog = { mapIdFor = function() return "elsewhere" end }
RegionWarps.install(Johto, RegionWarps.written(Johto), catalog)
rows = out.scripts[writer:scene("x", {}, { { "go", "JO_KURTS_HOUSE", 4, 5 } })]
t.equal(catalog.mapIdFor(rows[3][1], rows[3][2]) .. " " .. rows[3][4] .. "," .. rows[3][5], "JO_KURTS_HOUSE 4,5",
  "it goes to KURT's house")
t.equal(catalog.mapIdFor(0, 1), "elsewhere", "and other numbers are not Johto's")

-- A save that has not met Johto.
local story = OwnStory.new(Johto, engine, trainers, pictures, {}, firsts)
story:seed(store)
t.check(store.flags[0x3002] and store.flags[0x3007] and not store.flags[0x3001], "Silver waits at the window")
store.flags[0x3002] = nil
story:seed(store)
t.equal(store.flags[0x3002], nil, "and it is done once")

-- Those who are met by their eyes, and what lies around.
local road = events.JO_ROUTE_30
local joey, ball, hidden
for _, person in ipairs(road.objects) do
  if person.flag == names.flags.ROAD_BUSY then joey = joey or person end
  if person.flag == names.flags.ROUTE_30_ANTIDOTE then ball = person end
end
for _, sign in ipairs(road.bgEvents) do hidden = hidden or sign.type == "hidden_item" and sign end
local fight = out.scripts[joey.scriptKey][1]
t.equal(fight.op .. " " .. fight.trainer, "trainerbattle 12002", "JOEY looks for a fight")
local twins = {}
for _, person in ipairs(events.JO_ROUTE_37.objects) do
  local row = out.scripts[person.scriptKey] and out.scripts[person.scriptKey][1]
  if row and row.op == "trainerbattle" and row.type == 4 then twins[#twins + 1] = row end
end
t.equal(#twins, 2, "the TWINS fight two against two")
t.check(twins[1].trainer == twins[2].trainer and twins[1].notEnoughText, "as one, who asks for two POKéMON")
t.check(pack.trainers[twins[1].trainer].doubleBattle, "and is known as a double battle")
t.check(not pack.trainers[12002].doubleBattle, "which JOEY is not")
t.equal(out.scripts[ball.scriptKey][1][2], emerald.items.byName.ITEM_ANTIDOTE, "a ball on the ground")

-- The day, and trees that grow something every day.
local asked, now = {}, 1766750400 -- a Friday, at noon
local vars = {}
local seen = { STAGE_BERRIES = 5, STAGE_TALLER = 3, peek = function(_, id) return "Hoenn's " .. id end,
  water = function() return true end }
local clock = { BerryTrees = seen, Objects = { _byId = {} }, Constants = engine.Constants,
  GameVersion = engine.GameVersion, Natives = { ALLOW = {} }, Space = {}, Flags = {
  getVar = function(_, _, id) return vars[id] or 0 end, setVar = function(_, _, id, value) vars[id] = value end } }
local function noon() return now end
local trees = FruitTrees.new(Johto, clock, noon)
trees:install()
local specials = OwnCalendar.install(Johto, clock, { trees }, noon)
function asked.special(name) clock.Natives.ALLOW["special:" .. specials[name]]({}) return vars[0x800D] end
t.equal(asked.special("weekday"), os.date("*t", now).wday, "the day of the week")
vars[0x8004] = Johto.story.vars.TREE_ROUTE_30
t.equal(asked.special("treeRipe"), 1, "a tree nobody has touched has something")
local cheri = Johto.vars + Johto.story.vars.TREE_ROUTE_30
local shown = { berryTree = { id = cheri, init = true } }
clock.Objects._byId[1] = shown
t.equal(seen.peek(nil, cheri).berry .. " " .. seen.peek(nil, cheri).stage, "1 5", "it is seen full of CHERI BERRIES")
asked.special("treePicked")
t.equal(asked.special("treeRipe"), 0, "and once picked, nothing")
t.equal(seen.peek(nil, cheri).stage, 3, "it is seen without any")
t.equal(shown.berryTree.init, nil, "from that moment")
t.equal(seen.water(cheri), false, "and watering does nothing")
t.equal(seen.peek(nil, 2) .. tostring(seen.water(2)), "Hoenn's 2true", "Hoenn's are as they were")
for _, person in ipairs(road.objects) do
  if person.berryTreeId == cheri then shown.person = person end
end
t.equal(shown.person.movementType, emerald.movement.byName.MOVEMENT_TYPE_BERRY_TREE_GROWTH, "the engine draws it")
now = now + 86400
t.equal(asked.special("treeRipe"), 1, "until the next day")

-- What lives in the grass, by the hour.
local tables = { _tables = {}, _encounterTypes = {}, ensureLoaded = function() end }
function tables.installEncounterTypes(types) tables.types = types end
local hour = 12
local wilds = OwnWilds.new(Johto, { Encounters = tables, Constants = engine.Constants,
  GameVersion = engine.GameVersion }, function() return hour end)
wilds:install(import.blocks)
local function first(map) return tables._tables[map].land.slots[1].species end
local byDay = first("JO_ROUTE_29")
hour = 22
wilds:refresh()
t.check(byDay ~= first("JO_ROUTE_29"), "others come out at night")
-- What other mods are told of the hours.
hour = 6
local ilex, oddish = wilds:hours("JO_ILEX_FOREST"), emerald.species.byName.SPECIES_ODDISH
local function has(part)
  for _, slot in ipairs(ilex.tables[part].land.slots) do if slot.species == oddish then return true end end
  return false
end
t.equal(table.concat(ilex.parts, " "), "morning day night", "ILEX FOREST has three lists")
t.check(has("night") and not has("morning") and not has("day"), "with ODDISH only in the night's")
t.equal(ilex.now, "morning", "and it is the morning")
t.equal(tables._tables.JO_ILEX_FOREST.land.slots[1].species, ilex.tables.morning.land.slots[1].species,
  "whose table is the one played with, as asking also puts the hour's")
t.equal(wilds:hours("JO_SLOWPOKE_WELL_B1F"), nil, "nothing where it is the same all day")
t.equal(wilds:hours("EM_ROUTE101"), nil, "nor on a map of another region")
local plain = 0
for map in pairs(Johto.wilds) do
  local own = wilds:hours(map)
  if own and #own.parts == 2 then
    plain = plain + 1
    t.equal(own.now, "day", map .. " has no morning of its own")
  end
end
t.check(plain > 0, "a morning like the day is not told apart")
-- On how many kinds of block of a map they come out on land.
local function landOf(map)
  local count = 0
  for _, kind in pairs(tables.types[Johto.tag .. map]) do if kind == 1 then count = count + 1 end end
  return count
end
for map, wild in pairs(Johto.wilds) do
  t.check(byId[map], map .. " is a map")
  if wild.morning then t.check(landOf(map) > 0, map .. " has where to meet those of the land") end
  if wild.water then t.check(wild.fishing and wild.fishing.day and wild.fishing.night, map .. ": a rod works") end
  if wild.day then t.check(next(tables.types[Johto.tag .. map]), map .. " has where to meet them") end
  t.check(not wild.morning or wild.night, map .. " has somebody at night, too")
  -- Emerald looks at what is walked on: without this nobody comes out.
  local blocks = wild.inside and import.blocks[map]
  for number, behavior in pairs(blocks and blocks:behaviors() or {}) do
    t.check(number == 0 or behavior ~= 0, map .. ": its floor is one where they live")
  end
end
t.equal(tables._tables.JO_NATIONAL_PARK_CONTEST.land.slots[9].species, emerald.species.byName.SPECIES_SCYTHER,
  "twelve rows are the twelve slots")
-- Whoever has a rod takes something out wherever there is water.
local WET, unfished = 2, { JO_NATIONAL_PARK_CONTEST = true } -- there one only looks for bugs
for _, place in ipairs(Johto.places) do
  local isWet = false
  for _, kind in pairs(tables.types[Johto.tag .. place.id] or {}) do isWet = isWet or kind == WET end
  if isWet and not unfished[place.id] and not Johto.wilds[place.id].fishing then unfished[#unfished + 1] = place.id end
end
t.equal(table.concat(unfished, " "), "", "no water without fish")
local _, tall = byId.JO_ROUTE_36.grid:gsub("g", "")
t.equal(tall, 20, "Route 36 has its two patches of tall grass")
t.finish()
