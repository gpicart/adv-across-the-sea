-- Maps written with letters: what each cell does, the files the engine reads
-- them from, and how they are added to the game's.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local NativePack = require("src.import.gba.native_pack")
local MapGrid, MapBlocks = Kit.module("MapGrid"), Kit.module("MapBlocks")
local MapPainter, Picture = Kit.module("MapPainter"), Kit.module("Picture")
local OwnImport, OwnMaps, RegionCache = Kit.module("OwnImport"), Kit.module("OwnMaps"), Kit.module("RegionCache")

-- Plain boxes for what stands on it.
local LEAF, ROOF = { 8, 128, 8 }, { 200, 0, 0 }
local function filled(width, height, rgb)
  return function() return Picture.draw(width, height, function(c) c:box(rgb, 0, 0, width, height) end) end
end
local things = {
  tree = { cells = { 2, 2 }, draw = filled(32, 36, LEAF) },
  hut = { cells = { 2, 1 }, draw = filled(32, 40, ROOF) },
  post = { cells = { 1, 1 }, drop = 4, side = 2, draw = function()
    return Picture.draw(20, 8, function(c)
      c:box(ROOF, 0, 0, 20, 4)
      c:box(Picture.SHADE, 0, 4, 20, 4)
    end)
  end },
}
local place = {
  id = "JO_TEST", song = "MUS_TEST", mapType = 1, border = "t", things = { { "hut", 3, 3 }, { "post", 1, 3 } },
  grid = [[
    tt,,,s~~~~
    tt,,,s~~~~
    ,,...s~~~~
    ,,...s~~~~
    ,,...==~~w
  ]],
}

local grid = MapGrid.new(place)
t.equal(grid.width .. "x" .. grid.height, "10x5", "the size is the letters'")
t.equal(grid:letter(-3, 9), ",", "past an edge, the nearest cell")
t.check(grid:isOpenSea(8, 1) and not grid:isOpenSea(6, 1), "the open sea has sea all around")
local ok, why = pcall(MapGrid.new, { id = "X", grid = ",,,\n,," })
t.check(not ok and why:find("row 1 is 2 letters long", 1, true), "an uneven row is told")
ok, why = pcall(MapGrid.new, { id = "X", grid = ",Q," })
t.check(not ok and why:find("'Q'", 1, true), "and a letter that means nothing")

local solids = grid:solids(things)
local function does(x, y)
  local cell = grid:cell(x, y, solids)
  return ("%d %d %d"):format(cell.coll, cell.elev, cell.behavior)
end
t.equal(does(2, 2), "0 3 0", "a path is walked")
t.equal(does(0, 0), "7 3 0", "a tree is not")
t.equal(does(3, 3), "7 3 0", "nor what a thing stands on")
t.equal(does(3, 2), "0 3 0", "behind it, yes")
t.equal(does(5, 0), "0 3 33", "footprints on the beach")
t.equal(does(7, 1), "41 1 21", "SURF on the sea")
t.equal(does(9, 4), "7 1 21", "but not on the far one")

