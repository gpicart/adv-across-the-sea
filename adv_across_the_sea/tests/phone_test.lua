-- The POKéPAD's PHONE without the game: its pages and cursor, who can be
-- called, and what they say.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PhoneBook, PhoneWords = Kit.module("PhoneBook"), Kit.module("PhoneWords")
local PhoneContacts, PhoneHoenn = Kit.module("PhoneContacts"), Kit.module("PhoneHoenn")
local PhoneTabs, ROWS = Kit.module("PhoneTabs"), { tab = 6, road = 2 }
local PhoneScene, Johto = Kit.module("PhoneScene"), Kit.module("Johto")
local MapmakerRoad, Phone = Kit.module("MapmakerRoad"), Kit.module("Phone")

local function people(count)
  local out = {}
  for number = 1, count do out[number] = { name = tostring(number) } end
  return out
end

-- The book.
local pages = {
  { id = "kanto", name = "KANTO", contacts = people(3) }, { id = "hoenn", name = "HOENN", contacts = people(20) },
  { id = "johto", name = "JOHTO", contacts = {} },
}
local book = PhoneBook.new(pages, ROWS, "hoenn")
local function at() local view = book:view(); return ("%s %d %d"):format(view.region, view.chosen, view.top) end
t.equal(at(), "HOENN 1 0", "it opens on the region the player is in")
t.equal(book:view().regions, 2, "a region with nobody has no page")
for _ = 1, 5 do book:move(1) end
t.equal(at(), "HOENN 6 0", "the last one that fits")
book:move(1)
t.equal(at(), "HOENN 7 1", "the next one scrolls")
book:move(-1)
t.equal(at(), "HOENN 6 1", "and going back does not until it has to")
for _ = 1, 5 do book:move(-1) end
t.equal(at(), "HOENN 1 0", "up to the first")
t.equal(book:move(-1, true), false, "a held button stops at the end")
t.check(book:move(-1), "a new press goes round")
t.equal(at(), "HOENN 20 14", "to the last")
t.check(book:turn(1), "R turns the page")
t.equal(at(), "KANTO 1 0", "past the empty one")
book:turn(-1)
t.equal(at(), "HOENN 20 14", "each page keeps its cursor")
book:refresh(function() return people(4) end)
t.equal(at(), "HOENN 4 0", "and stays inside when there are fewer")
t.equal(PhoneBook.new(pages, ROWS, "johto"):view().region, "KANTO", "where nobody is known, the first page")
local first, second = { id = "a" }, { id = "b" }
local moved = PhoneBook.new({ { id = "a", name = "A", contacts = { first, second } } }, ROWS)
moved:refresh(function() return { second, first } end)
t.equal(moved:view().chosen, 2, "the cursor follows who it was on")
local alone = PhoneBook.new({ { id = "a", name = "A", contacts = people(1) } }, ROWS)
t.check(not alone:move(1) and not alone:turn(1), "one contact alone stays")

-- The tabs, and a road that is opened.
local function trainer(name, road, mark)
  return { id = name, name = name, road = road, mark = mark, spot = { map = road, trainer = name } }
end
local function named(items)
  local out = {}
  for index, item in ipairs(items) do out[index] = item.name end
  return table.concat(out, " ")
end
local known = { { id = "mom", name = "MOM", mark = "news" }, { id = "atlas", name = "ATLAS", mark = "ready" },
  trainer("ANA", "ROUTE 3", "ask"), trainer("BEN", "ROUTE 3"), trainer("CAL", "ROUTE 9"),
  trainer("DOT", "ROUTE 3", "ready") }
