-- The ODD EGG: which baby is in it, and what is done to the one that the game
-- makes.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local OddEgg = Kit.module("OddEgg")

local all, odd = 0, 0
for _, row in ipairs(OddEgg.BABIES) do all, odd = all + row[2] + row[3], odd + row[3] end
t.equal(all, 100, "the shares are of a hundred")
t.equal(odd, 14, "and one in seven has the other colours")
for _, row in ipairs({ { 0, "PICHU", false }, { 0.085, "PICHU", true }, { 0.0901, "CLEFFA", false },
  { 0.985, "TYROGUE", false }, { 0.995, "TYROGUE", true } }) do
  local species, isShiny = OddEgg.baby(row[1])
  t.equal(species, row[2], "who is at " .. row[1])
  t.equal(isShiny, row[3], "and in which colours")
end

local share, var, taught = 0, nil, {}
local engine = {
  Space = {}, Flags = { setVar = function(_, _, _, value) var = value end },
  GameVersion = { get = function() return "emerald" end },
  Constants = { of = function()
    return { species = { byName = { SPECIES_PICHU = 172 } }, moves = { byName = { MOVE_DIZZY_PUNCH = 146 } } }
  end },
  Pokemon = { natureId = function() return 1 end, gender = function() return "M" end,
    abilityId = function() return 9 end, applyStats = function() end },
  DayCare = { teachMove = function(mon, move) taught[mon] = move end },
  Party = { giveEggToPlayer = function(session, species)
    if session.full then return 2 end
    return 0, { species = species, otId = 1234, otSecretId = 4321, personality = 0x12345678 }
  end },
}
local egg = OddEgg.new(engine, function() return share end)
egg:install()
local special, give = egg:handlers().oddEgg, engine.Party.giveEggToPlayer

local function isShiny(mon)
  local high, low = math.floor(mon.personality / 65536), mon.personality % 65536
  return bit.bxor(bit.bxor(high, low), bit.bxor(mon.otId, mon.otSecretId)) < 8
end
local function given(session)
  special({})
  local code, mon = give(session, var)
  return mon, code
end

local plain = given({})
t.equal(var, 172, "the script is told the species")
t.equal(taught[plain], 146, "it knows DIZZY PUNCH")
t.check(not isShiny(plain), "in its usual colours")
share = 0.085
t.check(isShiny((given({}))), "and in the others")
local _, code = given({ full = true })
t.equal(code, 2, "without room there is none")
local _, other = give({}, 172)
t.check(not taught[other] and not isShiny(other), "and any other EGG is left as it is")
t.finish()
