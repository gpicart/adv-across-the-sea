-- The mapmaker, the rival of both regions: his pictures, his team, his
-- scenes, and how far his story is.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local Story, Art, Pictures = Kit.module("Mapmaker"), Kit.module("MapmakerArt"), Kit.module("MapmakerPictures")
local People, Team, Scenes = Kit.module("MapmakerPeople"), Kit.module("MapmakerTeam"), Kit.module("MapmakerScenes")
local Starters = Kit.module("Starters")
local Flags = require("src.core.game3.scripting.flags")
local OWN = Story.OWN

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
for i, frame in ipairs(Art.WALK) do
  known(frame.head, 16)
  known(frame.body, 16)
  t.check(frame.y + #frame.head + #frame.body <= 32, "frame " .. i .. " fits")
end
local cache = {
  read = function(_, rel) return "file " .. rel end, exists = function() return false end,
  assetWorkerSpec = function() return "spec" end,
}
local owExtract = {
  decodeMeta = function(blob) return { blob = blob } end, encodeMeta = function(sheet) return sheet end,
}
Pictures.install(cache, owExtract)
t.equal(cache:read("x/trainers/front/40000.rgba"), Pictures.front(), "read as a file")
t.equal(cache:read("x/ow/40000.meta").frameCount, 9, "with what the engine asks of a sheet")
t.equal(cache:read("x/ow/7.rgba"), "file x/ow/7.rgba", "and the others as always")
t.check(cache:exists("x/ow/40000.rgba") and not cache:exists("x/ow/40001.rgba"), "only his are there")
t.check(cache:assetWorkerSpec("x", "sprite", 40000) == nil and cache:assetWorkerSpec("x", "sprite", 7) == "spec",
  "his are not for the worker")

-- Team: the one of the player's three that loses to the player's.
local kept = {}
local save = { get = function(_, key) return kept[key] end, set = function(_, key, value) kept[key] = value end }
local starters = Starters.new({ Kit.kanto() }, save)
local pack = { trainers = {} }
local engine = {
  Space = {}, Flags = Flags, GameVersion = { get = function() return "emerald" end },
  Constants = { of = function() return emerald end },
  Trainers = { pack = function() return pack end, foeFromId = function(id) return pack.trainers[id] end },
  TextIR = { fromAscii = function(text) return text end },
}
local VARS = { kanto = 0x24031, hoenn = 0x4023 }
local difficulty
local team = Team.new(engine, Story, starters, VARS, { picture = 40000, difficulty = function() return difficulty end })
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
-- He calls for his weather first, once, and not when he is about to fall.
local moves = emerald.moves.byName
local layer = Kit.module("MapmakerWeather").layer(moves)
local function scoreOf(move, weather, hp)
  local view = { battle = { weather = weather }, user = { mon = { hp = hp, maxHp = 40 } } }
  return layer.score(view, { num = moves[move] }, 100)
end
t.equal(scoreOf("MOVE_RAIN_DANCE", nil, 40), 103, "rain before the rest")
t.check(scoreOf("MOVE_RAIN_DANCE", "RAIN", 40) == 0 and scoreOf("MOVE_SUNNY_DAY", nil, 10) == 0,
  "but not again, nor late")
t.equal(scoreOf("MOVE_BUBBLE", nil, 40), 100, "the rest as the AI says")
local fought, lost
local adapters = { startTrainerBattle = function(foe, done, opts) fought = { foe = foe, opts = opts } done("lose") end }
team:fight(4, { defeat = "D", victory = "V" }, adapters, function(result) lost = result end)
t.check(lost and fought.foe.party[3].species == 159 and fought.opts.noWhiteout, "losing goes on")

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
for _, meeting in ipairs(Story.meetings) do
  local scripts, texts = People.meetingScripts("k:", meeting, OWN, specials), People.meetingTexts("k:", meeting, Story)
  jumps(scripts, texts, meeting.id)
  fits(texts)
  for _, trigger in ipairs(People.triggers("k:", meeting, OWN)) do
    t.check(scripts[trigger.scriptKey] and trigger.value == meeting.stage, "a scene for each cell")
  end
end
for _, landing in ipairs(Story.landings) do
  local scripts, texts = People.landingScripts("k:", landing, OWN, specials), People.landingTexts("k:", landing, Story)
  jumps(scripts, texts, landing.map)
  fits(texts)
end

-- He walks to the player's side.
local STEP = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
for _, meeting in ipairs(Story.meetings) do
  for _, spot in ipairs(meeting.spots) do
    local x, y = meeting.at.x, meeting.at.y
    for _, side in ipairs(spot.walk) do x, y = x + STEP[side][1], y + STEP[side][2] end
    local look = STEP[spot.turn]
    t.check(x == spot.x + look[1] and y == spot.y + look[2], meeting.id .. ": beside the player")
  end
end

-- How far it is.
local scenes = Scenes.new(engine, Story, team, { id = 40000, region = "kanto" })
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

t.finish()
