-- A map whose ground was painted in Porymap: it answers what one of letters
-- does, and is seen and walked as it was painted.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapGrid, MapBlocks, GroundBlocks = Kit.module("MapGrid"), Kit.module("MapBlocks"), Kit.module("GroundBlocks")
local PaintedMaps, Johto = Kit.module("PaintedMaps"), Kit.module("Johto")

local things = { post = { cells = { 1, 1 }, blocks = { { 0x2A5 }, { 0x2AD } } } }
local function place()
  return {
    id = "JO_TEST", border = "t", grid = ",,\n,,", doors = { { 2, 1, "door", to = "JO_OTHER", at = 1 } },
    things = { { "post", 0, 2 } },
    painted = {
      width = 3, height = 3,
      kinds = {
        { 0x008, 0x00, 3, 0x00 }, { 0x01C, 0x07, 3, 0x00 }, { 0x12B, 0x29, 1, 0x15 }, { 0x00D, 0x18, 3, 0x02 },
      },
      cells = [[
        010203
        010101
        040101
      ]],
    },
  }
end

local grid = MapGrid.new(place())
t.equal(grid.width .. "x" .. grid.height, "3x3", "its size is that of the painting, not of the letters")
t.equal(GroundBlocks.at(grid, 1, 0), 0x01C, "a cell is seen as it was painted")
t.equal(GroundBlocks.at(grid, 9, -4), 0x12B, "and past an edge, as the nearest one")

local solids = grid:solids(things)
local function does(x, y)
  local cell = grid:cell(x, y, solids)
  return ("%d %d %d"):format(cell.coll, cell.elev, cell.behavior)
end
t.equal(does(0, 0), "0 3 0", "grass is walked")
t.equal(does(1, 0), "7 3 0", "a tree is not")
t.equal(does(2, 0), "41 1 21", "SURF on the sea")
t.equal(does(0, 2), "7 3 0", "a building is in the way, whatever is under it")
t.equal(does(2, 1), "0 3 105", "and a door is a door")
t.check(grid:isOpen(0, 2) and not grid:isOpen(1, 0) and not grid:isOpen(2, 0), "what is walked on foot")

-- A thing takes the same cells as on a map of letters.
local function shut(thing)
  local own = place()
  own.things = { { "it", 0, 2 } }
  local taken, out = MapGrid.new(own):solids({ it = thing }), {}
  for cell = 0, 8 do out[#out + 1] = taken[cell] == true and "#" or "." end
  return table.concat(out)
end
t.equal(shut({ cells = { 2, 1 }, blocks = { { 1, 1 } }, flat = true }), ".........", "a street takes no cells")
t.equal(shut({ cells = { 2, 1 }, blocks = { { 1, false }, { 1, 1 } }, behind = 1 }), "...#..##.",
  "nobody goes behind a gate, but where it has no roof")

local layout = MapBlocks.new(grid, things):layout()
t.equal(layout.width .. " " .. #layout.cells .. " " .. #layout.borderMids, "3 9 4", "the engine gets all of it")

local function why(change)
  local wrong = place()
  change(wrong.painted)
  local ok, message = pcall(MapGrid.new, wrong)
  return not ok and message or ""
end
t.check(why(function(p) p.cells = "0101" end):find("not as wide", 1, true), "a short row is told")
t.check(why(function(p) p.height = 4 end):find("not as high", 1, true), "and a missing one")
t.check(why(function(p) p.kinds[4] = nil end):find("no kind 04", 1, true), "and a kind there is not")

local known = {}
for _, own in ipairs(Johto.places) do known[own.id] = own end
for id in pairs(PaintedMaps) do
  t.check(known[id] and known[id].painted, id .. " is one of Johto's, with its painting")
end

-- A room made in Porymap: Johto's list is read again with one of them.
local SRC = "adv_across_the_sea.src."
local function berryHouse()
  for _, own in ipairs(require(SRC .. "Johto").places) do
    if own.id == "JO_BERRY_HOUSE" then return own end
  end
end
local walls = berryHouse().room.walls
for name in pairs(package.loaded) do
  local isRead = name:find(SRC .. "Johto", 1, true) or name:find(SRC .. "Place", 1, true)
  if isRead == 1 then package.loaded[name] = nil end
end
package.loaded[SRC .. "PaintedMaps"] = { JO_BERRY_HOUSE = "PaintedBerryHouse" }
package.loaded[SRC .. "PaintedBerryHouse"] = { width = 12, height = 9, things = { { "plant", 3, 4 } } }
local house = berryHouse()
t.equal(house.room.width .. "x" .. house.room.height .. " " .. house.room.walls, "12x9 " .. walls,
  "a room has the size it was given, and its own walls")
local blocks = Kit.module("RoomBlocks").new(house)
t.equal(blocks:cell(3, 5).coll .. " " .. blocks:cell(4, 5).coll, "7 0", "and the furniture it was given")
t.finish()
