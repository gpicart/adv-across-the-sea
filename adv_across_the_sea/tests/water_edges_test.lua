-- The edges of the ponds and of the sea, and what they hide of a reflection.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapGrid, GroundBlocks = Kit.module("MapGrid"), Kit.module("GroundBlocks")
local HostTiles, WaterEdges = Kit.module("HostTiles"), Kit.module("WaterEdges")
local BlockPainter, Picture = Kit.module("BlockPainter"), Kit.module("Picture")
local LEFT, RIGHT, BOTH, MIDDLE, BANK_LEFT, BANK_RIGHT = 1, 2, 3, 4, 5, 6

-- A cell as its block and its edge, 0 for none.
local function reader(rows)
  local grid = MapGrid.new({ id = "W", border = ",", grid = rows })
  return function(x, y)
    local block, edge = WaterEdges.split(GroundBlocks.at(grid, x, y) % 0x1000000)
    return ("%X:%d"):format(block, edge or 0)
  end
end

local pond = reader([[
  ,,,,,,,,
  ,,oo,,o,
  ,oooo,o,
  ,o^^oooo
  ,oooo.f,
  ,,,,,,,,
]])
t.equal(pond(2, 1), "1A5:0", "a corner of the pond has a block of the game's")
t.equal(pond(2, 2), "1AE:" .. LEFT, "the corner of the land is seen in the water")
t.equal(pond(3, 2), "1AE:" .. RIGHT, "also on the right")
t.equal(pond(1, 4), "1AD:" .. RIGHT, "and beside an islet")
t.equal(pond(2, 3):match(":(%d)"), tostring(BANK_LEFT), "the islet has a rim behind its rock")
t.equal(pond(3, 3):match(":(%d)"), tostring(BANK_RIGHT), "also where it ends on the right")
t.equal(pond(6, 4), "4:" .. MIDDLE, "flowers by the water have it behind them")
t.equal(pond(6, 1), ("%X:0"):format(HostTiles.NARROW + 0x1A5), "a pond one cell wide ends on both sides")
t.equal(pond(6, 3), "1AE:" .. BOTH, "with both corners where it opens")

local sea = reader([[
  ,,~~~~yy
  ~~~~~~yy
  ==~~yyyy
  ==~~^^~~
]])
t.equal(sea(2, 1), "12B:" .. LEFT, "the sea has them too")
t.equal(sea(5, 1), "12B:0", "but not by a beach, which ends in foam")
t.equal(sea(0, 2), "1BE:0", "a pier has no rim")
t.equal(sea(4, 2):match(":(%d)"), "0", "nor has the sand")

local bank = reader([[
  tt^^tt
  tt^^tt
  ~~~~~~
]])
t.equal(bank(1, 2) .. " " .. bank(2, 2) .. " " .. bank(3, 2) .. " " .. bank(4, 2), "123:0 123:0 123:0 123:0",
  "the bank goes on under a rock that stands between trees")
local cliff = reader([[
  tt^^~~
  tt^^~~
  ~~~~~~
]])
t.equal(cliff(2, 2):match("^%x+"), "12B", "a rock with the sea beside it comes down into the water")

local slabs = reader("oooo\nllll")
t.equal(slabs(1, 1):match(":(%d)"), "0", "the pool of a park has a curb of its own")

-- Pictures of three pixels.
local GREEN, LEAF = Picture.color({ 115, 206, 165 }), Picture.color({ 189, 255, 140 })
local RIM = Picture.color({ 90, 58, 66 })
local pictures = { [0x133] = { RIM, RIM, GREEN }, [0x12B] = { "sea", "sea", "sea" },
  [0x130] = { "land", "sea", "sea" }, [0x131] = { "sea", "sea", "coast" } }
local function seen(block) return pictures[block] end
local under = WaterEdges.over({ LEAF, GREEN, GREEN }, 0x01C, MIDDLE, seen)
t.check(under[1] == LEAF and under[2] == RIM and under[3] == GREEN, "the rim is behind the leaves of a tree")
t.equal(table.concat(WaterEdges.over({ "sea", "sea", "sea" }, 0x12B, BOTH, seen), " "), "land sea coast", "two corners")

-- Only the open water of a block shows who is reflected in it.
local tiles = HostTiles.new({}, nil)
local rocks = { [0x12B] = {}, [0x130] = { [0] = 1 } }
tiles.sheets[HostTiles.PAIR] = { layer = function(_, block) return rocks[block] or {} end }
local cornered = 0x12B + RIGHT * 0x200000
t.check(tiles:hides(cornered)[0] and not tiles:hides(cornered)[1], "the corner hides it")
t.equal(next(tiles:hides(0x12B)), nil, "the open sea does not")
local painter = BlockPainter.new({}, { block = function() return { "sea", "sea", "sea" } end,
  hides = function() return { [1] = true } end })
local cover = painter:cover({ ground = 0x12B }, { "land", "sea", "post" })
t.check(cover[1] == "land" and not cover[2] and cover[3] == "post", "nor what stands in it lets it be seen")

t.finish()
