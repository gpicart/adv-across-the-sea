-- The mods that show the map in three dimensions, with the regions' maps: the
-- blocks they ask for with rows of their own, the game whose rules they read
-- a map by, and the tiles SuperVoxel69 paints its models with.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local MapLayouts, RegionRules = Kit.module("MapLayouts"), Kit.module("RegionRules")
local VoxelDiorama, SuperVoxel = Kit.module("VoxelDiorama"), Kit.module("SuperVoxel")

-- The blocks of a map, for a copy of its row.
local shared, given = {}, nil
local engine = {
  Dataset = { cache = function() return shared end, attachMidLayouts = function(_, cache) given = cache end },
  Map = { ensureMidLayout = function(_, _, def) return def and def.midLayout end },
}
local rows = { JO_TEST = { midLayout = "johto's" }, EM_TEST = {} }
MapLayouts.install(engine, function(mapId) return rows[mapId] end)
engine.Dataset.attachMidLayouts({})
t.equal(given, shared, "read from the cache that has the regions")
engine.Dataset.attachMidLayouts({}, "own")
t.equal(given, "own", "or from the one that is given")
local copy = {}
t.equal(engine.Map.ensureMidLayout(nil, "JO_TEST", copy), "johto's", "a copy gets the blocks of the game's row")
t.equal(copy.midLayout, "johto's", "and keeps them")
t.equal(engine.Map.ensureMidLayout(nil, "EM_TEST", rows.EM_TEST), nil, "a map without blocks has none")
t.equal(engine.Map.ensureMidLayout(nil, "OTHER", {}), nil, "nor one that is not the game's")
t.equal(engine.Map.ensureMidLayout(nil, "JO_TEST"), nil, "nor whoever brings no row")

-- Another building in a town of a game's.
local town = { cells = "the game's", _workerSource = "its file" }
MapLayouts.change(town, "ours")
t.check(town.cells == "ours" and not town._workerSource and not town.gameCells, "its cells are ours alone")
MapLayouts.change(town, "ours too", true)
t.equal(town.gameCells .. " " .. town.cells, "ours ours too", "and what it had is known, if asked")

-- The game that answers.
local Family = { of = function(game) return "family of " .. game end }
function Family.active() return "family of emerald" end
local Version = { get = function() return "emerald" end }
local function gameOf(mapId) return mapId:match("^FR_") and "firered" or nil end
local rules = RegionRules.new(gameOf):answerFamily(Family):answerVersion(Version)
local function asked(...) return Family.active(), Version.get(), ... end
local family, game, a, b = rules:run("FR_A", asked, nil, "last")
t.check(family == "family of firered" and game == "firered", "Kanto's maps are FireRed's")
t.check(a == nil and b == "last", "what it is given and gives back goes through")
t.equal(rules:run("EM_A", asked), "family of emerald", "Hoenn's are Emerald's")
t.equal(rules:run("FR_A", function() return (rules:run("EM_A", asked)) end), "family of emerald", "one inside another")
local ok, why = pcall(rules.run, rules, "FR_A", error, "broken", 0)
t.check(not ok and why == "broken", "what fails is told")
t.equal(Version.get(), "emerald", "and Emerald is back after it")

-- Voxel Diorama works while the map is drawn.
local seen = {}
local function draws(name) return function(...) seen[name] = Family.active(); return ... end end
local drawing = { Map = { current = "FR_A" }, FieldView = { draw = draws("draw") },
  Renderer = { beginWorldPass = draws("begin"), endWorldPass = draws("end"), endFrame = draws("frame") } }
VoxelDiorama.install(drawing, RegionRules.new(gameOf):answerFamily(Family))
t.equal(drawing.FieldView.draw(5), 5, "the map is drawn as before")
drawing.Renderer.endFrame()
t.check(seen.draw == "family of firered" and seen.frame == "family of firered", "by FireRed's rules in Kanto")
drawing.Map.current = "EM_A"
drawing.FieldView.draw()
t.equal(seen.draw, "family of emerald", "and by Emerald's in Hoenn")

