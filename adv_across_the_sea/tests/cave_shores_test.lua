-- Where the water of a cave ends, and how a high floor meets the walls.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local MapGrid, GroundBlocks = Kit.module("MapGrid"), Kit.module("GroundBlocks")
local HostTiles = Kit.module("HostTiles")
local CAVE, CORNERS, BANKS = HostTiles.CAVE, HostTiles.CORNERS, HostTiles.BANKS

local function reader(rows)
  local grid = MapGrid.new({ id = "C", border = "#", grid = rows })
  return function(x, y) return GroundBlocks.at(grid, x, y) end
end

local blockOf = reader([[
  ########
  #ccOOcc#
  #OOOOOO#
  #OO**OO#
  #OOOOOO#
  ########
]])
t.equal(blockOf(3, 1), CAVE + 0x1A5, "water in a corner, with rocks above and beside it")
t.equal(blockOf(3, 2), HostTiles.lapped(CAVE + 0x1AE, CORNERS.left), "the corner of the land is seen in the water")
t.equal(blockOf(4, 2), HostTiles.lapped(CAVE + 0x1AE, CORNERS.right), "also on the right")
t.equal(blockOf(3, 3), HostTiles.lapped(CAVE + 0x282, BANKS.left), "a boulder by the water stands behind the rim")
t.equal(blockOf(4, 3), HostTiles.lapped(CAVE + 0x282, BANKS.right), "also where it ends on the right")
t.equal(blockOf(5, 4), HostTiles.lapped(CAVE + 0x1AE, CORNERS.left), "and has its own corner")

local meets = reader([[
  #########
  ##uuuu###
  ##EEnE###
  #ccccccc#
  #########
]])
t.equal(meets(2, 2), CAVE + 0x299, "the rock of a high floor goes on in the wall")
t.equal(meets(1, 2), CAVE + 0x299, "and the wall in it")
t.equal(meets(5, 2), CAVE + 0x299, "also on the other side")

local steps = reader([[
  #########
  #ccccccc#
  #cccEuuE#
  #cEuuuuE#
  #cEEEEEE#
  #########
]])
t.equal(steps(4, 3), CAVE + 0x2D1, "a high floor ends under the side of another part of it")

-- The picture of a lap, in three pixels: the rim goes over the bare floor only.
local tiles = HostTiles.new({}, nil)
tiles.sheets["general__cave"] = {}
tiles.kept = { [CAVE + 0x281] = { "floor", "floor", "floor" }, [CAVE + 0x282] = { "stone", "floor", "floor" },
  [CAVE + 0x133] = { "rim", "rim", "floor" } }
local LAPPED = HostTiles.lapped(CAVE + 0x282, BANKS.middle)
t.equal(table.concat(tiles:block(LAPPED, "under"), " "), "stone rim floor", "the boulder is in front of the rim")
local pair, own = HostTiles.nameOf(LAPPED)
t.equal(pair .. " " .. own, "general__cave " .. 0x282, "to the player's game it is the boulder's block")

t.finish()
