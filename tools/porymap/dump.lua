-- What tools/porymap/build.py and read.py need of the mod and of the player's
-- imports of FireRed and Emerald, written in a folder: Johto's maps as they are in the
-- mod's files, its insides by tools/porymap/rooms.lua, and the pictures of the
-- ground, the buildings, the furniture and the people.
--
--   luajit tools/porymap/dump.lua <import of FireRed> <that of Emerald> <folder to write in>
--
-- Run from the repository's root, with .upstream/ there (tools/upstream.sh).
-- They are <save folder>/firered/ and emerald/; they hold data of the games, and
-- so does what is written: never commit it.
local from, hoenn = assert(arg[1], "where is FireRed's import?"), assert(arg[2], "where is Emerald's?")
local to = assert(arg[3], "where to write?")
package.path = "./?.lua;.upstream/?.lua;" .. package.path
local function mod(name) return require("adv_across_the_sea.src." .. name) end
local NativePack = require("src.import.gba.native_pack")
local Json, Rooms = dofile("tools/porymap/json.lua"), dofile("tools/porymap/rooms.lua")
local GroundBlocks, HostTiles, MapGrid = mod("GroundBlocks"), mod("HostTiles"), mod("MapGrid")
local Johto, MapThings, OwnPictures, Picture = mod("Johto"), mod("MapThings"), mod("OwnPictures"), mod("Picture")
local Apricorns = mod("Apricorns")
local FruitTrees, HeroClothes, JohtoHeroes = mod("FruitTrees"), mod("HeroClothes"), mod("JohtoHeroes")
local OwExtract = require("src.import.gba.ow_extract")
local PEOPLE = require("src.core.game3.constants.firered.event_objects").byName
local HOENNS_PEOPLE = require("src.core.game3.constants.emerald.event_objects").byName

local CELL, SIZE = 16, 256
local GENERAL = 0x280 -- blocks before it are in every set of FireRed's towns
local PERSON = 32 -- how high one is
local CLEAR = "\0\0\0\0"

local function readFile(path)
  local file = io.open(path, "rb")
  if not file then return nil end
  local bytes = file:read("*a")
  file:close()
  return bytes
end

local function writeFile(name, bytes)
  local file = assert(io.open(to .. "/" .. name, "wb"))
  file:write(bytes)
  file:close()
end

local tiles = HostTiles.new({ ROOT = "data/generated/gba/", read = function(_, rel)
  return readFile(from .. "/" .. rel)
end }, NativePack.decodePalettes)

local function rgba(color)
  if not color then return CLEAR end
  local r, g, b = Picture.rgb(color)
  return string.char(r, g, b, 255)
end

-- A thing that is one piece of the ground, as a log of a fence, is painted as
-- part of it.
local function isGround(thing)
  if not thing.blocks or thing.steps or thing.cells[1] * thing.cells[2] > 1 then return false end
  return #thing.blocks == 1 and thing.blocks[1][1] < GENERAL
end

