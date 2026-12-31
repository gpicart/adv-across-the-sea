-- The yard of a house of the player's: who and what is in it, the garden that
-- a GARDENER looks after, on the engine's own berry trees, and what is bought.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local HomeGarden, HomeWorks = Kit.module("HomeGarden"), Kit.module("HomeWorks")
local HomeYard, Homes = Kit.module("HomeYard"), Kit.module("Homes")
local MapGrid, OwnScripts = Kit.module("MapGrid"), Kit.module("OwnScripts")
local OwnCalendar = Kit.module("OwnCalendar")
local home, place = Homes.places[1], Homes.places[2]
local yard = place.yard

-- Its map, as gpicart painted it.
local grid = MapGrid.new(place, {})
for _, row in ipairs(place.people) do t.check(grid:isOpen(row[2], row[3]), row.name .. " is on the ground") end
t.equal(home.doors[2].to .. home.doors[2].at, place.id .. "3", "the back door leads to the yard")
local mat, out = place.doors[1], place.doors[3]
t.equal(out[1] .. "," .. out[2] .. out[3], mat[1] .. "," .. (mat[2] - 1) .. "landing", "right before its mat")
for _, door in ipairs(place.doors) do t.equal(door.to .. door.at, home.id .. "2", "they lead back") end
t.equal(place.people[1].name .. " " .. place.people[5].name, "bush9 bed1", "who hides a bed is found first")
local names = {}
for i, bed in ipairs(yard.beds) do names[bed[1] .. "," .. bed[2]] = i end
for _, thing in ipairs(place.things) do
  if thing[1] == "bed" then t.check(names[thing[2] .. "," .. thing[3]], "a bed drawn is a bed") end
end

-- The engine's trees, with a clock of our own: berry 1 takes an hour a stage.
local trees = { STAGE_BERRIES = 5, seen = 0 }
local all = {}
function trees.state() return all end
function trees.stageDuration() return 60 end
function trees.water(id)
  if all[id] then all[id]["watered" .. all[id].stage] = true end
end
function trees.grow(tree)
  tree.stage = tree.stage == 5 and 2 or tree.stage + 1
  if tree.stage == 5 then
    tree.berryYield = tree.watered1 and tree.watered2 and tree.watered3 and tree.watered4 and 6 or 2
  end
end
function trees.timeUpdate() for _ in pairs(all) do trees.seen = trees.seen + 1 end end
function trees.berryToItem(berry) return 132 + berry end
local kept, set, vars = {}, {}, {}
local save = { get = function(_, name) return kept[name] end, set = function(_, name, value) kept[name] = value end }
local engine = { BerryTrees = trees, Map = { current = place.id }, Space = { getStore = function() end },
  Flags = { setVar = function(_, _, var, value) vars[var] = value end,
    getFlag = function(_, _, flag) return set[flag] end,
    setFlag = function(_, _, flag, isOn) set[flag] = isOn end } }
local flags = Homes.story.flags
local garden = HomeGarden.new(engine, Homes.places, function(name) return set[flags[name]] == true end, save)
garden:install()
local function plant(id) all[id] = { berry = 1, stage = 1, minutesUntilNextStage = 60, berryYield = 0 } end
plant(90) plant(5)
trees.timeUpdate(nil, 60)
t.equal(trees.seen .. " " .. all[90].stage, "2 1", "without a GARDENER they are the engine's")

local works = HomeWorks.new(engine, Homes.places, flags, emerald.items.byName,
  function() return engine.Map.current end)
t.equal(#works:offered(), 0, "nothing to improve outside of a house")
engine.Map.current = home.id
local cleared, gardener = works:offered()[1], works:offered()[2]
for _, work in ipairs(works:offered()) do t.check(works:icon(work), work.name .. " has a picture") end
works:buy(gardener)
t.check(works:isDone(gardener) and not works:isDone(cleared), "each one by itself")
local isShared = true
for _, other in ipairs(Homes.places) do
  if other.yard then isShared = isShared and set[flags[other.yard.key .. "_GARDENER"]] == true end
end
t.check(isShared, "and in every yard")
local mine = place.yard.key .. "_GARDEN"
set[flags[mine]] = true
works:share()
local missing = 0
for _, other in ipairs(Homes.places) do
  if other.yard and not set[flags[other.yard.key .. "_GARDEN"]] then missing = missing + 1 end
end
t.equal(missing, 0, "what one yard had before goes to the others")
local first, second = works:offered()[3], works:offered()[4]
t.equal(works:missing(second), first.name, "PEN 2 waits for PEN 1")
works:buy(first)
t.check(not works:missing(second) and not works:missing(first), "and no longer")
engine.Map.current = place.id
trees.seen = 0
trees.timeUpdate(nil, 230)
t.equal(trees.seen .. " " .. all[90].stage, "1 4", "with one, the engine sees the others")
t.equal(all[90].minutesUntilNextStage, 10, "and the minutes are the same")
local asks = garden:handlers()
asks.gardenBasket()
t.equal(vars[OwnCalendar.RESULT], 0, "nothing is picked yet")
trees.timeUpdate(nil, 10)
t.equal(all[90].stage .. " " .. garden:basket(yard)["1"], "2 6", "picked when ripe, always watered, and planted again")
trees.timeUpdate(nil, 60 * 24 * 365)
t.equal(all[90].stage > 1 and garden:basket(yard)["1"], 999, "a year away kills nothing, and the basket has an end")
asks.gardenBasket()
t.equal(vars[OwnCalendar.RESULT] .. " " .. vars[OwnScripts.GIFT] .. " " .. vars[OwnScripts.GIFTS], "1 133 999",
  "what is given")
asks.gardenTaken()
t.check(not garden:next(yard), "and is given once")
all[90].stage, all[90].berryYield = 5, 3
trees.timeUpdate(nil, 0)
t.equal(garden:basket(yard)["1"], 3, "what was ripe before is picked too")

-- Hoenn's script, for the beds.
local events = { JO_A = { objects = { { berryTreeId = 0x30050, scriptKey = "fruit" } } },
  MAP_A = { objects = { {}, { berryTreeId = 1, scriptKey = "tree" } } },
  [place.id] = { objects = { { berryTreeId = 90 }, { scriptKey = "own" } } } }
HomeGarden.bringScript(events, place.id)
t.equal(events[place.id].objects[1].scriptKey .. events[place.id].objects[2].scriptKey, "treeown", "Hoenn's beds")
t.equal(#HomeYard.FLAGS, 7, "what a yard keeps")
t.finish()