local tabs = PhoneTabs.of(known)
t.equal(named(tabs.people), "MOM ATLAS", "those of the story")
t.equal(named(tabs.battle), "ATLAS DOT ANA", "who waits for a battle, and then who will ask for one")
t.equal(named(tabs.roads), "ROUTE 3 ROUTE 9", "the roads, once each")
local road = tabs.roads[1]
t.equal(named(road.contacts) .. " " .. road.mark .. " " .. road.note, "ANA BEN DOT ready 2 want to battle", "a road")
t.equal(#road.picture.spots, 3, "with where they are")
t.equal(tabs.roads[2].note, "1 TRAINER", "a quiet one")
t.equal(PhoneTabs.of({ known[3] }).roads[1].note, "1 wants to battle", "one alone")
local tabbed = PhoneBook.new({ { id = "a", name = "A", contacts = known } }, ROWS)
t.equal(tabbed:view().tab .. " " .. tabbed:contact().name, "people MOM", "it opens on the people")
t.check(not tabbed:open() and not tabbed:close(), "nobody of the story opens")
tabbed:turnTab(-1)
t.equal(tabbed:view().tab .. " " .. tabbed:item().name, "roads ROUTE 3", "the tabs go round")
t.equal(tabbed:contact(), nil, "a road cannot be called")
t.check(tabbed:open(), "but it opens")
tabbed:move(1)
tabbed:move(1)
t.equal(tabbed:view().road .. " " .. tabbed:contact().name .. tabbed:view().top, "ROUTE 3 DOT1", "with fewer rows")
tabbed:refresh(function() return { known[1], known[6], known[4] } end)
t.equal(tabbed:view().road .. " " .. tabbed:contact().name, "ROUTE 3 DOT", "after a call it is still open, on them")
t.check(tabbed:close() and tabbed:item().name == "ROUTE 3", "B goes back to the roads")
tabbed:open()
tabbed:turnTab(1)
t.equal(tabbed:view().tab .. tostring(tabbed:view().road), "peoplenil", "another tab closes it")
tabbed:turnTab(1)
tabbed:refresh(function() return { known[1] } end)
t.check(not tabbed:item() and not tabbed:contact() and not tabbed:move(1), "a tab with nobody")
tabbed:refresh(function() return known end)
t.equal(tabbed:contact().name, "ATLAS", "and they come back")

local function fits(words, what) Kit.fits(t, words, what) end
for region, rows in pairs(PhoneWords.mother) do
  for badges = 0, 8 do t.check(rows[badges], region .. "'s mother has words for " .. badges .. " badges") end
  for key, words in pairs(rows) do fits(words, region .. "'s mother " .. key) end
end
fits(PhoneWords.professor.count, "professor")
for _, row in ipairs(PhoneWords.professor) do fits(row.says, "professor " .. row.from) end
for key, row in pairs(PhoneWords.mapmaker) do fits(row.says, "mapmaker " .. key) end
local care = PhoneWords.dayCare
for _, key in ipairs({ "gives", "hello", "empty" }) do fits(care[key], "day care " .. key) end
for _, key in ipairs({ "same", "one", "many" }) do fits(care[key]:format("WWWWWWWWWW", 99), "day care " .. key) end
for _, row in ipairs(care.together) do fits(row.says, "day care " .. row.from) end
fits(care.egg:format("FOUR ISLAND"), "day care egg")
for _, meeting in ipairs(MapmakerRoad) do
  t.check(PhoneWords.mapmaker[meeting.id], "he says that he waits at " .. meeting.id)
end

-- Kanto's and Johto's contacts, on a save of our own.
local kept, badges, champion, met, began, beaten = {}, 0, false, nil, true, {}
local cared = {} -- the news of each DAY-CARE whose number is known
local dex = { seen = {}, caught = {} }
local engine = {
  Runtime = { getSession = function() return { dex = dex, name = "RED" } end },
  Dex = { isSeen = function(own, id) return own.seen[id] end, isCaught = function(own, id) return own.caught[id] end },
  TextIR = { fromAscii = function(words) return words end },
  MatchCall = { textCtx = function(session) return { playerName = session.name } end },
}
local function progress(name, size)
  return { name = name, dex = size, badges = function() return badges end, isChampion = function() return champion end,
    begun = function() return began end }
end
local isFriend, isHers = false, true
local mothers = { name = function() return isHers and "MOM" or "RED's MOM" end,
  words = function(_, _, own, elsewhere) return isHers and own or elsewhere or own end }
local contacts = PhoneContacts.new(engine, {
  save = { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end },
  progress = { kanto = progress("KANTO", 151), johto = progress("JOHTO", 251) },
  dayCares = { says = function(_, region, person)
    return cared[person.id] and { words = region, key = cared[person.id] }
  end },
  mothers = mothers, buena = { isFriend = function() return isFriend end, isDone = function() return false end,
    password = function() return "HONEY" end },
  mapmaker = function() return met end, trainers = { kanto = { contacts = function() return beaten end } },
})
local function names(region)
  local out = {}
  for _, one in ipairs(contacts:list(region)) do out[#out + 1] = one.name .. (one.mark and "!" or "") end
  return table.concat(out, " ")
end
t.equal(names("kanto"), "MOM! PROF. OAK!", "ATLAS has to be met first")
met = "drawing"
t.equal(names("johto"), "MOM! PROF. ELM! ATLAS", "and then he is on every page")
isFriend = true
t.equal(names("johto"), "MOM! PROF. ELM! ATLAS BUENA", "BUENA, for who filled her card")
t.check(contacts:list("johto")[4].call().ir:find("begins with H%."), "a hint of the PASSWORD")
isFriend = false
local mother = contacts:list("kanto")[1]
t.equal(mother.note, "Has news for you!", "news")
t.equal(mother.call().ir, PhoneWords.mother.kanto[0], "her words")
t.equal(names("kanto"), "MOM PROF. OAK! ATLAS", "once heard they are not news")
t.equal(contacts:list("kanto")[1].note, "PALLET TOWN", "where she is")
isHers = false
t.equal(contacts:list("kanto")[1].name, "RED's MOM", "somebody else's")
t.equal(contacts:list("kanto")[1].call().ir, PhoneWords.otherMother.kanto[0], "with other words")
isHers = true
badges = 1
t.equal(names("kanto"), "MOM! PROF. OAK! ATLAS", "a badge brings more")
champion = true
t.equal(contacts:list("kanto")[1].call().ir, PhoneWords.mother.kanto.champion, "to the CHAMPION")
for species = 1, 151 do dex.seen[species], dex.caught[species] = true, species <= 80 end
local rating = contacts:list("kanto")[2].call().ir
t.check(rating:find("KANTO POKéDEX has 151 seen\nand 80 caught, out of 151", 1, true), "the count: " .. rating)
t.check(rating:find("More than half", 1, true), "and what he thinks of it")
met = "route12"
local atlas = contacts:list("kanto")[3]
t.equal(atlas.mark .. " " .. atlas.note, "ready Battle! ROUTE 12", "ATLAS waits for a battle")
t.check(contacts:hasNumber("johto.mom") and contacts:hasNumber("atlas"), "who has been met can be called")
beaten = { { id = "kanto.trainer1", name = "BEN", place = "ROUTE 3", battle = "ROUTE 3",
  road = "ROUTE 3", spot = { map = "FR_ROUTE_3", trainer = 1 }, speak = function() return "Hey!" end } }
local ben = contacts:list("kanto")[4]
t.equal(ben.note .. " " .. ben.mark .. " " .. ben.call().ir, "Battle! ROUTE 3 ready Hey!", "a trainer, after them")
t.equal(ben.road .. ben.spot.trainer, "ROUTE 31", "on their road")
beaten[1].battle, beaten[1].asks = nil, true
local asking = contacts:list("kanto")[4]
t.equal(asking.note .. " " .. asking.mark, "Call! ROUTE 3 ask", "one who will want a battle")
local screen = Kit.module("PhoneScreen").new({ measure = function(text) return #text * 5 end })
t.equal(screen:noteOf(ben), "Battle! ROUTE 3", "it says that he wants a battle")
t.equal(screen:noteOf({ note = "Battle! SEVAULT CANYON", place = "SEVAULT CANYON" }), "SEVAULT CANYON",
  "or only where, when it is long")
cared["kanto.dayCare"] = "egg7"
local man = contacts:list("kanto")[4]
t.equal(man.id .. " " .. man.mark, "kanto.dayCare news", "the DAY-CARE, before the trainers, with an EGG")
t.check(contacts:hasNumber("kanto.dayCare") and not contacts:hasNumber("kanto.dayCareRoute5"), "each has its number")
t.equal(contacts:eggCall("johto"), nil, "the other region's says nothing")
local egg = contacts:eggCall("kanto")
t.equal(egg.name .. " " .. egg.words, "DAY-CARE MAN kanto", "and it calls")
egg.heard()
t.equal(contacts:eggCall("kanto"), nil, "once for each EGG")
t.equal(contacts:list("kanto")[4].mark, nil, "which is no news then")
cared["kanto.dayCare"] = "egg8"
t.check(contacts:eggCall("kanto"), "and again for the next")
began = false
t.equal(names("kanto"), "", "nobody before the region's story begins")
t.check(not contacts:hasNumber("atlas"), "nor him")

-- Those in a place of Johto are there.
local placed = {}
for _, place in ipairs(Johto.places) do placed[place.id] = place end
for _, person in ipairs(PhoneContacts.PEOPLE.johto) do
  local home = person.picture.home
  if home then t.check(placed[home].people[person.picture.person], person.id .. " is in " .. home) end
end

-- The piece of map in the window stops at its edges.
local x, y = PhoneScene.camera({ width = 13, height = 10 }, 0, 0, 97, 58)
t.equal(x .. " " .. y, "0 0", "the corner")
x, y = PhoneScene.camera({ width = 13, height = 10 }, 12, 9, 97, 58)
t.equal(x .. " " .. y, "111 102", "the other corner")
x = PhoneScene.camera({ width = 5, height = 10 }, 2, 2, 97, 58)
t.equal(x, -9, "a narrow place is in the middle")

-- A road is seen where most of its trainers are.
local crowd = { { x = 0, y = 0 }, { x = 20, y = 5 }, { x = 22, y = 5 }, { x = 24, y = 6 } }
t.equal(PhoneScene.middle(crowd, 97, 58).x, 22, "in the middle of three")
t.equal(PhoneScene.middle({ crowd[1] }, 97, 58).x, 0, "or on the only one")

-- Hoenn's page.
local added, calls = false, {
  buildList = function()
    return { { headerId = 6, isSpecialTrainer = true, mapSec = 9 }, { headerId = 34, mapSec = 2 } }
  end,
  entryTrainerPic = function(_, entry) return entry.headerId == 34 and 53 or -1 end,
  header = function() return { type = "npc" } end, mapsecNone = function() return 213 end,
  entryNameAndDesc = function(entry) return "", entry.headerId == 34 and "CALVIN" or "MOM" end,
  mapIdFor = function(_, group, number) return "EM_" .. group .. "_" .. number end,
  mapName = function(sec) return sec == 2 and "ROUTE 102" or "LITTLEROOT TOWN" end,
  showRematchIcon = function(_, entry) return entry.headerId == 34 end,
}
local hoenn = PhoneHoenn.new({ MatchCall = calls, Rematch = { flag = function() return added end,
  entry = function() return { mapGroup = 0, mapNum = 17, trainers = { 318, 319 } } end },
  Runtime = { getSession = function() return { gender = 1 } end } },
  function() return { { id = "hoenn.dayCare" } } end)
t.equal(#hoenn:list(), 0, "nobody before Match Call")
added = true
local list = hoenn:list()
t.equal(list[1].id .. " " .. list[1].note, "hoenn.6 LITTLEROOT TOWN", "her home")
t.check(list[1].picture.home:find("MAYS"), "the house of a girl's mother")
t.equal(list[2].id, "hoenn.dayCare", "the DAY-CARE")
t.equal(list[3].id .. " " .. list[3].note, "hoenn.trainer34 Battle! ROUTE 102", "a trainer who wants to fight again")
t.equal(list[3].picture.front, 53, "with their picture")
t.equal(list[3].road .. " " .. list[3].spot.map .. " " .. list[3].spot.trainer, "ROUTE 102 EM_0_17 318", "and where")
t.equal(list[1].road, nil, "a mother is not on a road")
calls.buildList = function()
  return { { headerId = 34, mapSec = 7 }, { headerId = 35, mapSec = 2 }, { headerId = 36, mapSec = 7 },
    { headerId = 6, isSpecialTrainer = true, mapSec = 9 } }
end
local order = {}
for index, one in ipairs(hoenn:list()) do order[index] = one.id:match("%d+$") or one.id:match("%a+$") end
t.equal(table.concat(order, " "), "6 dayCare 35 34 36", "the trainers go by their road, after the others")

-- Whether there is a PHONE at all.
local nobody = { id = "a", name = "A", list = function() return {} end }
local function phone(regions) return Phone.new({}, { regions = regions }) end
t.check(not phone({ nobody }):hasContacts(), "no contacts, no PHONE")
t.check(phone({ nobody, { list = function() return people(1) end } }):hasContacts(), "one is enough")

-- The buttons.
local function pressing(button)
  return { wasPressed = function(_, key) return key == button end, isDown = function() return false end }
end
local left, called = 0, {}
local shown = Phone.new({ Kit = { playSe = function() end }, Stack = { push = function() end,
  pop = function() left = left + 1 end }, MatchCall = { currentDef = function() return { mapType = 1 } end,
  mapTypeAllowsTeleportAndFly = function() return true end } },
  { here = function() return "a" end, call = function(options) called[#called + 1] = options.name end,
    regions = { { id = "a", name = "A", list = function() return known end },
      { id = "b", name = "B", list = function() return people(1) end } } })
known[3].call = function() return { ir = "Hi!" } end
shown:open({})
for _, button in ipairs({ "left", "a", "a" }) do shown:handleInput(pressing(button)) end
t.equal(table.concat(called), "ANA", "left to the roads, A opens one and A calls")
shown:handleInput(pressing("b"))
t.equal(left .. tostring(shown.book:view().road), "0nil", "B closes the road")
shown:handleInput(pressing("r"))
t.equal(shown.book:view().region, "B", "R to another region")
shown:handleInput(pressing("b"))
t.equal(left, 1, "and B leaves")
shown:open({})
for _, button in ipairs({ "left", "a", "start" }) do shown:handleInput(pressing(button)) end
t.equal(left, 2, "START leaves from a road too")

t.finish()
