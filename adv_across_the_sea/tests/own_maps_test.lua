-- Maps written with letters: what each cell does, the files the engine reads
-- them from, and how they are added to the game's.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local NativePack = require("src.import.gba.native_pack")
local MapGrid, MapBlocks = Kit.module("MapGrid"), Kit.module("MapBlocks")
local GroundBlocks, Picture = Kit.module("GroundBlocks"), Kit.module("Picture")
local OwnImport, OwnMaps, RegionCache = Kit.module("OwnImport"), Kit.module("OwnMaps"), Kit.module("RegionCache")
local HostTiles = Kit.module("HostTiles")

-- Plain boxes for what stands on it.
local ROOF, DOOR = { 200, 0, 0 }, { 0, 0, 200 }
local STAIRS = 0x30
local things = {
  hut = { cells = { 2, 1 }, high = 3, steps = { { 1, 0, STAIRS } }, draw = function()
    return Picture.draw(32, 40, function(c)
      c:box(ROOF, 0, 0, 32, 40)
      c:box(DOOR, 4, 28, 8, 12)
    end)
  end },
  post = { cells = { 1, 1 }, blocks = { { 0x2A5 }, { 0x2AD } } },
}
local place = {
  id = "JO_TEST", song = "MUS_TEST", mapType = 1, border = "t",
  things = { { "hut", 2, 4 }, { "post", 0, 5 } },
  grid = [[
    tt,,,,~~rr
    tt,,,,~~rr
    ,,,,,,~~ww
    ,,,,,,~~ww
    ,,,,,,,,,,
    ,,.....f,,
    ,,......i,
    ,,,,...,,,
  ]],
}

local grid = MapGrid.new(place, {})
t.equal(grid.width .. "x" .. grid.height, "10x8", "the size is the letters'")
t.equal(MapGrid.new(place):letter(-3, 9), ",", "past an edge, the nearest cell where nothing else is known")
local ok, why = pcall(MapGrid.new, { id = "X", grid = ",,,\n,," })
t.check(not ok and why:find("row 1 is 2 letters long", 1, true), "an uneven row is told")
ok, why = pcall(MapGrid.new, { id = "X", grid = ",Q," })
t.check(not ok and why:find("'Q'", 1, true), "and a letter that means nothing")

local solids = grid:solids(things)
local function does(x, y)
  local cell = grid:cell(x, y, solids)
  return ("%d %d %d"):format(cell.coll, cell.elev, cell.behavior)
end
t.equal(does(4, 5), "0 3 0", "a path is walked")
t.equal(does(0, 0), "7 3 0", "a tree is not")
t.equal(does(2, 4), "7 3 0", "nor what a thing stands on")
t.equal(does(3, 4), "0 3 48", "but its steps are, and not left by their side")
t.equal(does(2, 3), "0 3 0", "behind it, yes")
t.equal(does(8, 6), "7 3 0", "a sign is in the way")
t.equal(does(6, 1), "41 1 21", "SURF on the sea")
t.equal(does(8, 1), "7 1 21", "but not over the rocks")
t.equal(does(8, 3), "7 1 21", "nor on the far one")

-- A high floor in a cave, with water over it.
local high = MapGrid.new({ id = "HIGH", border = "#", grid = [[
  ########
  ##OOOO##
  #cEuuEc#
  #cEuuEc#
  #cEnEEc#
  #cccccc#
]], things = {}, doors = {} })
local function goes(x, y)
  local cell = high:cell(x, y, {})
  return cell.coll .. " " .. cell.elev
end
t.equal(goes(3, 3) .. ", " .. goes(3, 4) .. ", " .. goes(3, 5), "0 4, 0 0, 0 3", "the stairs join both floors")
t.equal(goes(2, 3) .. ", " .. goes(4, 4), "7 3, 7 3", "the rock around it does not let through")
t.equal(goes(2, 1) .. ", " .. goes(3, 1), "41 1, 7 1", "nobody surfs down from it")
t.equal(MapGrid.heightAt(high.place, 3, 3) .. MapGrid.heightAt(high.place, 1, 3), "43", "nor are its people lower")

