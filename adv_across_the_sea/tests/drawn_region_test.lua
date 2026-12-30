-- What other mods ask of Johto (src/DrawnRegion.lua, src/NightLights.lua).
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local DrawnRegion, Johto = Kit.module("DrawnRegion"), Kit.module("Johto")
local NightLights, Picture = Kit.module("NightLights"), Kit.module("Picture")
local MapGrid, MapBlocks = Kit.module("MapGrid"), Kit.module("MapBlocks")

local FIRST = Johto.trainers
local current = "JO_VIOLET_CITY"
local region = DrawnRegion.new(Johto, {
  id = "johto", name = "JOHTO", owns = function(id) return id:find("^JO_") ~= nil end,
  badges = function() return 3 end, league = function() return false end,
  badgeFlags = { 101, 102 },
  ownTrainer = function(id) return id > FIRST and id < FIRST + 4000 and id - FIRST or nil end,
}, function() return current end)

local function of(id)
  for i, fight in ipairs(Johto.story.fights) do
    if fight.id == id then return region.trainer(FIRST + i) end
  end
end
for _, id in ipairs({ "falkner", "jasmine", "clair", "will", "koga", "bruno", "karen", "lance", "red", "silver2",
  "silver7", "protonWell", "petrel", "ariana", "eusine", "helper" }) do
  t.check(of(id).boss and not of(id).untouched, id .. " is a boss")
end
t.check(of("silver1").untouched, "SILVER's first battle is left as it is")
t.check(not of("joey").boss and not of("li").boss and not of("rocket1").boss
  and not of("lanceBeside").boss, "and the others are not")
t.check(of("guard1").key == "guard1" and region.trainer(FIRST + 1000).key == nil, "each battle by its id")
t.check(not region.trainer(FIRST + 1000).boss, "nor a stronger team of somebody of the PHONE")
t.equal(region.trainer(265), nil, "ROXANNE is not from here")
t.equal(table.concat(region.aces, " "), "14 19 23 28 33 37 40 45 58", "the levels of the leaders, never down")
t.check(region.here() and region.badges() == 3, "the player is there")
t.equal(region.badgeFlag(2), 102, "the flag of a badge")
local professor = region.professor
t.equal(professor.name .. " " .. professor.map .. " " .. professor.localId, "ELM JO_ELMS_LAB 1", "and its professor")
current = "EM_ROUTE104"
t.check(not region.here(), "or not")

-- The lights.
local things = { hut = { cells = { 2, 1 }, high = 2, draw = function()
  return Picture.draw(32, 30, function(c)
    c:light("light", 10, 18, 10, 6)
    c:light("lamps", 30, 0, 9, 4)
  end)
end } }
local place = { id = "JO_TEST", mapType = 1, border = "t", things = { { "hut", 1, 2 } }, grid = [[
  ,,,,
  ,,,,
  ,,,,
]] }
local blocks = MapBlocks.new(MapGrid.new(place, {}), things)
local drawn = {}
local import = { blocks = { JO_TEST = blocks, JO_ROOM = blocks },
  picture = function(_, name) drawn[name] = drawn[name] or things[name].draw() return drawn[name] end }
local lights = NightLights.new({ tag = "johto.", places = { place, { id = "JO_ROOM", mapType = 8 } } }, import)
local rows = lights("johto.JO_TEST")
local function at(x, y) return rows[blocks.numbers[y * 4 + x + 1]] end
t.equal(at(1, 2).boxes.light, "10,4,6,6", "a window's left half, on its cell")
t.equal(at(2, 2).boxes.light, "0,4,4,6", "and its right half on the next")
t.equal(at(2, 1).boxes.lamps, "14,2,2,4", "a light is cut at the picture's cells, higher up too")
t.check(at(1, 1).boxes == nil and at(0, 0).boxes == nil, "nothing where nothing shines")
t.equal(at(0, 0).like[1][1], "pallet_outdoor", "the ground is a block of Kanto's")
t.check(lights("johto.JO_ROOM") == nil and lights("general__rustboro") == nil, "not inside, nor for the games' own")
t.finish()
