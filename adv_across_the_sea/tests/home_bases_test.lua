-- Hoenn's SECRET BASES as one home: the YARD DOOR, what may not cover it, who
-- works in which base, HIRE in the PC's lists, and the yard they share.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local BaseDoor, BasePc = Kit.module("BaseDoor"), Kit.module("BasePc")
local HoennBases, HomeClerks = Kit.module("HoennBases"), Kit.module("HomeClerks")
local HomeWorks, Homes = Kit.module("HomeWorks"), Kit.module("Homes")
local PenVisitors, PlaceBaseYard = Kit.module("PenVisitors"), Kit.module("PlaceBaseYard")
local TREE, RED = "EM_SECRET_BASE_TREE1", "EM_SECRET_BASE_RED_CAVE1"
local none = function() end

-- The engine, with a base of 10 by 8: a wall above and floor below.
local whose, new, number, seen, warps, flags = 0, 1, 161, {}, {}, {}
local PERM = { SOLID_FLOOR = 0, PASS_FLOOR = 1, BEHIND_FLOOR = 2 }
local PIECES = { poster = { 1, 1, 9 }, wide = { 2, 1, 9 }, plant = { 1, 2, 0 }, mat = { 3, 3, 1 },
  fence = { 1, 1, 1, 7 } }
local decor = { PERM = PERM, canPlace = function() return true end,
  isBeh = function(is, name) return is == name end,
  tileBehavior = function(tile) return tile == 7 and "SECRET_BASE_IMPASSABLE" or "NORMAL" end,
  dims = function(id) return PIECES[id][1], PIECES[id][2] end,
  info = function(id) return { permission = PIECES[id][3], tiles = { PIECES[id][4] } } end }
local base = { onMapLoad = none, moveOut = none, moveOutFromOutside = none,
  base = function() return { secretBaseId = number } end, groupOfId = function(id) return math.floor(id / 10) end,
  mapIdForGroup = function(group) return group == 16 and TREE or RED end }
local collision = { canEnter = function() return false end, isArrowWarp = none, tryWarpAt = none,
  isWalkable = function(_, y) return y > 0 end }
