-- Doors by region, and the clock of the tiles that move.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto = Kit.kanto()
local RegionDoors, RegionTiles = Kit.module("RegionDoors"), Kit.module("RegionTiles")
local RegionCache = Kit.module("RegionCache")
local function owns(id) return RegionCache.ownsMap(kanto, id) end

local list = RegionDoors.adapt(kanto, {
  doors = { General = { file = "general.rgba", frames = 3 } },
  by_mid = { [61] = { mid = 61, tile = "General" } },
})
t.equal(list.doors["kanto.General"].file, "kanto.general.rgba", "the picture's file has the tag")
t.equal(list.by_mid[61].tile, "kanto.General", "and so does the door's name")

local current
local engine = { _manifest = "emerald's", _manifestLoaded = true }
function engine.getDoorEntryAt()
  return { tile = engine._manifest == list and "kanto.General" or "General" }, engine._manifest
end
local function listAt() return (select(2, engine.getDoorEntryAt(current, 1, 1))) end
function engine.draw() engine.drawn = engine._manifest end
RegionDoors.install(engine, list, owns, function() return current end)
current = "FR_PALLET_TOWN"
t.equal(listAt(), list, "Kanto's list on a Kanto map")
t.equal(engine._manifest, "emerald's", "Emerald's is back after it")
current = "EM_ROUTE101"
t.equal(listAt(), "emerald's", "Emerald's list on Emerald's")
engine._activeAnim = { mapId = "FR_OAKS_LAB", tile = "kanto.General" }
engine.draw()
t.equal(engine.drawn, list, "the door is drawn from the list it came from, whatever map it leads to")
engine._activeAnim = { mapId = "FR_PALLET_TOWN", tile = "General" }
engine.draw()
t.equal(engine.drawn, "emerald's", "and Emerald's from its own")

-- One of ours is told where it is on its cell; the engine draws one higher
-- than a cell from the cell above it on.
function engine.getDoorEntryAt() return { tile = "Ours" } end
function engine.draw(x, y) engine.at = x .. "," .. y end
RegionDoors.install(engine, { doors = { Ours = { left = -5, down = -4, frame_height = 20 } } }, owns,
  function() return current end)
RegionDoors.install(engine, { doors = { Ours = { left = 1, down = 2, frame_height = 13 } } },
  function(id) return id == "JO_A" end, function() return current end)
engine._activeAnim = { tile = "Ours" }
for _, row in ipairs({ { "FR_A", "105,88" }, { "JO_A", "99,98" }, { "FR_A", "105,88" } }) do
  current = row[1]
  engine.getDoorEntryAt(current, 1, 1)
  engine.draw(100, 100)
  t.equal(engine.at, row[2], "a door that two regions have is moved once, on " .. current)
end

local entered, clock = {}, nil
local animation = { _rse = "emerald's clock" }
function animation.enterMap(pair) entered[#entered + 1] = pair end
function animation.step() clock = animation._rse end
local map = { current = "FR_A", _def = { pair = "kanto.x__y" } }
RegionTiles.install(animation, map, owns)
animation.step()
animation.step()
t.equal(clock, nil, "Kanto's tiles go by FireRed's clock")
t.equal(animation._rse, "emerald's clock", "Emerald's is kept")
t.equal(table.concat(entered, " "), "kanto.x__y", "a map is entered once")
map.current = "EM_A"
animation.step()
t.equal(clock, "emerald's clock", "Emerald's tiles go by their own")
map.current = "FR_A"
animation.step()
t.equal(#entered, 2, "coming back enters it again")
t.finish()
