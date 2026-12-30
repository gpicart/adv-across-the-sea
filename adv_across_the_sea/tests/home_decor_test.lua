-- Decorating a house of the player's: where things go in its room, the blocks
-- a piece makes of it, what is kept, and the row of the PC.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local _, emerald = Kit.constants()
local Behaviors = require("src.core.game3.mb")
local DecoratedRoom, HomeDecor, HomePc = Kit.module("DecoratedRoom"), Kit.module("HomeDecor"), Kit.module("HomePc")
local RoomBlocks, Homes = Kit.module("RoomBlocks"), Kit.module("Homes")
local OwnScripts = Kit.module("OwnScripts")
local home = Homes.places[1]
local FIRST, BALLOON, TABLE, TOP = 0x200, 312, 150, 208

-- The rules of the engine that a room asks for.
local decor = { PRIMARY = FIRST, MAX_SECRET_BASE = 16,
  layerType = function(tile) return (tile == TOP or tile == TOP + 1) and 0 or 1 end,
  tileBehavior = function(tile)
    return Behaviors.id(tile == BALLOON and "SECRET_BASE_BALLOON" or "HOLDS_SMALL_DECORATION")
  end,
  isBeh = function(behavior, name) return behavior == Behaviors.id(name) end,
  isSprite = function(id) return id >= 76 end, dims = function() return 1, 1 end,
  canPlace = function(grid) return not grid.isBase end, showOnMap = function() return true end,
  context = function(_, isRoom) return isRoom and "bedroom" or "base" end,
  inUse = function() return { true }, {} end,
}
local pair = Homes.tag .. home.id
local engine = { Behaviors = Behaviors, Decorations = decor, Map = { current = home.id }, Tiles = { _pairs = {},
    get = function(name) return "picture of " .. name end, prefetch = function() end },
  Interactions = { behaviors = {}, layers = { [pair] = {} } },
  Field = {}, SecretBase = { fieldGrid = function() return { metatile = function() return 7 end,
    behavior = function(x) return x == 1 and 0 or 9 end } end,
    initDecorationSprites = function(_, _, grid) return grid.behavior(1, 1) .. " " .. grid.behavior(2, 1) end,
    onMapLoad = function() end, startScript = function(name) return name end },
  DecorBox = { inventories = function() return { [6] = { 77, 77, 77, 80 } } end } }