local engine = { Map = { current = TREE }, SecretBase = base, Collision = collision, Decorations = decor,
  Runtime = { getSession = function() return { dynamicWarp = { map = "EM_ROUTE119", x = 7, y = 20 } } end },
  Rse = { var = function() return whose end, setVar = function(_, value) new = value end },
  Warp = { request = function(_, _, map, x, y, way) warps[#warps + 1] = ("%s %d,%d %s"):format(map, x, y, way) end },
  Space = { getStore = none }, Flags = { setFlag = function(_, _, flag, isOn) flags[flag] = isOn end },
  Objects = { removeObject = function(id) seen[id] = nil end, addObject = none, syncFlagVisibility = none,
    refreshGraphics = none, copyObjectXYToPerm = none, setObjectXY = function(id, x, y) seen[id] = x .. "," .. y end } }

-- Every base, once.
local maps = {}
for _, visit in ipairs(HoennBases.visits()) do maps[visit.id] = #visit.people end
local count = 0
for _, people in pairs(maps) do
  count = count + 1
  t.equal(people, #HomeClerks.LIST + 3, "the clerks, the door, the poster and the JUKEBOX in each")
end
t.equal(count, 24, "the 24 bases")

-- Who is where.
local kept = {}
local save = { get = function(_, name) return kept[name] end, set = function(_, name, value) kept[name] = value end }
local bases = HoennBases.new(engine)
local numbers = HomeClerks.addFlags({}, HoennBases.HOME, 100, 200)
local clerks = HomeClerks.new(engine, {}, numbers, save, { canCome = function() return true end }, bases)
local objects = { {}, {}, {} }
for _, clerk in ipairs(HomeClerks.listOf(HoennBases.HOME)) do
  objects[#objects + 1] = { flag = numbers[HomeClerks.flag(HoennBases.HOME, clerk.id)] }
end
clerks:settle(TREE, objects)
clerks:settle(RED, objects)
t.equal(clerks:offered()[1].id, "door", "the door comes first in HIRE")
t.equal(clerks:missing(), "YARD DOOR", "and before the yard is improved")
clerks:hire("door")
clerks:hire("shop")
clerks:put("door", 6, 0)
clerks:put("shop", 4, 2)
t.check(not clerks:missing(), "the yard can be improved")
t.equal(seen[4] .. " " .. seen[9], "4,2 6,0", "in their places")
t.equal(flags[100], false, "and in sight")
whose = 1
clerks:showAll()
t.equal(next(seen), nil, "nobody in somebody else's base")
whose = 0

engine.Map.current = "FR_CELADON_HOME"
t.check(clerks:isHired("shop") and not clerks:spot("shop"), "paid in a base, paid in a house, with no place there")
clerks:hired().shop = { x = 1, y = 1 }
engine.Map.current = TREE
t.equal(clerks:spot("shop"), 4, "each home has its own places")

-- The door is walked into from below, and the mat leads back.
local yard = PlaceBaseYard
local door = BaseDoor.new(engine, bases, clerks, { id = yard.id, mat = { x = 13, y = 23 } })
door:install(function(id) return id == "door" end)
t.check(collision.canEnter(nil, 6, 0, { dir = "up", fromX = 6 }), "in from below")
t.check(not collision.canEnter(nil, 6, 0, { dir = "left", fromX = 7 }), "not from its side")
t.check(not collision.canEnter(nil, 5, 0, { dir = "up", fromX = 5 }), "nor through the wall")
collision.tryWarpAt(nil, 6, 0, "up")
engine.Map.current = yard.id
t.check(collision.isArrowWarp(nil, 13, 23, "down") and collision.isArrowWarp(nil, 14, 23, "down"), "both halves")
t.check(not collision.isArrowWarp(nil, 13, 23, "left") and not collision.isArrowWarp(nil, 12, 23, "down"), "only them")
collision.tryWarpAt(nil, 14, 23, "down", { arrow = true })
t.equal(table.concat(warps, " | "), yard.id .. " 13,23 up | " .. TREE .. " 6,1 down", "there and back")
t.equal(new, 0, "the base is told that it keeps its PC")
number = 1
collision.tryWarpAt(nil, 13, 23, "down", { arrow = true })
t.equal(warps[3], "EM_ROUTE119 7,20 down", "with no door to go back to, outdoors")
number, engine.Map.current = 161, TREE

-- What is put in the base leaves the door free.
local function fits(id, x, y) return decor.canPlace(nil, { x = x, y = y }, id) end
t.check(not fits("poster", 6, 0), "no poster over the door")
t.check(fits("poster", 5, 0) and fits("poster", 7, 0), "at its sides")
t.check(not fits("wide", 5, 0) and not fits("wide", 6, 0) and fits("wide", 7, 0), "nor half of a wide one")
t.check(not fits("plant", 6, 1) and not fits("plant", 6, 2) and fits("plant", 6, 3), "nor a plant before it")
t.check(fits("mat", 5, 3) and not fits("fence", 6, 1), "a mat, but nothing that stops who walks")

-- Where the door itself goes.
local taken, posters = {}, {}
local grid = { objectAt = function(x) return taken[x] or 0 end, original = function() return 1 end,
  metatile = function(x) return posters[x] and 2 or 1 end,
  behavior = function(_, y) return y == 0 and "SECRET_BASE_NORTH_WALL" or "NORMAL" end }
local function hangs(x, y) return decor.canPlace(grid, { x = x, y = y }, "door") end
posters[3], taken[4] = true, 2
t.check(hangs(2, 0) and not hangs(2, 1), "on the wall only")
t.check(not hangs(3, 0) and not hangs(4, 0), "not over a poster, nor with somebody before it")

-- Another base: what was bought stays, its places do not.
local left
bases:install(none, function() clerks:leaveBase() left = true end)
engine.Map.current = RED
t.equal(clerks:spot("door"), nil, "a place in one means nothing in another")
base.moveOut()
engine.Map.current = TREE
t.check(left and clerks:isHired("door") and not clerks:spot("door") and not clerks:isAnyHere(), "packed up")
t.check(fits("poster", 6, 0), "and the wall is free")

-- The line of the PC.
local rows = { { op = "multichoice", 0, 0, 6, 0 }, { op = "switch" },
  { op = "compare_var_to_value", var = 1, value = 0 }, { op = "goto_if", target = "a" },
  { op = "compare_var_to_value", var = 1, value = 2 }, { op = "goto_if", target = "exit" },
  { op = "compare_var_to_value", var = 1, value = 127 }, { op = "goto_if", target = "exit" } }
local out, answers = BasePc.withLine(rows, 3900, 2, "hire"), {}
for i, row in ipairs(out) do
  if row.op == "compare_var_to_value" then answers[#answers + 1] = row.value .. "=" .. tostring(out[i + 1].target) end
end
t.equal(out[1][3] .. " " .. table.concat(answers, " "), "3900 2=hire 0=a 3=exit 127=exit", "HIRE before EXIT")
t.equal(rows[5].value, 2, "the engine's rows are left alone")

-- The yard: beds of its own, and nobody in its pen that lives in another.
local beds = {}
for _, place in ipairs(Homes.places) do
  for _, who in ipairs(place.people or {}) do
    if who.tree then
      t.check(not beds[who.tree], "a bed of its own: " .. who.tree)
      beds[who.tree] = place.id
    end
  end
end
t.equal(beds[114] .. beds[125], yard.id .. yard.id, "Hoenn's beds")
local lives, species = {}, emerald.species.byName
for region, list in pairs(PenVisitors.LISTS) do
  for _, group in ipairs(list) do
    for _, name in ipairs(group.species) do
      t.check(species["SPECIES_" .. name] and not lives[name], name .. " exists, and comes only to " .. region)
      lives[name] = region
    end
  end
end
local works = HomeWorks.new(engine, Homes.places, numbers, {}, function() return bases:home() end)
t.check(#works:offered() >= 3, "HIRE has the yard's improvements in any base")

t.finish()
