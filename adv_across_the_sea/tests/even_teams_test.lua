-- Two trainers against the player bring as many POKéMON (src/EvenTeams.lua):
-- on stand-ins for the engine, and the names written in the lists.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local EvenTeams = Kit.module("EvenTeams")

-- Species by number; the first type is a word here.
local NAMES = { "RATTATA", "RATICATE", "PIDGEY", "ZUBAT", "MACHOP", "GROUDON", "GASTLY",
  "UNOWN", "DITTO", "SMEARGLE", "WOBBUFFET", "WYNAUT", "FEEBAS", "MAGIKARP", "ABRA" }
local TYPES = { "normal", "normal", "normal", "poison", "fighting", "normal", "ghost" }
local ID, byName = {}, {}
for i, name in ipairs(NAMES) do ID[name], byName["SPECIES_" .. name] = i, i end

local function party(...)
  local out = {}
  for i, one in ipairs({ ... }) do
    local name, level = one:match("^(%a+)(%d+)$")
    out[i] = { species = ID[name], level = tonumber(level), iv = 7 }
  end
  return out
end
local function read(mons, from, to)
  local out = {}
  for i = from, to do out[#out + 1] = NAMES[mons[i].species] .. mons[i].level end
  return table.concat(out, " ")
end

local rows = {
  [1] = { className = "LASS", party = party("RATTATA20") },
  [2] = { className = "HIKER", party = party("MACHOP18", "MACHOP19", "MACHOP20") },
  [3] = { className = "LASS", party = party("PIDGEY15", "GROUDON15", "ABRA15") },
  [4] = { className = "LASS", party = party("ZUBAT25") },
  [5] = { className = "MEDIUM", party = party("GASTLY18") },
  [6] = { className = "JAMES", party = party("ZUBAT20"), spare = { "MACHOP", "GASTLY" } },
  [101] = { className = "LASS", party = party("ZUBAT15") },
}
local takesOne = false -- another mod that takes one away from who has more than one
local trainers = { pack = function() return { trainers = rows } end }
function trainers.foeFromId(id)
  local out = { unpack(rows[id].party) }
  if takesOne and id == 1 and #out == 3 then table.remove(out) end
  return { trainerId = id, party = out }
end
local bridge = {}
function bridge.twoOpponentFoe(foe, other)
  local both, half = {}, 0
  for i = 1, math.min(3, #foe.party) do both[i], half = foe.party[i], i end
  local second = trainers.foeFromId(other).party
  for i = 1, math.min(3, #second) do both[#both + 1] = second[i] end
  return { party = both }, half
end
local map = { current = "FR_ROUTE_3" }
local even = EvenTeams.new({
  Trainers = trainers, BattleBridge = bridge, Map = map,
  GameVersion = { get = function() return "emerald" end },
  Constants = { of = function() return { species = { byName = byName } } end },
  Pokemon = {
    evolutions = function(id) return id == ID.RATTATA and { { target = ID.RATICATE } } or {} end,
    types = function(id) return { TYPES[id] or "other", TYPES[id] or "other" } end,
    stats = function(id) return { hp = id == ID.GROUDON and 670 or 300 } end,
  },
}, function(id) return id > 100 and "johto" or "kanto" end)
even:install()

local function fight(one, other)
  local both, half = bridge.twoOpponentFoe(trainers.foeFromId(one), other)
  return read(both.party, 1, half) .. " / " .. read(both.party, half + 1, #both.party), both
end

local before = rows[1].party
local said, both = fight(1, 2)
t.equal(said, "RATTATA20 PIDGEY18 RATTATA18 / MACHOP18 MACHOP19 MACHOP20",
  "one of the class and region, no legend, none that can do nothing; then their own again")
t.equal(both.party[2].iv, 7, "as good as the first")
t.equal((fight(2, 1)), "MACHOP18 MACHOP19 MACHOP20 / RATTATA20 PIDGEY18 RATTATA18", "the second one too")
t.check(rows[1].party == before and #before == 1, "alone they have the team of always")
t.equal((fight(1, 5)), "RATTATA20 / GASTLY18", "as many already")
t.equal((fight(5, 2)), "GASTLY18 GASTLY18 GASTLY18 / MACHOP18 MACHOP19 MACHOP20", "nobody else like them")
t.equal((fight(6, 2)), "ZUBAT20 MACHOP18 GASTLY18 / MACHOP18 MACHOP19 MACHOP20", "what the trainer's row says")
even:add({ { 5, 2, spare = { of = 5, "ZUBAT" } }, { 1, 2 } }, function(id) return id end)
t.equal((fight(5, 2)), "GASTLY18 ZUBAT18 GASTLY18 / MACHOP18 MACHOP19 MACHOP20", "what the pair's row says")
takesOne = true
said = fight(1, 2)
t.equal(select(2, said:gsub("%d+", "")), 6, "another mod takes one away: still even")
takesOne = false

-- In a GYM, only of their type.
rows[3].party = party("ZUBAT15")
t.equal((fight(1, 2)), "RATTATA20 ZUBAT18 RATTATA18 / MACHOP18 MACHOP19 MACHOP20", "of any type on a road")
map.current = "FR_CELADON_CITY_GYM"
t.equal((fight(1, 2)), "RATTATA20 RATTATA18 RATTATA18 / MACHOP18 MACHOP19 MACHOP20", "of their own in a GYM")

-- Another mod knows how many are lent.
local lent, build = {}, trainers.foeFromId
trainers.foeFromId = function(id) lent[#lent + 1] = tostring(rows[id].lent) return build(id) end
fight(1, 2)
trainers.foeFromId = build
t.check(table.concat(lent, " "):find("1", 1, true) and table.concat(lent, " "):find("2", 1, true)
  and rows[1].lent == nil, "how many are lent, only meanwhile: " .. table.concat(lent, " "))

-- What fails does not leave the row changed.
local own = trainers.foeFromId
trainers.foeFromId = function(id) if #rows[1].party > 1 then error("no team") end return own(id) end
t.check(not pcall(fight, 1, 2) and rows[1].party == before, "the row goes back when it fails")

-- The names in the lists.
local firered = Kit.constants()
local function checkSpare(names, where)
  t.check(#names > 0, where .. ": somebody")
  for _, name in ipairs(names) do t.check(firered.species.byName["SPECIES_" .. name], where .. ": " .. name) end
end
for _, list in ipairs({ "KantoPairs", "JohtoPairs" }) do
  for _, pair in ipairs(Kit.module(list)) do
    if pair.spare then
      t.check(pair.spare.of == pair[1] or pair.spare.of == pair[2], pair.map .. ": of one of the two")
      checkSpare(pair.spare, pair.map)
    end
  end
end
for _, meeting in ipairs(Kit.module("RocketTrio").meetings) do
  local teams = meeting.teams
  if teams then
    t.check(#teams.james + #(teams.spare or {}) >= #teams.jessie, meeting.id .. ": JAMES has enough")
    if teams.spare then checkSpare(teams.spare, meeting.id) end
  end
end

t.finish()
