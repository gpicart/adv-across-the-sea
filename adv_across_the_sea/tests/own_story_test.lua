-- The people, words, doors and rooms of the region written here: that each
-- place of Johto holds together, and what becomes of its steps.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local firered, emerald = Kit.constants()
local Johto, Doorways = Kit.module("Johto"), Kit.module("Doorways")
local OwnScripts, OwnEvents, OwnTrainers = Kit.module("OwnScripts"), Kit.module("OwnEvents"), Kit.module("OwnTrainers")
local OwnImport, OwnPictures, OwnStory = Kit.module("OwnImport"), Kit.module("OwnPictures"), Kit.module("OwnStory")
local RegionRanges, kanto = Kit.module("RegionRanges"), Kit.kanto()
local LONGEST = 38 -- letters of a line in the box

-- Whose a number is.
t.check(RegionRanges.owns(kanto, "sprites", kanto.sprites), "a region's first number is its own")
t.check(RegionRanges.owns(kanto, "sprites", tostring(kanto.sprites + 9)), "also written in a path")
t.check(not RegionRanges.owns(kanto, "sprites", Johto.sprites + 1), "Johto's people are not Kanto's")
t.check(not RegionRanges.owns(kanto, "trainers", Johto.trainers + 1), "nor its trainers")
t.check(not RegionRanges.owns(Johto, "sprites", nil), "no number is nobody's")

-- The doors.
local byId = {}
for _, place in ipairs(Johto.places) do byId[place.id] = place end
local function around(blocks, x, y)
  for _, step in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
    local cx, cy = x + step[1], y + step[2]
    if cx >= 0 and cy >= 0 and cx < blocks.grid.width and cy < blocks.grid.height
      and blocks:cell(cx, cy).coll == 0 then return true end
  end
end
local import = OwnImport.new(Johto, Kit.module("MapThings"), nil, nil)
for _, place in ipairs(Johto.places) do
  local blocks = import.blocks[place.id]
  for i, door in ipairs(place.doors) do
    local what = place.id .. " door " .. i
    local back = byId[door.to] and byId[door.to].doors[door.at]
    t.check(back and back.to == place.id and back.at == i, what .. " leads back")
    local cell = blocks:cell(door[1], door[2])
    t.equal(cell.coll .. " " .. cell.behavior, "0 " .. Doorways.WAYS[door[3]], what .. " is walked into")
  end
  for i, sign in ipairs(place.signs) do
    t.check(around(blocks, sign[1], sign[2]), place.id .. " sign " .. i .. " can be reached")
  end
  for _, person in ipairs(place.people or {}) do
    if person.talk then
      t.check(around(blocks, person[2], person[3]), place.id .. " " .. person[1] .. " can be reached")
    end
  end
end

-- Everything that is said, by the real writer.
local function numbered(list, first)
  local out = {}
  for name, id in pairs(list) do out[name] = first + id end
  return out
end
local names = { flags = numbered(Johto.story.flags, Johto.flags), vars = numbered(Johto.story.vars, Johto.vars),
  fights = { silverRoad = 40001 }, items = emerald.items.byName, songs = emerald.songs.byName,
  specials = { HealPlayerParty = 9 }, gives = function(kind) return { { op = "gives", kind } } end }
local out = { scripts = {}, texts = {} }
local writer = OwnScripts.new(names, out)
local pictures = OwnPictures.new(Johto.drawn, Johto.sprites)
local function sprite(who)
  local own = pictures.numbers[who]
  if own then return Johto.sprites + own, "johto" end
  return kanto.sprites + assert(firered.event_objects.byName[who], who), kanto.id
end
local events = {}
for _, place in ipairs(Johto.places) do events[place.id] = OwnEvents.of(Johto, place, writer, sprite) end
for key, words in pairs(out.texts) do
  for line in (words:gsub("\\[pl]", "\n") .. "\n"):gmatch("(.-)\n") do
    -- {PLAYER} is up to seven letters, as long as the word.
    t.check(#line:gsub("[\128-\191]", ""):gsub("[{}]", "") <= LONGEST, key .. " fits the box: " .. line)
  end
end
for key, rows in pairs(out.scripts) do
  for _, row in ipairs(rows) do
    t.check(not (row.op == "goto" or row.op == "goto_if") or out.scripts[row.target], key .. " goes on somewhere")
  end
  local last = rows[#rows].op
  t.check(last == "end" or last == "goto", key .. " ends")
end
local town = events.JO_NEW_BARK_TOWN
t.equal(town.objects[1].graphicsId .. " " .. town.objects[1].region, "30002 johto", "Silver is one of ours")
t.equal(town.objects[2].region, "kanto", "a neighbour is FireRed's")
t.equal(town.objects[1].flag, 0x3001, "and leaves with his flag")
t.equal(#town.coordEvents, 3, "Silver stops who goes by on any row of the road")
t.equal(events.JO_ELMS_LAB.mapScripts.onFrame[1].value, 0, "Elm begins when the laboratory is entered")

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
local pack = { trainers = {} }
local store = { flags = {}, vars = {} }
local engine = { Constants = { of = function() return emerald end }, GameVersion = { get = function() end },
  Space = { store = store }, Trainers = { pack = function() return pack end }, Natives = { ALLOW = {} } }
local firsts = { grass = 152, fire = 155, water = 158 }
local trainers = OwnTrainers.new(Johto, engine, firsts, function() return 30002 end)
trainers:install()
t.equal(pack.trainers[12001].name, "???", "nobody knows his name yet")
for kind, against in pairs({ [0] = 155, 158, 152 }) do
  store.vars[Johto.vars + Johto.story.vars.STARTER] = kind
  t.equal(trainers:party(Johto.story.fights[1])[1].species, against, "against type " .. kind)
end

-- A save that has not met Johto.
local story = OwnStory.new(Johto, engine, trainers, pictures, {}, firsts)
story:seed(store)
t.check(store.flags[0x3002] and store.flags[0x3007] and not store.flags[0x3001], "Silver waits at the window")
store.flags[0x3002] = nil
story:seed(store)
t.equal(store.flags[0x3002], nil, "and it is done once")
t.finish()