local CAVE = 0x10000
local function seen(x, y) return ("%03X"):format(GroundBlocks.at(high, x, y) - CAVE) end
t.equal(seen(3, 2) .. " " .. seen(4, 3), "2D0 2E2", "the high floor is pale where it ends")
t.equal(seen(2, 3) .. " " .. seen(5, 3), "290 292", "with rock at its sides")
t.equal(seen(2, 4) .. " " .. seen(3, 4) .. " " .. seen(4, 4), "298 284 299", "and in front, but for the stairs")

-- One more floor on top of a high one.
local top = MapGrid.new({ id = "TOP", border = "#", grid = [[
  uuuuuuu
  uuEUEuu
  uuEnEuu
  uuuuuuu
]], things = {}, doors = {} })
t.equal(top:cell(3, 1, {}).elev, 5, "it is higher")
local function on(x, y) return ("%03X"):format(GroundBlocks.at(top, x, y) - CAVE) end
t.equal(on(2, 1) .. " " .. on(4, 1) .. " " .. on(2, 2), "288 28A 298", "with its own rock around it")
t.equal(on(1, 1) .. " " .. on(2, 3), "2D9 2D9", "and the floor under it goes on to its foot")

local function ground(x, y) return ("%03X"):format(GroundBlocks.at(grid, x, y)) end
local function line(y, from, to)
  local out = {}
  for x = from, to do out[#out + 1] = ground(x, y) end
  return table.concat(out, " ")
end
t.equal(line(0, 0, 1) .. " " .. line(1, 0, 1), "01C 01F 024 027", "a tree with nothing to its right or below")
t.equal(line(0, 6, 9), "122 123 108 130109", "the sea begins under the trees of the border, with rocks")
t.equal(line(1, 6, 9), "12A 12B 118 130119", "a rock's lower half")
local pond = MapGrid.new({ id = "X", grid = ",,,,\n,,,,\n,~rr\n,~rr\ntttt\ntttt" })
t.equal(("%X %X %X"):format(GroundBlocks.at(pond, 1, 2), GroundBlocks.at(pond, 2, 2), GroundBlocks.at(pond, 1, 3)),
  "122 108 F00012A", "the sea begins under rocks, and a tree in front of it is seen over it")
t.equal(line(4, 6, 8), "800008 800009 800008", "the grass below it, with the rim of the sea")
t.equal(line(2, 2, 3) .. " " .. line(3, 2, 3), "008 009 010 011", "the grass repeats two by two")
t.equal(line(5, 2, 6), "0D3 0D4 0D4 0D4 0D5", "a path's upper side")
t.equal(line(6, 2, 7), "0E3 0E4 104 0DC 15B103 1570D5",
  "its lower one, with a bite in each corner, and two where the path is narrow after it")
t.equal(line(6, 8, 8) .. " " .. line(5, 7, 7), "003 004", "a sign and flowers")

-- A big city: paving, its darker stones, and a railing around them.
local city = MapGrid.new({ id = "X", grid = ",,,,,,,\n,hhhhh,\n,hSSsh,\n,hSSs,,\n,hhhh,,\n,,,,,,," })
local function stone(x, y) return ("%05X"):format(GroundBlocks.at(city, x + 1, y + 1)) end
t.equal(stone(0, 0) .. " " .. stone(1, 0) .. " " .. stone(4, 0), "30318 30329 3031A", "a railing turns at its corners")
t.equal(stone(0, 1) .. " " .. stone(4, 1), "30320 30322", "and goes down with the city on its inner side")
t.equal(stone(3, 3), "3031C", "where it ends it has a post")
t.equal(stone(1, 1) .. " " .. stone(2, 2), "302E3 302F5", "the darker stones have corners, too")
t.equal(stone(3, 1) .. " " .. stone(3, 2), "302E9 302EA", "and the paving ends where the grass begins")

local blocks = MapBlocks.new(grid, things)
local layout = blocks:layout()
local function numberAt(x, y) return layout.cells[y * grid.width + x + 1].mid end
t.equal(numberAt(4, 2), numberAt(4, 0), "the same ground is the same block")
t.check(numberAt(2, 3) ~= numberAt(3, 3), "each cell of a picture has its own")
t.equal(blocks.list[numberAt(0, 4)].ground, 0x2A5, "a thing of Kanto's is its blocks")
t.equal(blocks:behaviors()[numberAt(7, 1)], 21, "the sea is water")
t.equal(blocks:behaviors()[numberAt(3, 4)], STAIRS, "steps do what they say")
t.equal(layout.borderMids[1], numberAt(0, 0), "past the edges, trees")

-- An import whose blocks are all of one colour, by their number; the sea's is
-- another in each frame.
local COUNT, SIZE = 0x2D9, 256
local function u16(value) return string.char(value % 256, math.floor(value / 256)) end
local function sheet(indexOf)
  local out = { "SVMI", string.char(1, 2), u16(COUNT), u16(16), u16(46) }
  for block = 0, COUNT - 1 do out[#out + 1] = u16(block) end
  for block = 0, COUNT - 1 do out[#out + 1] = string.char(indexOf(block)):rep(SIZE) end
  return table.concat(out)
end
local palettes = { [0] = {} }
for i = 0, 15 do palettes[0][i] = i * 100 end
local function rgba(value) return string.char(value, value, value, 255):rep(SIZE) end
local kanto = { ROOT = "gba/", files = {
  ["mids.idx"] = sheet(function(block) return block % 14 + 1 end),
  ["mids_over.idx"] = sheet(function(block) return block == 0x00E and 15 or 0 end),
  ["palettes.bin"] = "palettes",
  ["anim_manifest.lua"] = [[return { water = { frames = 2, mids = { 298, 299 } },
    flower = { frames = 3, mids = { 4 } } }]],
  ["anim_water.rgba"] = rgba(8) .. rgba(16) .. rgba(24) .. rgba(32),
  ["anim_flower.rgba"] = rgba(40) .. rgba(48) .. rgba(56),
} }
function kanto:read(rel) return self.files[rel:match("^gba/native/pallet_outdoor/(.+)$")] end
local tiles = HostTiles.new(kanto, function() return palettes end)
t.equal(tiles:block(3, "under")[0], 400, "a block's colour")
t.equal(tiles:block(3, "over")[0], nil, "and nothing over it")
t.equal(tiles:motion(299), "water", "the sea moves")
t.equal(tiles:motion(3), nil, "a sign does not")
t.equal(tiles:motion(HostTiles.CAVE + 299), "water", "what falls in a cave does")
t.equal(tiles:frame("water", HostTiles.CAVE + 299, 1)[0], tiles:frame("water", 299, 1)[0], "as anywhere")
t.equal(tiles:motion(HostTiles.CAVE + 0x281), nil, "the floor of a cave does not")
t.equal(tiles:frame("water", 299, 1)[0], Picture.color({ 32, 32, 32 }), "its second frame")

-- A rock of the sea by a pier has the posts of the pier too, on its side only.
local function shown(block) return tiles:block(block, "under")[0] end
t.equal(shown(HostTiles.REEF + 0x110), shown(0x12A), "the posts are seen in front of the rock")
t.equal(shown(HostTiles.REEF_RIGHT + 0x110), shown(0x12C), "also on the right")
t.equal(shown(HostTiles.REEF + 0x1CE), shown(0x1CE), "but not over the front of a pier")
t.equal(tiles:block(HostTiles.REEF + 0x1CE, "under")[255], shown(0x12A), "only below it")
local quay = MapGrid.new({ id = "Q", grid = "==~~\n==rr\n==rr\n~=~~\n~=~~\ntttt\ntttt", border = "t" })
local function blockOf(x, y) return GroundBlocks.at(quay, x, y) end
t.equal(blockOf(2, 1), HostTiles.REEF + 0x118, "the rock beside the pier")
t.equal(blockOf(3, 1), 0x119, "and its other half, as in the open sea")
t.equal(blockOf(0, 3), HostTiles.REEF_RIGHT + 0x1CE, "the front of a pier, beside the rest of it")
t.equal(blockOf(2, 4) % 0x1000000, 0x12A, "the sea by the pier, behind a tree")
t.check(blockOf(2, 4) > 0x1000000, "with the tree's point over it")

-- A city by the sea: its paving goes on to the rocks of the shore, which move.
local coast = MapGrid.new({ id = "C", grid = "~~hs\n~~ss\n~~hs\n~~..", border = "s" })
t.equal(GroundBlocks.at(coast, 1, 0), HostTiles.PAVED + 0x12C, "the shore of a city")
t.equal(math.floor(GroundBlocks.at(coast, 2, 0) / 0x10000), HostTiles.STONES / 0x10000, "a railing on it")
t.equal(GroundBlocks.at(coast, 2, 1), HostTiles.SAFFRON + 0x2E9, "its paving, without an edge of grass")
t.check(GroundBlocks.at(coast, 1, 3) < 0x10000, "a path by the sea keeps its grass")
t.equal(tiles:motion(HostTiles.PAVED + 299), "water", "the sea of a city moves")
t.equal(blockOf(3, 4), 0x10B, "which in the open sea is a block of the game's")
ok, why = pcall(function() HostTiles.new({ ROOT = "", read = function() end }):block(1, "under") end)
t.check(not ok and why:find("import it again", 1, true), "an old import is told")

-- The islet of Violet's lake: its shore and grass are Kanto's blocks, and the
-- water is seen around it and behind the point of its tree.
local isle = Kit.module("PineIsle").draw(tiles)
local function isleAt(x, y) return isle.pixels[y * isle.width + x] end
local function first(block) return tiles:block(block, "under")[0] end
t.equal(isle.width .. "x" .. isle.height, "48x64", "three cells wide, and one higher than its three")
t.equal(isleAt(0, 0), nil, "the lake is seen past its corner")
t.equal(isleAt(24, 59), first(0x1A6), "in front it ends in the rocks of the lake's shore")
t.equal(isleAt(24, 62), first(0x1A6), "with their shade on the water")
t.equal(isleAt(2, 40), first(0x1AF), "its left side is the lake's right one")
t.equal(isleAt(45, 36), first(0x1AD), "and its right side the left one")
t.equal(isleAt(7, 40), first(0x008), "there is grass within")

-- The bridge of the same lake: what is higher than its cells goes over the
-- people, so there is nothing of it above the two columns that are walked.
local crossing = Kit.module("LakeThings").add({}).bridge
local bridge = crossing.draw(tiles)
local above, inTheWay, boards = bridge.height - crossing.cells[2] * 16, 0, 0
for y = 0, bridge.height - 1 do
  for x = 16, 47 do
    local drawn = bridge.pixels[y * bridge.width + x] ~= nil
    if drawn and y < above then inTheWay = inTheWay + 1 elseif drawn then boards = boards + 1 end
  end
end
t.check(above > 0 and bridge.pixels[10] ~= nil, "its posts are higher than its boards")
t.equal(inTheWay, 0, "nobody loses the head on coming onto the bridge")
t.equal(boards, 32 * 64, "and there are boards under every step")

-- The shrine of ILEX FOREST: read from the front, walked round by its sides
-- and never from behind, where its roof would hide the player.
local mapThings, wood = Kit.module("MapThings"), Kit.module("PlaceIlexForest")
local forest = MapGrid.new(wood)
local shut = forest:solids(mapThings)
local function walked(x, y) return shut[y * forest.width + x] ~= true and forest:letter(x, y) ~= "D" end
local round = {}
for y = 22, 26 do
  for x = 11, 15 do round[#round + 1] = walked(x, y) and "." or "#" end
end
t.equal(table.concat(round), "###.." .. "###.." .. ".##.." .. "....." .. "...##", "the ways round the shrine")
local reached, open = { ["12 26"] = true }, { { 12, 26 } }
while #open > 0 do
  local at = table.remove(open)
  for _, step in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
    local x, y = at[1] + step[1], at[2] + step[2]
    local inside = x >= 11 and x <= 17 and y >= 22 and y <= 26
    if inside and walked(x, y) and not reached[x .. " " .. y] then
      reached[x .. " " .. y], open[#open + 1] = true, { x, y }
    end
  end
end
t.check(reached["14 23"], "one gets from the front to the LASS beside it")
local shrine = mapThings.shrine.draw()
t.check(shrine.height > 4 * 16 and shrine.height <= mapThings.shrine.high * 16, "its roof goes back over its cells")

-- The torii of Ecruteak City: one walks between its pillars, the trees beside
-- it stay whole, and it is clear of the home behind it.
local ecruteak = Kit.module("PlaceEcruteak")
local town = MapGrid.new(ecruteak)
local gate
for _, row in ipairs(ecruteak.things) do
  if row[1] == "torii" then gate = row end
end
local pillars, passage, torii = town:solids(mapThings), {}, mapThings.torii
for x = gate[2], gate[2] + torii.cells[1] - 1 do
  passage[#passage + 1] = (pillars[gate[3] * town.width + x] == true or town:letter(x, gate[3]) == "t") and "#" or "."
end
t.equal(table.concat(passage), "##..##", "one goes under the torii")
t.check(not torii.seen(0, 3) and not torii.seen(5, 3) and torii.seen(1, 3), "only its beams are over the trees")
t.check(gate[3] - torii.high >= 37, "and nothing of it over the street")

-- What is past the edges: the next map where there is one, and the border.
local yard = { id = "Y", border = "^", grid = ",,\n,,", connections = { { map = "Z", dir = "south", offset = 1 } } }
local edged = MapGrid.new(yard, { Z = { grid = "tf\ntt" } })
t.equal(edged:letter(1, 2) .. edged:letter(2, 2) .. edged:letter(2, 3), "tft", "the map next to it is seen")
t.equal(edged:letter(0, 2) .. edged:letter(1, 4) .. edged:letter(0, -1), "^^^", "and its border where there is none")

local region = { id = "johto", tag = "johto.", files = {}, mapPrefixes = { "JO_" }, sprites = 30000, layouts = 12000,
  places = { place } }
local nobody = { exists = function() return false end, read = function() end }
local import = OwnImport.new(region, things, tiles, nobody)
local files = import:files("JO_TEST")
t.check(import:files("JO_TEST") == files, "painted once")
local under, over = NativePack.decodeIdx(files["mids.idx"]), NativePack.decodeIdx(files["mids_over.idx"])
local colors = NativePack.decodePalettes(files["palettes.bin"])
t.equal(under.midCount, #blocks.list + 1, "a picture for each block")
local function colorAt(from, x, y)
  local block = numberAt(math.floor(x / 16), math.floor(y / 16))
  local index = from.pixels[block * SIZE + y % 16 * 16 + x % 16 + 1]
  return index > 0 and colors[math.floor(index / 16)][index % 16] or nil
end
t.equal(colorAt(under, 38, 78), Picture.color(DOOR), "the hut's foot is under the people")
t.equal(colorAt(over, 38, 78), nil, "and not over them")
t.equal(colorAt(over, 38, 60), Picture.color(ROOF), "its roof is over whoever walks behind")
t.equal(colorAt(under, 38, 60), (0x010 % 14 + 1) * 100, "with the ground below it")
t.equal(colorAt(over, 38, 38), nil, "and nothing higher than the picture")

local manifest = assert(loadstring(files["anim_manifest.lua"]))()
local water, flower = manifest.banks[1], manifest.banks[2]
t.equal(water.file .. " " .. water.frames .. " " .. #water.mids, "anim_water.idx 2 2", "the sea moves")
t.equal(#files["anim_water.idx"], 2 * 2 * SIZE, "each in each frame")
t.equal(flower.mids[1], numberAt(7, 5), "and the flowers")
t.equal(manifest.counters.primary.max, 16 * 2 * 3, "all start again without a jump")

-- Through the engine's cache, as it asks for them.
local cache = RegionCache.install({ read = function() end, exists = function() return false end,
  write = function() return true end, assetWorkerSpec = function() return "worker" end }, region, import)
local at = "data/generated/gba/native/johto.JO_TEST/"
t.check(cache:exists(at .. "mids.idx") and cache:read(at .. "mids.idx") == files["mids.idx"], "found by its path")
t.check(cache:exists(at .. "mids_mid.idx"), "and what hides the reflections")
t.check(not cache:exists(at .. "mids_top.idx"), "a file there is not")
t.check(not cache:exists("data/generated/gba/native/johto.JO_OTHER/mids.idx"), "a map there is not")
t.equal(cache:assetWorkerSpec("", "pair", "johto.JO_TEST"), nil, "the engine's worker is not asked")

local maps, attached = {}, nil
local bundle = { events = { JO_TEST = {} } }
local engine = {
  Dataset = { newMapDef = function(id, row) row.id = id; return row end },
  LayoutNative = { fromDecoded = function(decoded) return decoded end },
  Interactions = { behaviors = {} },
  Space = { attachEventsToMaps = function(added) attached = added end },
}
OwnMaps.install(region, import, engine, { MUS_TEST = 7 }, maps, bundle, function() return 1238 end)
local def = maps.JO_TEST
t.equal(def.pair .. " " .. def.width .. " " .. def.music .. " " .. def.region, "johto.JO_TEST 10 7 johto", "the map")
t.check(def.regionMapSectionId == 1238 and def.showMapName == 1, "with its place, which the sign tells")
t.check(rawget(def, "midLayout") == nil and def.midLayout.width == 10, "its blocks are made when asked for")
t.check(def.midLayout == def.midLayout and attached.JO_TEST == def, "once, and its events are put on it")
t.equal(engine.Interactions.behaviors["johto.JO_TEST"][numberAt(7, 1)], 21, "and what its blocks do")

-- The name on the sign of each place.
local OwnPlaces = Kit.module("OwnPlaces")
for id, want in pairs({ JO_ROUTE_29 = "ROUTE 29",
  JO_UNION_CAVE_B1F = "UNION CAVE", JO_MT_MORTAR_1F_INSIDE = "MT. MORTAR",
  JO_ICE_PATH_B2F_WEST = "ICE PATH", JO_LAKE_OF_RAGE = "LAKE OF RAGE", JO_WHIRL_ISLAND_NW = "WHIRL ISLANDS" }) do
  t.equal(OwnPlaces.signOf({ id = id, mapType = 3 }), want, id)
end
t.equal(OwnPlaces.signOf({ id = "JO_TIN_TOWER_ROOF", mapType = 8 }), "TIN TOWER", "a tower")
t.equal(OwnPlaces.signOf({ id = "JO_AZALEA_MART", mapType = 8 }), nil, "a shop has none")
for _, own in ipairs(Kit.module("Johto").places) do
  local name = OwnPlaces.signOf(own)
  t.check(own.mapType == 8 or name and not name:find("%dF"), own.id .. ": " .. tostring(name))
end
t.finish()
