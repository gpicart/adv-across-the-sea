-- Those who trade a POKéMON in Johto: what comes, and for whom.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local JohtoTrades, Johto = Kit.module("JohtoTrades"), Kit.module("Johto")
local _, emerald = Kit.constants()

local vars, party = {}, {}
local engine = {
  Constants = { of = function() return emerald end }, Space = { store = {} },
  Trade = { entry = function(id) return "theirs " .. tostring(id) end },
  Flags = { getVar = function(_, _, id) return vars[id] or 0 end, setVar = function(_, _, id, to) vars[id] = to end },
  Runtime = { getSession = function() return { party = party } end },
  Pokemon = { isEgg = function(mon) return mon.isEgg == true end, gender = function(_, given) return given end },
}
local trades = JohtoTrades.new(engine)
trades:install()
local handlers, species = trades:handlers(), emerald.species.byName
t.equal(engine.Trade.entry(1), "theirs 1", "the games' own stay")

local ids = {}
for number, trade in ipairs(JohtoTrades.LIST) do
  local entry = engine.Trade.entry(100 + number)
  t.equal(entry.nickname, trade.id, "a name")
  t.check(entry.species and entry.requestedSpecies and entry.heldItem, trade.id .. " is there, with what it holds")
  t.equal(#entry.ivs, 6, "six of them")
  t.check(Johto.story.flags["TRADED_" .. trade.id], "a flag of its own")
  ids[number] = entry.requestedSpecies
end

local function chosen(number, slot)
  vars[0x8004] = number
  handlers.tradeBegins({})
  vars[0x8004] = slot
  handlers.tradeFits({})
  return vars[0x800D]
end

party = { { species = ids[1] }, { species = species.SPECIES_DRAGONAIR, personality = "M" },
  { species = species.SPECIES_DRAGONAIR, personality = "F" }, { species = ids[1], isEgg = true } }
t.equal(chosen(1, 0), 1, "the one that is wanted")
t.equal(vars[0x8004], 101, "the engine is told which trade it is")
t.equal(vars[0x8005], 0, "and which POKéMON leaves")
t.equal(chosen(1, 1), 2, "another one")
t.equal(chosen(1, 3), 2, "an EGG is not one yet")
t.equal(chosen(1, 7), 0, "none was chosen")
t.equal(chosen(4, 1), 2, "EMY wants a girl")
t.equal(chosen(4, 2), 1, "and here she is")

t.finish()