local function cellsOf(place, grid)
  local ground, loose = {}, {}
  for _, row in ipairs(place.things or {}) do
    local thing = MapThings[row[1]]
    if isGround(thing) then
      ground[row[3] * grid.width + row[2]] = thing.blocks[1][1]
    else
      loose[#loose + 1] = { row[1], row[2], row[3] }
    end
  end
  local cells = {}
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      local own = ground[y * grid.width + x]
      local cell = grid:cell(x, y, { [y * grid.width + x] = own and true or nil })
      local block = own or GroundBlocks.ledgeAt(grid, x, y) or GroundBlocks.at(grid, x, y)
      cells[#cells + 1] = { block, cell.coll, cell.elev, cell.behavior }
    end
  end
  return cells, loose
end

local function borderOf(place)
  local row = place.border:rep(2)
  local grid, out = MapGrid.new({ id = place.id, grid = row .. "\n" .. row }), {}
  for y = 0, 1 do
    for x = 0, 1 do out[#out + 1] = GroundBlocks.at(grid, x, y) end
  end
  return out
end

-- A fruit tree is told apart by what grows on it: tree_cheri,
-- tree_red_apricorn.  A bed of earth, which has what the player plants, is
-- seen with an ORAN tree.
local function nameOf(row)
  if row[1] == "OBJ_EVENT_GFX_BERRY_TREE" and row.tree then return "tree_oran" end
  if row[1] ~= FruitTrees.WHO then return row[1] end
  local _, item = FruitTrees.of(row)
  return "tree_" .. item:match("^ITEM_(.+)$"):gsub("_BERRY$", ""):lower()
end

local function events(place)
  local out = { people = {}, signs = {}, doors = {}, buried = {}, scenes = {} }
  for i, row in ipairs(place.people or {}) do
    out.people[i] = { who = nameOf(row), x = row[2], y = row[3], facing = row[4], name = row.name }
  end
  for i, row in ipairs(place.signs or {}) do out.signs[i] = { x = row[1], y = row[2] } end
  for i, row in ipairs(place.doors or {}) do
    out.doors[i] = { x = row[1], y = row[2], way = row[3], to = row.to, at = row.at }
  end
  for i, row in ipairs(place.buried or {}) do out.buried[i] = { x = row[1], y = row[2], item = row[3] } end
  for i, scene in ipairs(place.scenes or {}) do
    for _, cell in ipairs(scene.cells or {}) do
      table.insert(out.scenes, { x = cell[1], y = cell[2], scene = i })
    end
  end
  return out
end

-- The yards of the houses to buy (src/Homes.lua) have no letters: each reads
-- the file it was painted in by itself, and src/PaintedMaps.lua lists none.
local function fileOf(place)
  for name, value in pairs(package.loaded) do
    if place.painted and value == place.painted then return name:match("[^.]+$") end
  end
end

local PLACES, byId = {}, {}
for _, place in ipairs(Johto.places) do PLACES[#PLACES + 1] = place end
for _, place in ipairs(mod("Homes").places) do
  -- One that is like a map of Emerald has blocks that pokefirered lacks.
  if fileOf(place) and not (place.like or ""):find("^EM_") then PLACES[#PLACES + 1] = place end
end
for _, place in ipairs(PLACES) do byId[place.id] = place end

local function mapOf(place)
  local grid = MapGrid.new(place, byId)
  local cells, things = cellsOf(place, grid)
  return { id = place.id, width = grid.width, height = grid.height, mapType = place.mapType,
    border = borderOf(place), cells = cells, things = things, connections = place.connections or {},
    events = events(place), file = not place.grid and fileOf(place) or nil }
end

-- The rows of a picture `width` cells wide and `high` cells high; `at(x, y)`
-- is the colour of a pixel.
local function pixels(width, high, at)
  local out = {}
  for y = 0, high * CELL - 1 do
    for x = 0, width * CELL - 1 do out[#out + 1] = rgba(at(x, y)) end
  end
  return table.concat(out)
end

-- A thing made of blocks, as src/MapBlocks.lua and src/BlockPainter.lua put it.
-- Some have none in a corner; of the columns in `onGround` only the building is
-- seen, and of the top of a roof, what goes over the people: the grass of its
-- blocks would hide the trees behind it.
local function ofBlocks(thing)
  local nature, tops = thing.onGround and tiles:nature(), #thing.blocks - thing.cells[2]
  return function(x, y)
    local column, row = math.floor(x / CELL) + 1, math.floor(y / CELL) + 1
    local block, at = thing.blocks[row][column], y % CELL * CELL + x % CELL
    local isTop = row <= tops and not (nature and thing.onGround[column])
    local color = block and (tiles:block(block, "over")[at] or not isTop and tiles:block(block, "under")[at])
    local isBare = nature and thing.onGround[column] and nature[color]
    return color and not isBare and color or nil
  end
end

local function ofDrawing(picture, high)
  local above = high * CELL - picture.height
  return function(x, y)
    y = y - above
    return x < picture.width and y >= 0 and picture.pixels[y * picture.width + x] or nil
  end
end

local rooms = Rooms.new(mod, tiles, rgba)

local function writeThings()
  local out = {}
  for name, thing in pairs(MapThings) do
    if not isGround(thing) then
      local high, width = thing.blocks and #thing.blocks or thing.high, thing.cells[1]
      writeFile("thing-" .. name .. ".rgba",
        pixels(width, high, thing.blocks and ofBlocks(thing) or ofDrawing(thing.draw(tiles), high)))
      out[#out + 1] = { name = name, width = width, high = high, deep = thing.cells[2], flat = thing.flat }
    end
  end
  for _, piece in ipairs(rooms:furniture(function(name, width, high, at)
    writeFile("thing-" .. name .. ".rgba", pixels(width, high, at))
  end)) do out[#out + 1] = piece end
  table.sort(out, function(a, b) return a.name < b.name end)
  return out
end

-- Ethan's and Lyra's steps: drawn over Red's, as in the game.
local function heroSteps(name)
  local file = from .. "/data/generated/gba/ow/" .. PEOPLE.OBJ_EVENT_GFX_RED_NORMAL
  local red = assert(OwExtract.decodeMeta(readFile(file .. ".meta")))
  red.pixels = readFile(file .. ".rgba")
  return HeroClothes.dress(JohtoHeroes[name], "NORMAL", red).pixels
end

-- Who is seen as in FireRed or in Emerald.
local function lentSheet(who)
  local isKantos = who.from == "kanto"
  local names = isKantos and PEOPLE or HOENNS_PEOPLE
  return readFile((isKantos and from or hoenn) .. "/data/generated/gba/ow/" .. names[who.lent] .. ".rgba")
end

-- The people drawn for the mod, each standing and seen from the front.
local function writePeople()
  local drawn, out = Johto.drawn, {}
  local pictures = OwnPictures.new(drawn, 0)
  pictures:lend(heroSteps)
  pictures:borrow(lentSheet)
  for _, name in ipairs(drawn.order) do
    if drawn.cast[name] then
      local sheet, width = pictures:walk(name), drawn.cast[name].wide and 32 or 16
      writeFile("person-" .. name .. ".rgba", sheet:sub(1, width * PERSON * #CLEAR))
      out[#out + 1] = { name = name, width = width, height = PERSON }
    end
  end
  return out
end

-- Emerald's trees and ours, by name, each with what gives its picture.
local function allTrees()
  local sheets, trees = hoenn .. "/data/generated/gba/berry_trees/", {}
  local emeralds = dofile(sheets .. "manifest.lua").trees
  for _, tree in ipairs(emeralds) do
    tree.read = function() return readFile(sheets .. tree.file) end
    trees["tree_" .. tree.sheet] = tree
  end
  for number, apricorn in ipairs(Apricorns.LIST) do
    local tree = Apricorns.entry(number, emeralds[1])
    tree.read = function() return Apricorns.bytes(apricorn) end
    trees["tree_" .. tree.sheet] = tree
  end
  return trees
end

-- The grown trees with their fruit, one for each kind there is in Johto.
local function addTrees(people)
  local trees, seen = allTrees(), {}
  for _, place in ipairs(PLACES) do
    for _, who in ipairs(events(place).people) do
      local tree = trees[who.who]
      if tree and not seen[who.who] then
        seen[who.who] = true
        local frame = tree.frames[tree.stages[#tree.stages].anim[1].frame + 1]
        local row = tree.width * #CLEAR
        writeFile("person-" .. who.who .. ".rgba",
          tree.read():sub(frame.y * row + 1, (frame.y + frame.h) * row))
        people[#people + 1] = { name = who.who, width = frame.w, height = frame.h }
      end
    end
  end
  return people
end

-- The two layers of each block of the maps that is not in every set.
local function writeBlocks(maps)
  local seen, order = {}, {}
  local function note(block)
    if block >= GENERAL and not seen[block] then seen[block], order[#order + 1] = true, block end
  end
  for _, map in ipairs(maps) do
    for _, cell in ipairs(map.cells) do note(cell[1]) end
    for _, block in ipairs(map.border) do note(block) end
  end
  table.sort(order)
  local out = {}
  for _, block in ipairs(order) do
    for _, layer in ipairs({ "under", "over" }) do
      local colors = tiles:block(block, layer)
      for at = 0, SIZE - 1 do out[#out + 1] = rgba(colors[at]) end
    end
  end
  writeFile("blocks.rgba", table.concat(out))
  return order
end

-- A map with the letters of another one, as the National Park in its contest,
-- is painted with it.
local maps, insides, seen = {}, {}, {}
for _, place in ipairs(PLACES) do
  local ground = place.grid or not place.room and place.painted
  if ground and not place.like and not seen[ground] then
    seen[ground], maps[#maps + 1] = true, mapOf(place)
  elseif place.room then
    insides[#insides + 1] = rooms:map(place, events(place))
  end
end
writeFile("johto.json", Json.write({
  maps = maps, blocks = writeBlocks(maps), things = writeThings(), people = addTrees(writePeople()),
  rooms = insides, sets = rooms:write(writeFile),
}))
print(("%d maps and %d insides in %s"):format(#maps, #insides, to))
