-- Where the sand of a beach ends: in foam, in grass, in both, and where it
-- does not end at all.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapGrid, GroundBlocks = Kit.module("MapGrid"), Kit.module("GroundBlocks")
local HostTiles = Kit.module("HostTiles")

local grid = MapGrid.new({ id = "B", border = "~", grid = [[
  ~~~~~~~~
  ~yyyy,,~
  ~yyyy,,~
  ~yyyy..~
  ~yyyy..~
  ~~~~~~~~
]] })
local function blockOf(x, y) return GroundBlocks.at(grid, x, y) end

t.equal(blockOf(1, 1), 0x10C, "a corner of the beach ends in foam")
t.equal(blockOf(2, 1), 0x10D, "and so does its upper side")
t.equal(blockOf(2, 2), 0x0DC, "nothing but sand inside")
t.equal(blockOf(4, 2), 0x0DD, "grass at a side")
t.equal(blockOf(4, 1), HostTiles.shore(0x10D, 0x0DD), "foam above and grass at a side")
t.equal(blockOf(4, 3), 0x103, "a path of sand goes on into it, with a bite of the grass above")
t.equal(blockOf(5, 3), 0x0D4, "and the path has no edge on that side either")
t.equal(blockOf(0, 1), 0x12B, "the sea by a beach has no rocks, though there is grass near")
t.check(not pcall(HostTiles.shore, 0x10D, 0x0DC), "sand that ends nowhere is no shore")

-- The picture of sand that ends in both: grass over foam over sand.  Three
-- pixels of a block are enough.
local tiles = HostTiles.new({}, nil)
tiles.sheets[HostTiles.PAIR] = { layer = function() return {} end } -- no lawn
tiles.kept = { [0x0DC] = { "sand", "sand", "sand" }, [0x0DD] = { "sand", "sand", "grass" },
  [0x10D] = { "sand", "foam", "foam" } }
tiles.moving = { water = { slots = { [0x10D] = 0 } } }
local SHORE = HostTiles.shore(0x10D, 0x0DD)
t.equal(table.concat(tiles:block(SHORE, "under"), " "), "sand foam grass", "both edges are seen, the grass in front")
t.equal(tiles:motion(SHORE), "water", "its foam moves")
local pair, own = HostTiles.nameOf(SHORE)
t.equal(pair .. " " .. own, HostTiles.PAIR .. " " .. 0x10D, "to the player's game it is the foam's block")

t.finish()
