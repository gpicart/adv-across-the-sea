-- The National Park: its fountain, its pool and its flowers move, also on the
-- days of the contest, and what lies on its ground takes none of it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local NativePack = require("src.import.gba.native_pack")
local BlockFiles, MapBlocks, MapGrid = Kit.module("BlockFiles"), Kit.module("MapBlocks"), Kit.module("MapGrid")
local Fountain, things = Kit.module("ParkFountain"), Kit.module("MapThings")
local SIZE = 256

local function same(a, b)
  for at = 0, a.width * a.height - 1 do
    if a.pixels[at] ~= b.pixels[at] then return false end
  end
  return true
end

local pictures = {}
for frame = 0, Fountain.FRAMES - 1 do pictures[frame] = Fountain.draw(nil, frame) end
t.check(same(Fountain.draw(), pictures[0]), "without a number it is the first picture")
for frame = 0, Fountain.FRAMES - 1 do
  t.check(not same(pictures[frame], pictures[(frame + 1) % Fountain.FRAMES]), "it moves after picture " .. frame)
end
local kind = things.fountain
t.equal(pictures[0].width, kind.cells[1] * 16, "as wide as its cells")
t.check(pictures[0].height <= kind.high * 16, "and not higher than it says")

-- Kanto's tiles, all of one colour.
local tiles = { MOVING = {}, block = function(_, _, name)
  local out = {}
  if name == "under" then for at = 0, SIZE - 1 do out[at] = 5 end end
  return out
end }
local NOTHING = { width = 0, height = 0, pixels = {} }
local function draw(name, frame) return name == "fountain" and pictures[frame or 0] or NOTHING end

local function moves(place)
  local files = BlockFiles.of(MapBlocks.new(MapGrid.new(place, {}), things), tiles, draw)
  local banks = assert(loadstring(files["anim_manifest.lua"]))().banks
  t.equal(#banks, 2, place.id .. ": it moves under the people and over them")
  for _, bank in ipairs(banks) do
    local isOver = bank.overFile ~= nil
    local mids, file = isOver and bank.overMids or bank.mids, files[bank.overFile or bank.file]
    t.check(#mids >= 6, place.id .. ": two rows of three cells of the fountain, at least")
    t.equal(#file, #mids * bank.frames * SIZE, "each in each picture")
    local still = NativePack.decodeIdx(files[isOver and "mids_over.idx" or "mids.idx"])
    local isSame = true
    for i, mid in ipairs(mids) do
      for at = 1, SIZE do isSame = isSame and still.pixels[mid * SIZE + at] == file:byte((i - 1) * SIZE + at) end
    end
    t.check(isSame, place.id .. ": and begins as it is painted")
  end
end

moves(Kit.module("PlaceNationalPark"))
moves(Kit.module("PlaceParkContest"))

-- The pool is drawn where there is water, and what lies on the ground is
-- walked, or swum, as before.
local park = Kit.module("PlaceNationalPark")
local grid = MapGrid.new(park, {})
local solids, shore = grid:solids(things), Kit.module("ParkFloor").SHORE
local frames = {}
for _, row in ipairs(park.things) do
  local thing = things[row[1]]
  if thing.frames then frames[thing.frames] = true end
  if row[1] == "pool" then
    for y, away in ipairs(shore) do
      for x = 0, thing.cells[1] - 1 do
        local isDrawn = x >= away and x < thing.cells[1] - away
        t.equal(grid:letter(row[2] + x, row[3] - #shore + y) == "o", isDrawn, "water at " .. x .. "," .. y)
      end
    end
    t.check(not solids[(row[3] - 1) * grid.width + row[2] + 7], "one swims in the pool")
  elseif row[1] == "parkEmblem" then
    t.check(not solids[row[3] * grid.width + row[2] + 2], "one walks on the ball of the square")
  end
end
t.check(next(frames) and not next(frames, next(frames)), "all that moves has as many pictures")

t.finish()
