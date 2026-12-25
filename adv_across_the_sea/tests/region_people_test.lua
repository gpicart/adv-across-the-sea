-- People, maps, doors and moving tiles, with the engine's own numbering.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local RegionPeople, RegionMaps = Kit.module("RegionPeople"), Kit.module("RegionMaps")

local source = {
  localId = 3, x = 5, y = 6, graphicsId = 16, graphics = 16, flag = 40, movementType = 72,
  scriptKey = "g3:1", scriptPtr = 1, trainerType = 1,
}
local events = RegionPeople.events(kanto, numbers, { objects = { source }, music = 300,
  mapScripts = { onFrame = { { var = 0x4055, value = 1, script = "g3:2" } }, onLoad = "g3:3" },
  bgEvents = { { flag = 1000, item = 13 }, { scriptKey = "g3:4" } } })
local person = events.objects[1]
t.equal(person.graphicsId, 10016, "the picture is Kanto's")
t.equal(person.flag, 0x2000 + 40, "the flag is Kanto's")
t.equal(person.movementType, 68, "jogging in place has another number in Emerald")
t.check(person.x == 5 and person.y == 6 and person.localId == 3, "they stand where they stood")
t.check(person.scriptKey == "kanto:g3:1" and person.trainerType == 1, "what they say is Kanto's")
t.equal(source.graphicsId, 16, "the import's own row is left as it was")
t.equal(events.mapScripts.onFrame[1].var, 0x24055, "a scene waits for Kanto's variable")
t.equal(events.mapScripts.onFrame[1].script, "kanto:g3:2", "and starts Kanto's script")
t.equal(events.mapScripts.onLoad, "kanto:g3:3", "the map's own script")
t.check(events.bgEvents[1].flag == 0x2000 + 1000 and events.bgEvents[1].item == 13, "a hidden item")
t.equal(events.bgEvents[2].scriptKey, "kanto:g3:4", "a sign")
local other = RegionPeople.events(kanto, numbers, {
  objects = { { flag = 0, graphicsId = 240 }, { flag = 5 }, { graphicsId = 97, trainerType = 88 } },
}).objects
t.equal(other[3].trainerType, 0x2000 + 88, "the flag of the boulder on the floor below")
t.check(other[1].flag == 0 and other[1].graphicsId == 240, "no flag, and a picture from a variable")
t.equal(other[2].flag, 5, "a flag the map forgets is the same in both games")

local variable = 20
local space = { resolveObjectGraphicsId = function(row)
  if row then return row.graphicsId == 240 and variable or row.graphicsId end
end }
RegionPeople.wrapSprites(kanto, space)
t.equal(space.resolveObjectGraphicsId(person), 10016, "Kanto's picture")
t.equal(space.resolveObjectGraphicsId({ graphicsId = 16 }), 16, "Hoenn's picture")
t.equal(space.resolveObjectGraphicsId({ graphicsId = 240, region = "kanto" }), 10020, "picked by a variable")
variable = 200
t.equal(space.resolveObjectGraphicsId({ graphicsId = 240, region = "kanto" }), 10016, "past the last one")
t.equal(space.resolveObjectGraphicsId(nil), nil, "nobody")

-- Maps.
local maps = { EM_A = {} }
local added = { FR_A = { pair = "x__y", music = 300 } }
RegionMaps.install(kanto, numbers, function() return added end, maps, function() end)
t.check(maps.EM_A and maps.FR_A.pair == "kanto.x__y" and maps.FR_A.music == numbers:song(300),
  "maps are added beside Emerald's")
local prefixes = { "EM_" }
RegionMaps.addPrefixes(kanto, prefixes)
RegionMaps.addPrefixes(kanto, prefixes)
t.equal(table.concat(prefixes, " "), "EM_ FR_ SEVII_", "map ids the engine knows, each once")
t.finish()