-- The room.
for i, row in ipairs(home.decor) do t.equal(#row, home.room.width, "row " .. i) end
t.equal(#home.decor, home.room.height, "a row for each line")
local blocks = RoomBlocks.new(home)
local own = #blocks.list
local pieces = { layers = function() return { [0] = 5 }, { [1] = 6 } end }
local forgotten = 0
local room = DecoratedRoom.new(home, blocks, pair, pieces, engine, function() forgotten = forgotten + 1 end)
engine.Interactions.behaviors[pair] = blocks:behaviors()
local all = #blocks.list
t.check(all >= own + 16 * 9, "with blank ones for all that fits")
t.equal(next((room:paint(blocks.list[all]))), nil, "that show nothing")
local function tells(x, y) return blocks.list[blocks.numbers[y * home.room.width + x + 1]].behavior end
t.equal(tells(4, 5), 0, "the floor takes anything")
t.equal(tells(3, 0), Behaviors.id("SECRET_BASE_NORTH_WALL"), "a wall for posters")
t.equal(tells(8, 3), Behaviors.id("SECRET_BASE_TRAINER_SPOT"), "nothing goes before the PC")
t.equal(tells(6, 9) .. " " .. tells(8, 2), "101 131", "the way out and the PC are as they were")
for y = 0, home.room.height - 1 do
  for x = 0, home.room.width - 1 do
    local letter = home.decor[y + 1]:sub(x + 1, x + 1)
    local isFree = blocks:cell(x, y).coll == 0
    local isWay = x == 6 and (y == 9 or y == 1)
    t.check(isFree == (letter == "f" or letter == "k") or isWay, ("%d,%d is %s"):format(x, y, letter))
  end
end

-- A block for a cell with something on it.
local number = room:put(4, 5, TABLE)
t.equal(number .. " " .. #blocks.list, own + 1 .. " " .. all, "the first of the blank ones")
t.equal(room:put(4, 5, TABLE), number, "and only one")
t.equal(room:tileAt(4, 5), TABLE, "what stands there")
t.equal(engine.Interactions.behaviors[pair][number], Behaviors.id("HOLDS_SMALL_DECORATION"), "what it does")
t.equal(room:put(5, 5, BALLOON) + 4, room:put(6, 5, TABLE), "a balloon brings what is left of it")
t.equal(room:bare(3, 1, TOP + 1) .. " " .. room:bare(3, 4, TOP), TOP .. " " .. TOP, "no rock behind a plant")
room.room = { paint = function() return { [0] = 1, [2] = 1 }, {} end }
local under, over = room:paint(blocks.list[number])
t.equal(under[0] .. under[2] .. over[1], "516", "the piece, over the floor of that cell")
engine.Tiles._pairs[pair] = "old"
room:refresh()
room:refresh()
t.equal(forgotten .. tostring(engine.Tiles._pairs[pair]), "1nil", "painted again, once")
local part
room.partOf = function() return part end
room:watch()
t.equal(forgotten, 1, "always day without the day and night mod")
part, engine.Tiles._pairs[pair] = "night", "old"
room:watch()
room:watch()
t.equal(forgotten .. tostring(engine.Tiles._pairs[pair]) .. blocks.part, "2nilnight", "painted again once at night")
t.check(not room.room, "with the light of the hour")
room:clear(4, 5)
t.check(not room:tileAt(4, 5), "put away")
t.equal(room:put(1, 7, TABLE), number, "its number is for the next one")
room:empty()
t.check(#blocks.list < FIRST, "no block is taken for one of Emerald's")
t.equal(blocks:layout().borderMids[1], own, "the dark around the room stays dark")

-- What is kept, and what the engine is told.
local kept, put = {}, {}
local save = { get = function(_, name) return kept[name] end, set = function(_, name, value) kept[name] = value end }
function engine.Field.setMetatile(x, y, block) put = { x, y, block } end
local house = HomeDecor.new(engine, { [home.id] = room }, save)
house:install()
local list = decor.context({}, true)
t.equal(#list.items .. " " .. list.size, "16 16", "sixteen places to begin with")
list.items[1], list.pos[1] = 77, 0x45
t.equal(kept.homeDecor[home.id].items[1], 77, "written in the save")
engine.Field.setMetatile(4, 5, FIRST + TABLE)
t.check(put[3] > own and put[3] < FIRST, "Emerald's block becomes the room's")
t.equal(engine.SecretBase.fieldGrid().metatile(4, 5), FIRST + TABLE, "and is still Emerald's for its rules")
t.equal(engine.SecretBase.fieldGrid().metatile(1, 1), 7, "the rest is not touched")
engine.Field.setMetatile(4, 5, 3)
t.equal(put[3] .. tostring(room:tileAt(4, 5)), "3nil", "the floor again")
local inBase, inRoom = decor.inUse({}, 6)
t.check(inBase[1] and inBase[2] and not inBase[3] and #inRoom == 0, "one in the base, one in the house, one free")
for i = 1, 16 do list.items[i] = 77 end
t.check(decor.context({}, true).size > 16 and decor.canPlace({}, {}, 77), "one more doll, however many there are")
for i = 1, 16 do list.items[i] = 0 end
local function floor(behavior, who)
  return { isBase = true, behavior = function() return behavior end, objectAt = function() return who end }
end
local free, spot = floor(0), { x = 1, y = 1 }
t.check(decor.canPlace(free, spot, 77) and not decor.canPlace(free, spot, 4), "a doll on the floor, and no poster")
t.check(not decor.canPlace(floor(0, 3), spot, 77) and not decor.canPlace(floor(0, 0), spot, 77), "but on nobody")
t.check(not decor.canPlace(floor(Behaviors.id("SECRET_BASE_TRAINER_SPOT")), spot, 77), "nor where the way is kept free")
t.equal(engine.SecretBase.initDecorationSprites(0, {}), Behaviors.id("HOLDS_LARGE_DECORATION") .. " 9",
  "and it is shown there")
t.check(HomeDecor.decorates(Homes, home.id) and not HomeDecor.decorates(Homes, "FR_CELADON_CITY"), "which maps")
engine.Map.current = "FR_CELADON_CITY"
t.equal(decor.context({}, true) .. " " .. decor.context({}, false), "bedroom base", "nothing changes anywhere else")
engine.Field.setMetatile(4, 5, FIRST + TABLE)
t.equal(put[3], FIRST + TABLE, "nor a block")
engine.Map.current = home.id

-- The hour changes with the player inside.
part = "morning"
t.equal(engine.Tiles.get("other") .. " " .. blocks.part, "picture of other night", "another map's pictures")
t.equal(engine.Tiles.get(pair) .. " " .. blocks.part, "picture of " .. pair .. " morning", "and the room's")
part = nil
engine.Tiles.prefetch(pair)
t.equal(blocks.part, nil, "asked for beforehand too")

-- Dolls.
local events = { objects = { { localId = 1 } } }
HomeDecor.addDolls(events, emerald)
t.equal(#events.objects .. " " .. events.objects[15].localId, "15 15", "fourteen after who is there")
t.equal(events.objects[15].flag, emerald.flags.byName.FLAG_DECORATION_14, "the last one's flag")

-- The PC.
local pressed, chosen = "a", nil
local menu = { mode = "root", open = true, cursor = 3, _rootEntries = function()
  return { { id = "storage" }, { id = "player" }, { id = "quit" } }
end }
function menu.handleInput() chosen = menu._rootEntries()[menu.cursor].id .. menu.cursor end
local isHome, opened = true, nil
HomePc.install({ PcMenu = menu, Audio = { playSe = function() end } }, function() return isHome end, {
  { id = "decorate", label = "DECORATE", open = function(_, done) opened = done end },
  { id = "hire", label = "HIRE", open = function() opened = "hire" end },
})
local input = { wasPressed = function(_, button) return button == pressed end }
menu.handleInput(input)
t.equal(menu.mode, "rse_child", "DECORATE opens")
opened()
t.equal(menu.mode, "root", "and comes back")
menu.cursor = 4
menu.handleInput(input)
t.equal(opened, "hire", "and so does HIRE")
menu.mode, menu.cursor = "root", 5
menu.handleInput(input)
t.equal(chosen, "quit3", "LOG OFF has the number a script knows")
menu.cursor = 1
menu.handleInput(input)
t.equal(chosen, "storage1", "and the others theirs")
isHome = false
t.equal(#menu._rootEntries(), 3, "no other PC decorates")

-- The present.
local out = { scripts = {}, texts = {} }
OwnScripts.new({ flags = {}, vars = { CELADON_HOME_PRESENT = 9 }, songs = emerald.songs.byName,
  decorations = emerald.decorations.byName }, out):scene("present", {}, home.scenes[1].steps)
for key, words in pairs(out.texts) do Kit.fits(t, words, key) end
local given = {}
for _, row in ipairs(out.scripts.present) do
  if row.op == "adddecoration" then given[#given + 1] = row[1] end
end
t.equal(table.concat(given, " "), "4 101 77", "a table, a cushion and a doll")

t.finish()
