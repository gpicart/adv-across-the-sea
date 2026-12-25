-- One bag for two regions, on stand-ins for the engine's pieces.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionItems, numbers = Kit.module("RegionItems"), Kit.numbers()
local inKanto = false
local row = { region = Kit.kanto(), numbers = numbers, here = function() return inKanto end }
local ids = numbers.from.items.byName

local capacity = { ITEMS = 30, POKE_BALLS = 16, KEY_ITEMS = 30 }
RegionItems.widen(capacity, { ITEMS = 42, POKE_BALLS = 13, KEY_ITEMS = 30 })
t.equal(capacity.KEY_ITEMS, 60, "room for the key items of both")
t.equal(capacity.ITEMS, 42, "and for as many items as the roomier game")
t.equal(capacity.POKE_BALLS, 16, "never for fewer")

local items = {
  toNumericId = tonumber,
  info = function(id) return tonumber(id) and { registrability = 0, battleUsage = 0 } or nil end,
}
RegionItems.wrapInfo(items, { [360] = true }, { [360] = { registrability = 1, battleUsage = 2 } })
t.equal(items.info(360).registrability, 1, "the BICYCLE goes on SELECT")
t.equal(items.info(259).registrability, 0, "Emerald's own stay as they are")
t.equal(items.info("?"), nil, "what is no item is none")

local onRoad = false
local use = {
  useField = function() return "own" end,
  useBike = function(_, id) return true, "bike", id end,
  usePokeFlute = function() return true, "flute" end,
}
RegionItems.wrapUse(row, { ItemUse = use, ItemsData = items, RomText = { box = function(key) return key end } },
  function() return onRoad end)
t.equal(select(2, use.useField({}, {}, ids.ITEM_POKE_FLUTE)), "flute", "the POKe FLUTE plays")
t.equal(use.useField({}, {}, ids.ITEM_BICYCLE), true, "the BICYCLE is ridden")
onRoad = true
t.equal(select(3, use.useField({}, {}, ids.ITEM_BICYCLE)), "gText_CantDismountBike", "and not left on Cycling Road")
t.equal(use.useField({}, {}, 13), "own", "any other item is Emerald's")

local METEORITE, set, removed = 280, {}, 0
local bag = { remove = function() removed = removed + 1 return true end }
RegionItems.wrapErrands(row, bag, function(name) return set[name] end)
inKanto = true
bag.remove({}, METEORITE, 1)
t.equal(removed, 1, "Kanto's METEORITE is given away")
set.FLAG_RECEIVED_METEORITE = true
t.check(bag.remove({}, METEORITE, 1) and removed == 1, "Hoenn's is kept for who waits for it")
inKanto = false
bag.remove({}, METEORITE, 1)
t.equal(removed, 2, "who gets it")
inKanto, set.FLAG_RECEIVED_TM_RETURN = true, true
bag.remove({}, METEORITE, 1)
t.equal(removed, 3, "and then Kanto's again")

t.equal(numbers.sharedFlags[numbers:flag(0x243)], 0x102, "one COIN CASE for the two")
t.finish()
