-- APRICORNS in the beds of the player's yards: what the engine is told of one
-- that is planted, the bag that chooses it, and its picture.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local ApricornBeds, Apricorns = Kit.module("ApricornBeds"), Kit.module("Apricorns")
local RED, BLACK, ORAN = Apricorns.LIST[1].number, Apricorns.LIST[7].number, 139

local isHere, chosen, asked = true, nil, nil
local pockets = { BERRY_POUCH = { { id = ORAN } }, ITEMS = { { id = 13 }, { id = RED }, { id = BLACK } } }
local cache = { read = function(_, path) return path:find("cheri") and ("c"):rep(16 * 240 * 4) or path end }
local engine = {
  BerryTrees = { info = function(berry) return { name = "B" .. berry } end, itemToBerry = function() return 1 end,
    berryToItem = function() return 133 end, countString = function() return "BERRY" end },
  ItemsData = { toNumericId = function(id) return id end, berryNumber = function() return 7 end },
  Bag = { listPocket = function(_, pocket) return pockets[pocket] end },
  BagSkin = { chooseBerry = function(_, done, location) asked = location done() end },
  NativesBerry = { playerHasBerries = function() return #pockets.BERRY_POUCH > 0 end },
  Runtime = { getSession = function() return { bag = {} } end },
  FieldEffects = { berryManifest = function()
    return { trees = { { file = "cheri.rgba", frames = {}, stages = {}, width = 16, height = 240 } } }
  end },
  FieldSheets = { _cache = cache },
}
local open = engine.BagSkin.chooseBerry
function engine.BagSkin.chooseBerry(ctx, done, location)
  chosen = engine.Bag.listPocket({}, "BERRY_POUCH")
  t.number = engine.ItemsData.berryNumber(BLACK)
  return open(ctx, done, location)
end
ApricornBeds.new(engine, function() return isHere end):install()

-- As a berry.
local trees = engine.BerryTrees
local red, black = trees.itemToBerry(RED), trees.itemToBerry(BLACK)
t.equal(trees.berryToItem(red) .. " " .. trees.berryToItem(black), RED .. " " .. BLACK, "there and back")
t.check(red > 107 and black < 128, "none of the numbers of those that grow wild")
t.equal(trees.itemToBerry(ORAN) .. " " .. trees.berryToItem(7), "1 133", "the BERRIES are the engine's")
t.equal(trees.info(red).name .. trees.info(3).name, "RED APRICORNB3", "their names")
t.check(trees.info(red).minYield >= 2, "one more than was planted")
t.equal(trees.countString(red, 1) .. " " .. trees.countString(black, 3) .. " " .. trees.countString(2, 3),
  "RED APRICORN BLACK APRICORNS BERRY", "one and many")

-- In the bag.
engine.BagSkin.chooseBerry({}, function() end)
t.equal(#chosen .. " " .. chosen[2].id .. " " .. t.number, "3 " .. RED .. " 50", "after the BERRIES, with their number")
t.equal(#engine.Bag.listPocket({}, "BERRY_POUCH"), 1, "and only while one is chosen")
t.equal(#pockets.BERRY_POUCH, 1, "the pocket has what it had")
engine.BagSkin.chooseBerry({}, function() end, "blender")
t.equal(#chosen .. asked, "1blender", "not for the BERRY BLENDER")
pockets.BERRY_POUCH = {}
t.check(engine.NativesBerry.playerHasBerries(), "an APRICORN is enough")
isHere = false
t.check(not engine.NativesBerry.playerHasBerries(), "but only in a yard")
engine.BagSkin.chooseBerry({}, function() end)
t.equal(#chosen, 0, "as in the bag")

-- On the map.
local row = engine.FieldEffects.berryManifest().trees[red]
local bytes = cache:read("gba/berry_trees/" .. row.file)
t.equal(#bytes, 16 * row.height * 4, "a picture as large as any other")
t.check(bytes:sub(1, 16 * 48 * 4) == ("c"):rep(16 * 48 * 4) and bytes:sub(-4) == "\0\0\0\0", "the sprout of any berry")
t.check(cache:read("gba/berry_trees/apricorn_bed_7.rgba") ~= bytes, "each in its colour")
t.finish()