-- SuperVoxel69's lib, as far as it is used.
local function newLib()
  local tex = { FRLG = { tiles = 640 } }
  function tex.sourceFor(id) return "own " .. id end
  function tex.pageSource(_, id) return "own page " .. id end
  function tex.tilesFromPng(png, size) return png .. size end
  function tex.source(...) return { made = table.concat({ ... }, "|", 1, 4), split = select(5, ...) } end
  local modules = { ModelTex = tex, Snapshot = { build = function() return Version.get() end },
    E3ds = { key = function(layout) return layout.cells .. layout.width end },
    Scene = { source = { prepare = function() return Version.get() end } } }
  local lib = { gen3 = function(name) return modules[name] end, ships = { place = function(boats) return #boats end } }
  function lib.require() return lib.ships end
  function lib.read() return "78 3_0\n79 3_1\n" end
  return lib, tex, modules
end
local files = {
  ["maps/Pallet/header.json"] = "78 general pallet",
  ["maps/Viridian/header.json"] = "79 general viridian",
  ["tilesets/general/tiles.4bpp"] = "G", ["tilesets/pallet/tiles.png"] = "P",
  ["tilesets/viridian/tiles.4bpp"] = "V",
  ["tilesets/pallet/meta.json"] = '{ "tiles_bytes": 64 }',
  ["tilesets/general/palettes.bin"] = "g", ["tilesets/pallet/palettes.bin"] = "p",
  ["tilesets/viridian/palettes.bin"] = "v",
}
local import = { read = function(_, rel) return files[rel:match("map_tree/(.*)$")] end }
local function decode(text)
  local number, first, second = text:match("(%d+) (%a+) (%a+)")
  return { layoutId = tonumber(number), primaryTileset = first, secondaryTileset = second }
end
local folders = { FR_A = "Pallet", ["3_0"] = "Pallet", FR_B = "Viridian", ["3_1"] = "Viridian", FR_C = "Nowhere" }
local lib, tex, modules = newLib()
t.check(SuperVoxel.new(lib, import, folders, decode):install(rules), "it is known")
t.equal(tex.sourceFor("FR_A").made, "G|P64|g|p", "Pallet Town's tiles and colors")
t.check(tex.sourceFor("FR_A") == tex.sourceFor("FR_A"), "read once")
t.equal(tex.sourceFor("FR_A").split, tex.FRLG, "cut as FireRed's")
t.equal(tex.sourceFor("FR_C"), nil, "none for a map the import has not got")
t.equal(tex.sourceFor("EM_A"), "own EM_A", "Hoenn's are its own business")
local function model(number) return ("\0"):rep(6) .. string.char(number, 0) end
t.equal(tex.pageSource(model(78), "FR_A"), tex.sourceFor("FR_A"), "a model of that map")
t.equal(tex.pageSource(model(79), "FR_A"), tex.sourceFor("FR_B"), "a model made for another")
t.equal(tex.pageSource(model(99), "FR_A"), tex.sourceFor("FR_A"), "and for one nobody knows")
t.equal(tex.pageSource(model(78), "EM_A"), "own page EM_A", "Hoenn's models")
t.equal(modules.Snapshot.build(nil, "FR_A"), "firered", "a map of Kanto is read as FireRed's")
t.equal(modules.Snapshot.build(nil, "EM_A"), "emerald", "and one of Hoenn as Emerald's")
t.equal(modules.Scene.source.prepare({ id = "FR_A" }), "firered", "also when it is built")
local towns = modules.E3ds
t.equal(towns.key({ cells = "new", width = 5, gameCells = "old" }), "old5", "a town with a house of ours is still it")
t.equal(towns.key({ cells = "new", width = 5 }), "new5", "and the others are what they are")
t.check(not SuperVoxel.new(nil, import, folders, decode):install(rules), "a version without lib is left alone")
local other, _, parts = newLib()
parts.ModelTex.tilesFromPng = nil
local own = parts.ModelTex.sourceFor
t.check(not SuperVoxel.new(other, import, folders, decode):install(rules), "so is one with something else in it")
t.equal(parts.ModelTex.sourceFor, own, "and nothing of it is changed")

-- The regions' ships by its models.  It puts a drawing of its own in the
-- engine's place while it looks for them, and knows Emerald's numbers only.
local sheets = { [88] = { image = "launch" }, [108] = { image = "ferry" }, [901] = { image = "bow" } }
local drawn, sprites = {}, { getDraw = function(id) return sheets[id] end }
function sprites.draw(id, x) drawn[#drawn + 1] = id .. " at " .. x return true end
SuperVoxel.new(lib, import, folders, decode):installShips(sprites,
  { [108] = { kind = "ferry", as = 140, paint = 108 }, [901] = { kind = "ferry", as = 88, paint = 108 } })
sprites.draw(108, 5)
t.equal(drawn[1], "108 at 5", "the map without it draws the ship's picture")
local flat, seen3d, vessels = sprites.draw, {}, {}
function sprites.draw(id, x)
  if id ~= 88 and id ~= 140 then return flat(id, x) end
  seen3d[#seen3d + 1] = id
  vessels[#vessels + 1] = { kind = "tidal", texture = sprites.getDraw(id).image }
end
for _, id in ipairs({ 108, 901, 88, 7 }) do sprites.draw(id, 1) end
t.equal(table.concat(seen3d, " "), "140 88 88", "it is shown the ships with Emerald's numbers")
t.equal(drawn[2], "7 at 1", "and nobody else")
t.equal(lib.ships.place(vessels), 3, "it puts them on the water")
t.check(vessels[1].kind == "ferry" and vessels[2].kind == "ferry" and vessels[2].texture == "ferry",
  "the ferry by its own model and in its colors, also from its bow")
t.check(vessels[3].kind == "tidal" and vessels[3].texture == "launch", "Emerald's boats as they were")
lib.ships = nil
local before = sprites.draw
SuperVoxel.new(lib, import, folders, decode):installShips(sprites, {})
t.equal(sprites.draw, before, "a version without ships is left alone")
t.finish()
