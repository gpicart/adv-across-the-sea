-- The pages of a region's map and which of them open.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local NONE, NOTHING, TOWN, CAVE = 213, 197, 88, 126

-- A region's grid, counted from 0: a town at (4, 11), a cave inside it.
local function grid(sec)
  local out = {}
  for y = 0, 14 do
    out[y] = {}
    for x = 0, 21 do out[y][x] = NOTHING end
  end
  out[11][4], out[11][5] = sec, sec
  return out
end
local FILES = {
  ["region_map/layouts.lua"] = {},
  ["region_map/section_geometry.lua"] = {},
  ["region_map/fly_destinations.lua"] = { fly_destinations = { A = { mapsec = TOWN, map = "FR_A", x = 6, y = 8 } } },
}
for index = 0, 3 do
  FILES["region_map/layouts.lua"][index] = { name = "page" .. index, map = grid(TOWN), dungeon = grid(CAVE) }
end
local import = { table = function(_, path) return FILES[path] end }
local host = { mapsecs = { NONE = NONE, LITTLEROOT_TOWN = 0, EVER_GRANDE_CITY = 15 }, layers = { frame = "frame" },
  specialPlaces = { 1 } }

-- The pages.
local RegionMapPages = Kit.module("RegionMapPages")
local map = RegionMapPages.new(kanto, import, host)
local page = map.pages[1]
t.equal(#map.pages, 4, "Kanto and three of the Sevii Islands")
t.equal(page.name, "KANTO", "the first page's name")
t.equal(page.manifest.layout[12][6], TOWN, "the town's square in Emerald's grid")
t.equal(page.manifest.layout[1][1], NONE, "nothing, by Emerald's number")
t.equal(#page.cells, 2, "the squares with something")
t.check(page.cells[1].x == 6 and page.cells[1].y == 13 and page.cells[2].pos == 1, "with the cursor's numbers")
t.check(#page.manifest.specialPlaces == 0 and #host.specialPlaces == 1, "nothing of Hoenn, whose map stays as it was")
t.equal(host.mapsecs.LITTLEROOT_TOWN, 0, "Hoenn's towns stay")
t.equal(map.landings[TOWN].map, "FR_A", "where Fly lands")
t.equal(RegionMapPages.inside(page, 6, 13), CAVE, "the cave in the town's square")
t.equal(RegionMapPages.inside(page, 7, 14), nil, "no cave there")
t.equal(#RegionMapPages.landmarks(page, function() return false end), 1, "a cave not seen is not told")
local told = RegionMapPages.landmarks(page, function(sec) return sec == CAVE end)
t.check(#told == 3 and told[1].landmarks[1].name == "kanto.place:126", "a cave that was seen")

-- The drawing: moved, with sea where the button and the border were.
local sampler = Kit.module("RegionMapPicture").sampler(function(x, y)
  if x >= 200 then return 0, 0, y % 8 end
  return x, y, 1
end)
t.equal((sampler(100, 50)), 116, "the drawing is moved to the left")
t.equal((sampler(0, 50)), 24, "the land goes on at the edge")
t.equal((sampler(180, 120)), 0, "sea where the button was")
t.equal((sampler(500, 50)), 24, "and before the first column")

-- Which pages open.
local flags, inKanto = {}, true
local TYPE = { VISITED = 2 }
local townMap = { MAPSECTYPE = TYPE, mode = "wall" }
function townMap.isFlagSet() error("the running game's flags") end
function townMap.mapsecType(sec)
  return sec == TOWN and townMap.isFlagSet("FLAG_WORLD_MAP_PALLET_TOWN") and TYPE.VISITED or 1
end
function townMap.dungeonMapsecType() return 1 end
local row = { region = kanto, numbers = numbers, map = map, here = function() return inKanto end }
local engine = { TownMap = townMap, Space = { store = {} },
  Flags = { getFlag = function(_, _, id) return flags[id] end } }
local travel = Kit.module("RegionTravel").new(engine, { row })
local HOENN = { name = "HOENN" }
local function set(name, ofEmerald)
  local ids = numbers[ofEmerald and "to" or "from"].flags.byName
  flags[ofEmerald and ids[name] or numbers:flag(ids[name])] = true
end
local function names(home, mode)
  local out = {}
  for index, one in ipairs(travel:pages(HOENN, home, mode)) do out[index] = one.name end
  return table.concat(out, ", ")
end
t.equal(names(page), "KANTO", "in Kanto, only its page")
t.equal(names(map.pages[3], "fly"), "SEVII 4-5", "Fly stays on the islands")
set("FLAG_SYS_SEVII_MAP_123")
t.equal(names(page), "KANTO, SEVII 1-3", "the islands, once they are on the map")
t.equal(names(page, "fly"), "KANTO", "but Fly does not go there")
set("FLAG_VISITED_OLDALE_TOWN", true)
t.equal(names(page), "KANTO, SEVII 1-3", "Hoenn, not before a League")
set("FLAG_SYS_GAME_CLEAR")
t.equal(names(page, "fly"), "KANTO, SEVII 1-3, HOENN", "after a League Fly crosses")
inKanto = false
t.equal(names(HOENN, "fly"), "HOENN", "but not to a region the player was never in")
set("FLAG_WORLD_MAP_PALLET_TOWN")
t.equal(names(HOENN, "fly"), "KANTO, SEVII 1-3, HOENN", "from Hoenn too")
t.equal(townMap.mode, "wall", "the engine's map is left as it was")

-- The TOWN MAP and the Cycling Road.
local RegionTownMap = Kit.module("RegionTownMap")
local shown, flown
local town = { TownMap = {}, MapScreen = { show = function(options) shown = options end },
  MapNatives = { frameType = function() return 3 end },
  Items = { info = function() return { fieldUseName = "ItemUseOutOfBattle_CannotUse" } end, toNumericId = tonumber },
  Field = { flyTo = function(sec) flown = sec end, respawnAtHeal = function() end },
  Flags = { setFlag = function(_, _, id, on) flags[id] = on end, setVar = function() end }, Space = engine.Space }
RegionTownMap.install(town, { row })
town.TownMap.show({ session = "s" })
t.check(shown.session == "s" and shown.mode == "wall" and shown.frameType == 3, "the TOWN MAP opens Emerald's screen")
t.equal(town.Items.info(361).fieldUseName, "FieldUseFunc_TownMap", "it can be used")
t.equal(town.Items.info(1).fieldUseName, "ItemUseOutOfBattle_CannotUse", "the others stay as they are")
set("FLAG_SYS_ON_CYCLING_ROAD")
town.Field.flyTo(TOWN)
local road = numbers:flag(numbers.from.flags.byName.FLAG_SYS_ON_CYCLING_ROAD)
t.check(flown == TOWN and flags[road] == false, "flying leaves the Cycling Road")
t.finish()
