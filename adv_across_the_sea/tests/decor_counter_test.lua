-- The counter of decorations of Celadon's DEPT. STORE: what it sells, the
-- list that comes up at once, what stands on the glass, and its words.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local DecorCounter, OwnEvents = Kit.module("DecorCounter"), Kit.module("OwnEvents")
local OwnScripts, Homes = Kit.module("OwnScripts"), Kit.module("Homes")
local _, emerald = Kit.constants()
local LIST = 3000

-- What there is: a decoration of each kind, twice.
local kinds = { [0] = "DESK", "CHAIR", "PLANT", "ORNAMENT", "MAT", "POSTER", "DOLL", "CUSHION" }
local decorations = {}
for id = 1, 16 do decorations[id] = { category = (id - 1) % 8 } end
local box = { data = function() return { decorations = decorations, categoryNames = kinds } end }
local byKey = { a = { kind = "decorations", items = { 7, 1, 2, 3, 4 } },
  b = { kind = "decorations", items = { 6, 5, 8, 1 } }, c = { items = { 9, 10 } } }
local engine = { DecorBox = box, Marts = { _byKey = byKey, ensure = function() end }, Multichoice = { LISTS = {} } }
local names = DecorCounter.add(engine, LIST)
local sold = {}
for i, list in ipairs(DecorCounter.LISTS) do sold[i] = table.concat(byKey[names.marts[list.name]].items, " ") end
t.equal(table.concat(sold, "|"), "1 2 3|4|6 5|7 8",
  "what shops sell, once, kind by kind; no items, nor what is only won")
t.equal(#engine.Multichoice.LISTS[LIST].labels, #DecorCounter.LISTS + 1, "the kinds, and a way out")

-- The list comes up without BUY and QUIT, and closes to who sells.
local drawn, handled, closed, leaves = 0, 0, 0, false
local skin = { show = function(shop) shop.state = "root" end, draw = function() drawn = drawn + 1 end,
  handleInput = function(shop)
    handled = handled + 1
    if leaves then shop.state = "root" end
  end }
DecorCounter.install(skin)
local shop = { close = function() closed = closed + 1 end }
skin.show(shop, { mart = byKey[names.marts.decorDolls] })
skin.draw(shop)
t.equal(drawn, 0, "BUY and QUIT are not seen")
skin.handleInput(shop)
t.equal(shop.state .. " " .. shop.mode .. " " .. handled, "list buy 0", "the list")
skin.draw(shop)
skin.handleInput(shop)
t.equal(drawn .. " " .. handled .. " " .. closed, "1 1 0", "and then it is the engine's")
leaves = true
skin.handleInput(shop)
t.equal(closed, 1, "until it is left")
skin.show(shop, { mart = byKey.c })
skin.draw(shop)
skin.handleInput(shop)
t.equal(shop.state .. " " .. drawn .. " " .. handled .. " " .. closed, "root 2 3 1", "other shops are as they were")

-- What stands on the glass.
local doll, clerk = { def = { raised = 7 } }, { def = {} }
local objects = { forDraw = function() return { doll, clerk, {} } end }
DecorCounter.raise(objects)
t.equal(#objects.forDraw() .. " " .. doll.raiseY .. " " .. tostring(clerk.raiseY), "3 -7 nil", "only that")

-- What is said.
local out = { scripts = {}, texts = {} }
local writer = OwnScripts.new({ flags = {}, vars = {}, items = {}, songs = {}, specials = emerald.specials.byName,
  marts = names.marts, lists = names.lists }, out)
local store = OwnEvents.of(Homes, DecorCounter.visit(DecorCounter.CELADON), writer, function() return 1 end)
for key, words in pairs(out.texts) do Kit.fits(t, words, key) end
t.equal(store.objects[2].elevation .. " " .. store.objects[2].raised, "13 7", "over the case")
local targets, shops = {}, 0
for _, rows in pairs(out.scripts) do
  for _, row in ipairs(rows) do
    if row.op == "goto" or row.op == "goto_if" then targets[row.target] = true end
    if row.op == "pokemart" then shops = shops + 1 end
  end
end
for key in pairs(targets) do t.check(out.scripts[key], "a script goes on in " .. key) end
t.equal(shops, 2 * #DecorCounter.LISTS, "each list, from the case and from beside them")

-- In Goldenrod City nobody of the floor's own is in the way.
local taken = {}
for _, place in ipairs(Kit.module("Johto").places) do
  for _, who in ipairs(place.id == DecorCounter.GOLDENROD and place.people or {}) do
    taken[who[2] .. "," .. who[3]] = true
  end
end
t.check(next(taken), "its floor is there")
for _, who in ipairs(DecorCounter.visit(DecorCounter.GOLDENROD).people) do
  t.check(not taken[who[2] .. "," .. who[3]], who[1] .. " has a place")
end

t.finish()