local blocks = MapBlocks.new(grid, things)
local layout = blocks:layout()
t.equal(layout.cells[12].mid, 12, "a cell's block is its number")
t.equal(layout.cells[9].mid, blocks:seaBlock(8, 0), "the open sea shares its own")
t.equal(blocks:seaBlock(8, 0), blocks:seaBlock(4, 4), "every four cells")
local behaviors = blocks:behaviors()
t.equal(#behaviors + 1, blocks:count(), "every block does something")
t.equal(behaviors[layout.cells[9].mid], 21, "the open sea is water")

local scenery = MapPainter.scenery(grid)
local names = {}
for i, thing in ipairs(scenery) do names[i] = thing[1] .. " " .. thing[2] .. "," .. thing[3] end
t.equal(table.concat(names, "; "), "tree 0,1; hut 3,3; post 1,3", "from the back to the front")
ok, why = pcall(MapPainter.scenery, MapGrid.new({ id = "X", grid = "t,\n,," }))
t.check(not ok and why:find("half a tree at 0,0", 1, true), "half a tree is told")

local region = { id = "johto", tag = "johto.", files = {}, mapPrefixes = { "JO_" }, sprites = 30000, layouts = 12000,
  places = { place } }
local import = OwnImport.new(region, things)
local files = import:files("JO_TEST")
t.check(import:files("JO_TEST") == files, "painted once")
local under, over = NativePack.decodeIdx(files["mids.idx"]), NativePack.decodeIdx(files["mids_over.idx"])
local colors = NativePack.decodePalettes(files["palettes.bin"])
t.equal(under.midCount, blocks:count(), "a picture for each block")
local function colorAt(sheet, x, y)
  local cell = layout.cells[math.floor(y / 16) * grid.width + math.floor(x / 16) + 1]
  local index = sheet.pixels[cell.mid * 256 + y % 16 * 16 + x % 16 + 1]
  return index > 0 and colors[math.floor(index / 16)][index % 16] or nil
end
t.equal(colorAt(under, 56, 60), Picture.color(ROOF), "the hut's foot is under the people")
t.equal(colorAt(over, 56, 60), nil, "and not over them")
t.equal(colorAt(over, 56, 30), Picture.color(ROOF), "its roof is over whoever walks behind")
t.check(colorAt(under, 56, 30) ~= Picture.color(ROOF), "with the ground below it")
t.equal(colorAt(under, 14, 62), Picture.color(ROOF), "a thing can start left of its cells")
local lit, dark = Picture.rgb(colorAt(under, 20, 70)), Picture.rgb(colorAt(under, 20, 66))
t.check(dark < lit, "and its shadow falls below them")
local holes = 0
for y = 0, grid.height * 16 - 1 do
  for x = 0, grid.width * 16 - 1 do holes = holes + (colorAt(under, x, y) and 0 or 1) end
end
t.equal(holes, 0, "no holes in the ground")

local manifest = assert(loadstring(files["anim_manifest.lua"]))()
local bank = manifest.banks[1]
t.equal(#files["anim_sea.idx"], bank.frames * #bank.mids * 256, "each block of the sea in each picture")
t.equal(manifest.counters.primary.max, bank.frames * bank.period, "the sea starts again without a jump")

-- Through the engine's cache, as it asks for them.
local cache = RegionCache.install({ read = function() end, exists = function() return false end,
  write = function() return true end, assetWorkerSpec = function() return "worker" end }, region, import)
local at = "data/generated/gba/native/johto.JO_TEST/"
t.check(cache:exists(at .. "mids.idx") and cache:read(at .. "mids.idx") == files["mids.idx"], "found by its path")
t.check(not cache:exists(at .. "mids_mid.idx"), "a file there is not")
t.check(not cache:exists("data/generated/gba/native/johto.JO_OTHER/mids.idx"), "a map there is not")
t.equal(cache:assetWorkerSpec("", "pair", "johto.JO_TEST"), nil, "the engine's worker is not asked")

local maps, attached = {}, nil
local bundle = { events = {} }
local engine = {
  Dataset = { newMapDef = function(id, row) row.id = id; return row end },
  LayoutNative = { fromDecoded = function(decoded) return decoded end },
  Interactions = { behaviors = {} },
  Space = { attachEventsToMaps = function(added) attached = added end },
}
OwnMaps.install(region, import, engine, { MUS_TEST = 7 }, maps, bundle)
local def = maps.JO_TEST
t.equal(def.pair .. " " .. def.width .. " " .. def.music .. " " .. def.region, "johto.JO_TEST 10 7 johto", "the map")
t.check(rawget(def, "midLayout") == nil and def.midLayout.width == 10, "its blocks are made when asked for")
t.check(def.midLayout == def.midLayout and attached.JO_TEST == def and bundle.events.JO_TEST, "once, with its events")
t.equal(engine.Interactions.behaviors["johto.JO_TEST"][layout.cells[9].mid], 21, "and what its blocks do")
t.finish()
