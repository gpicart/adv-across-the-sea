-- People, maps, doors and moving tiles, with the engine's own numbering.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
package.path = (os.getenv("ENGINE") or ".upstream") .. "/?.lua;" .. package.path
local t = Kit.new()
local kanto = Kit.kanto()
local RegionPeople, RegionMaps = Kit.module("RegionPeople"), Kit.module("RegionMaps")
local Constants = require("src.core.game3.constants")
local fireRed, emerald = Constants.of("firered"), Constants.of("emerald")

-- Ways of moving: the same name in both games, or walking about.
local movements = RegionPeople.movementMap(fireRed, emerald)
for id, name in pairs(fireRed.movement.byId["MOVEMENT_TYPE_"]) do
  local other = emerald.movement.byId["MOVEMENT_TYPE_"][movements[id]]
  t.check(other == name or not emerald:id("movement", name) and other == "MOVEMENT_TYPE_WANDER_AROUND",
    ("%s becomes %s"):format(name, tostring(other)))
end

local source = {
  localId = 3, x = 5, y = 6, graphicsId = 16, graphics = 16, flag = 40, movementType = 72,
  scriptKey = "g3:1", scriptPtr = 1, trainerType = 1,
}
local person = RegionPeople.adapt(kanto, movements, source)
t.equal(person.graphicsId, 10016, "the picture is Kanto's")
t.equal(person.flag, 0x10000 + 40, "the flag is Kanto's")
t.equal(person.movementType, 68, "jogging in place has another number in Emerald")
t.check(person.x == 5 and person.y == 6 and person.localId == 3, "they stand where they stood")
t.check(person.scriptKey == nil and person.trainerType == 0, "nothing to say yet")
t.equal(source.graphicsId, 16, "the import's own row is left as it was")
t.equal(RegionPeople.adapt(kanto, movements, { flag = 0 }).flag, 0, "no flag stays no flag")
t.equal(RegionPeople.adapt(kanto, movements, { graphicsId = 240 }).graphicsId, 240, "a picture from a variable")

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
RegionMaps.install(kanto, function() return { FR_A = { pair = "x__y", music = 300 } } end, maps, function() end)
t.check(maps.EM_A and maps.FR_A.pair == "kanto.x__y" and maps.FR_A.music == nil, "maps are added beside Emerald's")
local prefixes = { "EM_" }
RegionMaps.addPrefixes(kanto, prefixes)
RegionMaps.addPrefixes(kanto, prefixes)
t.equal(table.concat(prefixes, " "), "EM_ FR_ SEVII_", "map ids the engine knows, each once")
t.finish()
