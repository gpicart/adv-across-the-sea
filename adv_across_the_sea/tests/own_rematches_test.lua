-- The trainers of Johto in the PHONE without the game: who they are, and the
-- teams they come back with.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, PhoneTrainers, PhoneVoices = Kit.module("Johto"), Kit.module("PhoneTrainers"), Kit.module("PhoneVoices")
local OwnRematches, OwnTrainers = Kit.module("OwnRematches"), Kit.module("OwnTrainers")
local RegionRanges = Kit.module("RegionRanges")
local _, emerald = Kit.constants()
local TRAINER_FLAGS, FLAGS_LEFT = 0x500, 0x1000 -- where a region's flags for trainers begin, and all it has

-- The table, against the people of the maps.
local where = {}
for _, place in ipairs(Johto.places) do
  for _, person in ipairs(place.people or {}) do
    if person.trainer then where[person.trainer] = place.id end
  end
end
local fights, seen = {}, {}
for _, fight in ipairs(Johto.story.fights) do fights[fight.id] = fight end
for _, row in ipairs(PhoneTrainers.johto) do
  t.check(not seen[row.trainer], row.trainer .. " is there once")
  seen[row.trainer] = true
  t.equal(row.map, where[row.trainer], row.trainer .. " is where the table says")
  t.check(fights[row.trainer] and fights[row.trainer].like, row.trainer .. " is not of the story")
  t.check(PhoneVoices[row.voice], row.trainer .. " has a voice")
  t.check(#PhoneTrainers.place(row.map) <= 15, row.map .. " has a short name")
  Kit.fits(t, row.says, row.trainer)
end

-- Their teams, on stand-ins for the engine's pieces.
local species = emerald.species.byName
local grows = {
  [species.SPECIES_RATTATA] = { { method = 4, param = 20, target = species.SPECIES_RATICATE } },
  [species.SPECIES_PIKACHU] = { { method = 7, param = 96, target = species.SPECIES_RAICHU } },
  [species.SPECIES_GOLBAT] = { { method = 1, param = 0, target = species.SPECIES_CROBAT } },
}
local pack, badges = {}, 0
local data = { REMATCHES = { { 8001, 8002 } }, byBase = { [8001] = 1 }, byAny = { [8001] = 1, [8002] = 1 } }
local seeker = { rematchTrainerId = function(id) return id == 8001 and 8002 or 0 end,
  isTrainerReadyForRematch = function(id) return id == 12001 end }
local rematch = { rematchTrainerId = function() return "hoenn" end,
  isTrainerReadyForRematch = function() return "hoenn" end,
  onTrainerBattleWon = function() end, onRematchBattleWon = function() end }
local engine = { VsSeeker = seeker, VsSeekerData = data, Evolution = require("src.core.game3.evolution"),
  Pokemon = { evolutions = function(id) return grows[id] or {} end },
  Trainers = { pack = function() return { trainers = pack } end },
  Constants = { of = function() return emerald end }, GameVersion = { get = function() end },
  Rse = { system = function() return rematch end }, Flags = { getVar = function() end }, Space = {},
  Ctx = { VAR_LAST_TALKED = 0 } }
local trainers = OwnTrainers.new(Johto, engine, {}, nil, Kit.kanto())
function trainers.row(_, fight) return { name = fight.name } end
local again = OwnRematches.new(Johto, engine, trainers, PhoneTrainers.johto, function() return badges end)
again:install()
again:addTeams()

t.equal(again:grown(species.SPECIES_RATTATA, 19), species.SPECIES_RATTATA, "too young")
t.equal(again:grown(species.SPECIES_RATTATA, 20), species.SPECIES_RATICATE, "it evolves at its level")
t.equal(again:grown(species.SPECIES_PIKACHU, 29), species.SPECIES_PIKACHU, "no stone yet")
t.equal(again:grown(species.SPECIES_PIKACHU, 30), species.SPECIES_RAICHU, "a stone, in time")
t.equal(again:grown(species.SPECIES_GOLBAT, 30), species.SPECIES_CROBAT, "and friendship")

local numbers, ids = trainers:numbers(), {}
local joey = numbers.joey
for number, wants in pairs({ [0] = joey, [1] = joey, [2] = 1, [3] = 1, [4] = 2, [5] = 2, [6] = 3, [8] = 4 }) do
  badges = number
  local team = wants == joey and joey or again:stages("joey")[wants].id
  t.equal(seeker.rematchTrainerId(joey), team, "JOEY with badges: " .. number)
end
t.equal(rematch.rematchTrainerId({}, joey), again:stages("joey")[4].id, "Emerald's script asks for the same")
t.equal(rematch.rematchTrainerId({}, 5) .. seeker.rematchTrainerId(8001), "hoenn8002", "the others have their own")
t.equal(again:stages("joey")[2].id, Johto.trainers + 1000 + select(2, trainers:named("joey")) * 4 + 1,
  "the team of four badges keeps the number that saves know")
t.equal(pack[again:stages("joey")[1].id].party[1].species, species.SPECIES_RATICATE, "his RATTATA grew")

for _, person in ipairs(PhoneTrainers.johto) do
  local stages, fight = again:stages(person.trainer)
  t.check(#stages > 0, person.trainer .. " comes back stronger")
  local last = 0
  for _, row in ipairs(fight.party) do last = math.max(last, row[2]) end
  for _, stage in ipairs(stages) do
    t.check(not ids[stage.id], "a number of its own: " .. stage.id)
    ids[stage.id] = true
    t.check(RegionRanges.owns(Johto, "trainers", stage.id), "of Johto's")
    t.check(TRAINER_FLAGS + stage.id - Johto.trainers < FLAGS_LEFT, "with a flag of Johto's")
    t.equal(data.REMATCHES[data.byAny[stage.id]][1], numbers[person.trainer], "known as " .. person.trainer .. "'s")
    local most = 0
    for _, mon in ipairs(pack[stage.id].party) do
      t.check(mon.level > 0 and mon.level <= stage.level and not mon.moves, "a level, and its moves")
      most = math.max(most, mon.level)
    end
    t.equal(#pack[stage.id].party, #fight.party, "the same team")
    t.check(most == stage.level and most > last, person.trainer .. " is stronger each time")
    last = most
  end
end

t.finish()
