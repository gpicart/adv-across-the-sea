-- The mapmaker, the rival of every region: his pictures, his team, his
-- scenes, and how far his story is.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local Story, Art, Pictures = Kit.module("Mapmaker"), Kit.module("MapmakerArt"), Kit.module("MapmakerPictures")
local People, Team, Scenes = Kit.module("MapmakerPeople"), Kit.module("MapmakerTeam"), Kit.module("MapmakerScenes")
local Starters = Kit.module("Starters")
local Flags = require("src.core.game3.scripting.flags")
local OWN = Story.OWN
local Joined = Kit.module("MapmakerJohto").join(Story) -- with Johto open

-- Pictures.
t.equal(#Pictures.front(), 64 * 64 * 4, "the picture in battle")
t.equal(#Pictures.walk(), 16 * 32 * 9 * 4, "nine frames")
local colors = 0
for _ in pairs(Art.COLORS) do colors = colors + 1 end
t.check(colors <= 15, "fifteen colours at most, as in the games")
local function known(rows, width)
  for _, row in ipairs(rows) do
    t.check(#row <= width, "a row that fits: " .. row)
    for letter in row:gmatch("[^.]") do t.check(Art.COLORS[letter], "a colour for " .. letter) end
  end
end
known(Art.FRONT.rows, 64 - Art.FRONT.x)
t.check(#Art.FRONT.rows + Art.FRONT.y <= 64, "and rows that fit")
t.equal(#Art.VIEWS, 3, "three views on the map")
for i, rows in ipairs(Art.VIEWS) do
  known(rows, 16)
  t.check(#rows < 32, "view " .. i .. " fits")
end
local cache = {
  read = function(_, rel) return "file " .. rel end, exists = function() return false end,
  assetWorkerSpec = function() return "spec" end,
}
local owExtract = {
  decodeMeta = function(blob) return { blob = blob } end, encodeMeta = function(sheet) return sheet end,
}
Pictures.install(cache, owExtract)
t.equal(cache:read("x/trainers/front/19900.rgba"), Pictures.front(), "read as a file")
t.equal(cache:read("x/ow/19900.meta").frameCount, 9, "with what the engine asks of a sheet")
t.equal(cache:read("x/ow/7.rgba"), "file x/ow/7.rgba", "and the others as always")
t.check(cache:exists("x/ow/19900.rgba") and not cache:exists("x/ow/19901.rgba"), "only his are there")
t.check(cache:assetWorkerSpec("x", "sprite", 19900) == nil and cache:assetWorkerSpec("x", "sprite", 7) == "spec",
  "his are not for the worker")

-- Team: the one of the player's three that loses to the player's.
local kept = {}
local save = { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end }
local starters = Starters.new({ Kit.kanto() }, save)
local pack, session = { trainers = {} }, nil
local engine = {
  Space = {}, Flags = Flags, GameVersion = { get = function() return "emerald" end },
  Constants = { of = function() return emerald end },
  Trainers = { pack = function() return pack end, foeFromId = function(id) return pack.trainers[id] end },
  Runtime = { getSession = function() return session end },
  TextIR = { fromAscii = function(text) return text end },
}
local VARS = { kanto = 0x24031, hoenn = 0x4023 }
local difficulty
local team = Team.new(engine, Story, starters, VARS, { picture = 19900, difficulty = function() return difficulty end,
  able = function(party) return party end })
team:install()
t.equal(#pack.trainers[OWN.trainer].party, 2, "a team before there is a save")
local store = Flags.newStore()
engine.Space.store = store
local function firstOf(index, number)
  local meeting = Story.meetings[index]
  store.vars[VARS[meeting.region]] = number
  local party = team:party(meeting)
  return party[#party].species
end
-- Kanto counts grass, water, fire; Hoenn grass, fire, water.
t.equal(firstOf(1, 0), 7, "water against grass")
t.equal(firstOf(1, 1), 4, "fire against water")
t.equal(firstOf(1, 2), 1, "grass against fire")
t.equal(firstOf(2, 1), 277, "in Hoenn, grass against fire")
t.equal(firstOf(4, 0), 284, "grown at level 18")
starters:choose("hoenn", Starters.TRIOS[2])
t.equal(firstOf(4, 0), 159, "from the trio that the player chose")
t.equal(firstOf(3, 0), 7, "and not from another region's")
t.equal(starters:grown("kanto", "fire", 36), 6, "grown twice")
-- More of them on HARD and ULTRA, two at the least and never without his first.
local SIZES = { normal = { 2, 2, 3, 3 }, hard = { 3, 3, 4, 4 }, ultra = { 3, 3, 5, 5 } }
local function checkSizes(level, sizes)
  difficulty = level
  for i, meeting in ipairs(Story.meetings) do
    local party = team:party(meeting)
    t.check(party[#party].heldItem, "his first holds something")
    t.equal(#party, sizes[i], meeting.id .. " on " .. level)
    t.equal(party[#party].level, meeting.level + 2, "his first is the last")
    for _, mon in ipairs(party) do
      t.check(mon.iv == ({ normal = 12, hard = 20, ultra = 31 })[level], "better ones on " .. level)
      t.check(mon.species and (not mon.moves or #mon.moves == 4), "a species, and moves that exist")
    end
  end
end
for number = 0, 2 do
  store.vars[VARS.kanto], store.vars[VARS.hoenn] = number, number
  for level, sizes in pairs(SIZES) do checkSizes(level, sizes) end
end
difficulty = nil
-- One from JOHTO leads, by the type of his first.
local function leaderOf(number)
  store.vars[VARS.kanto] = number
  return team:party(Story.meetings[1])[1].species
end
t.check(leaderOf(0) == 116 and leaderOf(1) == 228 and leaderOf(2) == 246, "HORSEA, HOUNDOUR and LARVITAR")
store.vars[VARS.hoenn] = 0
-- Later on he brings more, as strong as the place or as the player's best.
local NAMES = {}
for name, id in pairs(emerald.species.byName) do
  if name:find("^SPECIES_") then NAMES[id] = name end
end
local function late(index, number, best)
  local meeting = Story.battles[index]
  store.vars[VARS[meeting.region]], session = number, { party = { { level = 5 }, { level = best } } }
  return team:party(meeting), meeting
end
local function checkLate(index, number, best, size)
  local party, meeting = late(index, number, best)
  local level = math.max(meeting.level, best - 2)
  t.equal(#party, size, meeting.id .. " has them all")
  for i, mon in ipairs(party) do
    t.equal(mon.level, i == size and level + 2 or level, meeting.id .. ": levels")
    t.check(mon.moves == nil and i == size or #mon.moves == 4, "four moves")
  end
  return party
end
for number = 0, 2 do
  for index, size in pairs({ [5] = 5, [6] = 5, [7] = 6, [8] = 6, [9] = 6, [10] = 6 }) do
    checkLate(index, number, 20, size)
    checkLate(index, number, 90, size)
  end
end
t.equal(late(9, 0, 100)[6].level, 100, "never past level 100")
t.equal(NAMES[late(5, 0, 20)[1].species], "SPECIES_SEADRA", "half grown halfway")
t.equal(NAMES[late(5, 0, 60)[1].species], "SPECIES_KINGDRA", "but not when the player comes later")
t.equal(NAMES[late(9, 2, 60)[1].species], "SPECIES_TYRANITAR", "and grown at the end")
session, store.vars[VARS.hoenn] = nil, 0
local fought, lost
local adapters = { startTrainerBattle = function(foe, done, opts) fought = { foe = foe, opts = opts } done("lose") end }
team:fight(4, { defeat = "D", victory = "V" }, adapters, function(result) lost = result end)
t.check(lost and fought.foe.party[3].species == 159 and fought.opts.noWhiteout, "losing goes on")
local Songs = Kit.module("MapmakerSongs")
t.equal(team:songOf(OWN.trainer), Songs.BATTLE, "the song of his battles")
team:fight(4, { defeat = "D", victory = "V" }, adapters, function() end, Songs.FINAL)
t.equal(team:songOf(OWN.trainer), Songs.FINAL, "or the one it was given")
team:fight(4, { defeat = "D", victory = "V" }, adapters, function() end)
t.equal(team:songOf(OWN.trainer), Songs.BATTLE, "only for that battle")
t.equal(team:songOf(1), nil, "not another trainer's")

-- Every script leads somewhere, and every text it says is there.
local function jumps(scripts, texts, key)
  for name, rows in pairs(scripts) do
    local last = rows[#rows].op
    t.check(last == "end" or last == "goto", name .. " ends")
    for _, row in ipairs(rows) do
      if row.target then t.check(scripts[row.target], name .. " goes to " .. row.target) end
      if row.op == "loadword" then t.check(texts[row.value], key .. " says " .. row.value) end
    end
  end
end
local MAX = 36 -- letters in a line, with a name in it
local function fits(texts)
  for name, text in pairs(texts) do
    text = text:gsub("{NAME}", Story.NAME):gsub("{PLAYER}", "WWWWWWW")
    for page in (text .. "\\p"):gmatch("(.-)\\p") do
      local lines = 0
      for line in (page .. "\n"):gmatch("(.-)\n") do
        lines = lines + 1
        t.check(#line <= MAX, name .. " is too long: " .. line)
      end
      t.check(lines <= 2, name .. " has two lines a page")
    end
  end
end
local specials = { fight = 1, heal = 2, map = 3 }
local HEALED = require("src.core.game3.constants.emerald.songs").byName.MUS_HEAL
-- A POKéMON CENTER's music, to its end, before the lights come back.
local function rests(rows, heal, name)
  local order = {}
  for _, row in ipairs(rows) do
    if row.op:find("fanfare") or row.op == "fadescreen" or row.op == "special" then
      order[#order + 1] = row.op .. " " .. tostring(row[1])
    end
  end
  t.equal(table.concat(order, ", "), "fadescreen 1, playfanfare " .. HEALED
    .. ", waitfanfare nil, special " .. heal .. ", fadescreen 0", name .. ": he heals with its music")
end
local walked = {}
for _, list in ipairs({ Story.meetings, Story.road, Joined.meetings, Joined.road }) do
  for _, meeting in ipairs(list) do walked[#walked + 1] = meeting end
end
for _, meeting in ipairs(walked) do
  local scripts, texts = People.meetingScripts("k:", meeting, OWN, specials), People.meetingTexts("k:", meeting, Story)
  jumps(scripts, texts, meeting.id)
  fits(texts)
  rests(scripts["k:after"], specials.heal, meeting.id)
  for _, trigger in ipairs(People.triggers("k:", meeting, OWN)) do
    t.check(scripts[trigger.scriptKey] and trigger.value == (meeting.stage or 1), "a scene for each cell")
  end
end
for _, landing in ipairs({ Story.landings[1], Story.landings[2], unpack(Joined.landings) }) do
  local scripts, texts = People.landingScripts("k:", landing, OWN, specials), People.landingTexts("k:", landing, Story)
  jumps(scripts, texts, landing.map)
  fits(texts)
end

-- The end of it: every script leads somewhere too.
local Ending = Kit.module("MapmakerEnding")
local finale = Story.finale
local last = { now = 1, sail = 2, fight = 3, sheet = 4, prize = 5, heal = 6, back = 7, owes = 8,
  give = "k:give", map = "k:map" }
local function complete(scripts, words)
  local texts = Ending.texts("k:", words, Story.REST)
  for name, rows in pairs(Ending.giving("k:", finale.own, {})) do scripts[name] = rows end
  for name, rows in pairs(Ending.mapScripts("k:", 950)) do scripts[name] = rows end
  for name, text in pairs(Joined.finale.mapTexts) do texts["k:" .. name] = text end
  for name, text in pairs(Kit.module("StarterGift").texts("k:")) do texts[name] = texts[name] or text end
  fits(texts)
  for name, rows in pairs(scripts) do
    local op = rows[#rows].op
    t.check(op == "end" or op == "goto" or op == "return", name .. " ends")
    for _, row in ipairs(rows) do
      if row.target then t.check(scripts[row.target], name .. " goes to " .. row.target) end
      if row.op == "loadword" then t.check(texts[row.value], "it says " .. row.value) end
    end
  end
end
for _, one in ipairs({ finale, Joined.finale }) do
  complete(Ending.pierScripts("k:", one.own, last, one.done), one.pierTexts)
  complete(Ending.deckScripts("k:", one.own, last, one), one.deckTexts)
end
local ending = Ending.pierScripts("k:", finale.own, last, finale.done)
rests(ending["k:won"], last.heal, "won by the boat")
rests(ending["k:lost"], last.heal, "lost by the boat")
rests(Ending.deckScripts("k:", finale.own, last, finale)["k:lose"], last.heal, "lost on the deck")

-- He walks to the player's side.
local STEP = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
for _, meeting in ipairs(walked) do
  for _, spot in ipairs(meeting.spots) do
    local x, y = meeting.at.x, meeting.at.y
    for _, side in ipairs(spot.walk) do x, y = x + STEP[side][1], y + STEP[side][2] end
    local look = STEP[spot.turn]
    t.check(x == spot.x + look[1] and y == spot.y + look[2], meeting.id .. ": beside the player")
  end
end

-- How far it is.
local scenes = Scenes.new(engine, Story, team, { id = 19900, region = "kanto" })
store = Flags.newStore()
scenes:seed(store)
t.check(not store.flags[OWN.hidden[0]] and store.flags[OWN.hidden[1]] and store.flags[OWN.notLanded],
  "he waits for the first meeting only")
store.flags[OWN.hidden[1]] = false
scenes:seed(store)
t.check(store.flags[OWN.hidden[1]] == false, "seeded once")
scenes:cross(store)
t.check(store.vars[OWN.landing] == 2 and store.vars[OWN.stage] == 2 and store.flags[OWN.notLanded] == false,
  "by the boat he meets a stranger")
t.check(store.flags[OWN.hidden[0]] and store.flags[OWN.hidden[1]], "and waits nowhere else")
store.vars[OWN.stage] = 5
scenes:cross(store)
t.check(store.vars[OWN.landing] == 1 and store.vars[OWN.stage] == 5, "or a friend, and the story does not go back")

-- With Johto: every battle keeps its number, and nobody speaks of two shores.
for number, battle in ipairs(Story.battles) do
  t.check(Joined.battles[number].id == battle.id, battle.id .. " keeps its number")
end
t.equal(#Joined.battles, 15, "and five more")
local joinedScenes = Scenes.new(engine, Joined, team, { id = 19900, region = "kanto" })
for _, list in ipairs({ Joined.meetings, Joined.road, Joined.finale.piers }) do
  for _, meeting in ipairs(list) do
    t.equal(Joined.battles[joinedScenes:indexOf(meeting)], meeting, meeting.id .. " has a number")
  end
end
local function speaksOfTwo(value, name)
  if type(value) == "table" then
    for key, inner in pairs(value) do speaksOfTwo(inner, name .. "." .. tostring(key)) end
  elseif type(value) == "string" then
    local text = value:gsub("%s+", " ")
    for _, words in ipairs({ "[Bb]oth", "[Tt]wo ?shores", "The two of them", "other side" }) do
      t.check(not text:find(words), name .. " speaks of two regions: " .. text)
    end
  end
end
for _, part in ipairs({ "meetings", "road", "landings", "finale" }) do speaksOfTwo(Joined[part], part) end
-- In Johto he has words of his own: no sentence is heard in another region.
local function sentencesOf(row, into)
  local function add(text)
    if type(text) == "table" then for _, inner in pairs(text) do add(inner) end return end
    text = text:gsub("\\\\p", " "):gsub("%s+", " "):gsub("{NAME}: ", "")
    for sentence in text:gmatch("[^.!?]+[.!?]") do
      local words = sentence:gsub("^ ", "")
      if words ~= "{PLAYER}!" then into[words] = row.id or row.map end
    end
  end
  for _, name in ipairs({ "texts", "bye", "rest", "words" }) do add(row[name] or {}) end
  return into
end
local heard, johto = {}, {}
for _, list in ipairs({ Joined.meetings, Joined.road, Joined.landings }) do
  for _, row in ipairs(list) do
    if row.region == "johto" then
      for sentence, id in pairs(sentencesOf(row, {})) do
        t.check(not johto[sentence], id .. " says twice in Johto: " .. sentence)
        johto[sentence] = id
      end
    else sentencesOf(row, heard) end
  end
end
sentencesOf({ map = "every region", bye = Story.REST, words = Story.LANDED }, heard)
for sentence, id in pairs(johto) do
  t.check(not heard[sentence], id .. " says what is said elsewhere: " .. sentence)
end
t.check(joinedScenes:waitsIn("johto"), "with Johto he is by its boat, too")

local begun
local boat = { begin = function(_, shore) begun = shore end }
scenes:install(boat)
engine.Space.store = Flags.newStore()
boat:begin({ region = "johto" })
t.check(begun.region == "johto" and engine.Space.store.vars[OWN.stage] == nil, "in Johto he is not by the boat")
boat:begin({ name = "HOENN" })
t.equal(engine.Space.store.vars[OWN.landing], 2, "and in Hoenn he is still a stranger")
store = engine.Space.store

-- When he waits: by the region's BADGES until its LEAGUE is won, and at the
-- end when both are.
local badges, won = { kanto = 0, hoenn = 0 }, {}
local shores = { { region = "kanto" }, { name = "HOENN" } }
local function regionOf(shore) return shore.region or "hoenn" end
local later = Kit.module("MapmakerVoyage").new(scenes, {
  shores = shores, badges = function(_, shore) return badges[regionOf(shore)] end,
  hasWon = function(_, shore) return won[regionOf(shore)] == true end,
})
local function waiting()
  later:refresh(store)
  local out = {}
  for _, meeting in ipairs(Story.road) do
    if store.vars[meeting.own.var] == 1 then
      out[#out + 1] = meeting.id
      t.check(store.flags[meeting.own.hidden] == false, "and he is there")
    end
  end
  return table.concat(out, " ") .. (store.flags[finale.own.hidden] and "" or " piers")
end
t.equal(waiting(), "", "nowhere without BADGES")
badges.kanto = 4
t.equal(waiting(), "route12", "halfway through KANTO")
store.vars[Story.road[1].own.var] = 2
badges.kanto, badges.hoenn = 8, 5
t.equal(waiting(), "route119 route23", "once each, in any order")
won.kanto = true
t.equal(waiting(), "route119", "not after the LEAGUE")
won.hoenn = true
t.equal(waiting(), " piers", "and by the boat after both")

-- With Johto it takes its LEAGUE, too; and who finished his map before, sees it grow.
local function newLater()
  return Kit.module("MapmakerVoyage").new(joinedScenes, {
    shores = { { region = "kanto" }, { name = "HOENN" }, { region = "johto" } },
    badges = function(_, shore) return badges[regionOf(shore)] end,
    hasWon = function(_, shore) return won[regionOf(shore)] == true end,
  })
end
local bag = {}
engine.Bag = { has = function() return bag.map == true end }
engine.Runtime.getSession = function() return { bag = bag } end
local all, state = newLater(), finale.own.state
badges.johto, won.kanto, won.hoenn, store.vars[state] = 0, true, true, 0
store.vars[OWN.stage] = 2
all:refresh(store)
t.check(store.flags[finale.own.hidden] and all:news() == "drawing", "two LEAGUES are not enough")
store.vars[state] = 2
all:refresh(store)
t.check(not store.flags[finale.own.hidden], "but who has the map finds him there")
store.flags[finale.own.gave], bag.map = true, true
t.check(all:now() == Ending.AGAIN and all:news() == "finished", "for a rematch")
won.johto = true
t.check(all:now() == Ending.MORE and all:news() == "more", "and then he adds JOHTO to it")
store.vars[state] = 3
t.check(all:now() == Ending.AGAIN and all:news() == "finished", "once")
store.vars[state] = 0
t.check(all:now() == Ending.FIRST and all:news() == "threeLeagues", "or the three at once")
for pier = 1, 3 do
  local from, there = all:ends(pier)
  t.check(from and there and from ~= there, "every pier sails somewhere")
end

-- The map that he finishes: every place has a colour, and the course is at sea
-- in the middle.
local Chart = Kit.module("SeaChart")
local function sea() return 156, 214, 255 end
for name, middle in pairs({ SeaLayoutTwo = { 150, 126 }, SeaLayoutThree = { 156, 94 } }) do
  Chart.layout = Kit.module(name)
  local painted, count = {}, 0
  Chart.paint(Kit.module("Pixels").new(Chart.WIDTH, Chart.HEIGHT, function(x, y, rgb)
    painted[y * Chart.WIDTH + x] = rgb
  end), { kanto = sea, hoenn = sea, johto = sea })
  for _ in pairs(painted) do count = count + 1 end
  t.equal(count, Chart.WIDTH * Chart.HEIGHT, name .. ": the whole sheet")
  for _, line in ipairs(Chart.layout.courses) do
    local x, y = Chart.along(line, 1)
    t.check(math.abs(x - middle[1]) <= 1 and math.abs(y - middle[2]) <= 1, name .. ": all meet at sea")
  end
end
Chart.layout = Kit.module("SeaLayoutTwo")
t.equal(Chart.kindOf(156, 214, 255), -1, "sea")
t.check(Chart.kindOf(25, 132, 8) == 1 and Chart.kindOf(173, 247, 58) == 4, "low land and high land")

-- The prize: shiny for whoever gets it, and as it was otherwise.
local Perfect = Kit.module("PerfectGift")
for i = 1, 200 do
  local personality, trainer, secret = i * 21474829 % 4294967296, i * 331 % 65536, i * 7919 % 65536
  local made = Perfect.shiny(personality, trainer, secret)
  local sum = bit.bxor(trainer, secret, math.floor(made / 65536), made % 65536)
  if not (sum < 8 and made >= 0 and made % 65536 == personality % 65536) then t.check(false, "shiny: " .. i) end
end

t.finish()
