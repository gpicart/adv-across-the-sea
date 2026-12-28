-- A game saved where something solid stands now goes on beside it, without
-- the game: maps of letters and stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local FreeGround, WayOut = Kit.module("FreeGround"), Kit.module("WayOut")

-- `rows`: # is solid, ~ water, D a door and P somebody.  Cells count from 0.
local function world(rows, x, y, surfing)
  local function letter(cx, cy)
    return cy >= 0 and rows[cy + 1] and cx >= 0 and rows[cy + 1]:sub(cx + 1, cx + 1) or ""
  end
  local player = { cellX = x, cellY = y, currentElevation = 0, facing = "left", surfing = surfing }
  function player.reset(cx, cy, facing)
    player.cellX, player.cellY, player.facing, player.surfing = cx, cy, facing, false
  end
  function player.syncSavePosition() player.synced = true end
  local session = { x = x, y = y }
  local collision = { _mapDef = { midLayout = { width = #rows[1], height = #rows } } }
  function collision.inBounds(cx, cy) return letter(cx, cy) ~= "" end
  function collision.isWalkable(cx, cy) return letter(cx, cy):find("[.DP]") ~= nil end
  function collision.isWater(cx, cy) return letter(cx, cy) == "~" end
  function collision.warpAt(cx, cy) return letter(cx, cy) == "D" or nil end
  function collision.elevationAt() return 3 end
  function collision.nextElevation(_, height) return height end
  function collision.canEnter(_, cx, cy, opts)
    local swims = opts.surfing
    if swims == nil then swims = player.surfing end
    return letter(cx, cy) == "." or letter(cx, cy) == "D" or (swims == true and letter(cx, cy) == "~")
  end
  -- Another map goes on to the east, and nowhere else.
  local connections = { cardinal = function(side) return ({ right = "east" })[side] or side end,
    each = function() return { { dir = "east" } } end }
  local engine = { Collision = collision, Player = player, Connections = connections,
    Runtime = { getSession = function() return session end },
    Objects = { blocks = function(cx, cy) return letter(cx, cy) == "P" end } }
  local load
  FreeGround.new(engine, WayOut.new(engine)):install({ on = function(_, name, act)
    t.equal(name, "save.loaded", "when a game is loaded")
    load = act
  end })
  load()
  t.check(session.x == player.cellX and session.y == player.cellY, "the game says the same place")
  return player.cellX .. "," .. player.cellY, player
end

local HOUSE = { "########", "#......#", "#.####.#", "#.####.#", "#.####.#", "#......D", "########" }
local where, player = world(HOUSE, 3, 3)
t.equal(where, "3,5", "out of the house, before it and not behind")
t.check(player.facing == "left" and player.synced, "looking as before")
t.equal(world({ "#########", "#.......#", "#.#####.#", "#.#####.#", "#.#####.#", "#.#####.#", "#.#####.D",
  "#########" }, 4, 3), "4,1", "behind it, when that is nearest")

-- Who is well where they are is not moved.
t.equal(world(HOUSE, 1, 3), "1,3", "on the street")
t.equal(world(HOUSE, 2, 3), "2,3", "in a wall, one step from the street")
t.equal(world({ "#####", "#...#", "#####" }, 2, 1), "2,1", "on free ground with no way out: a riddle, not a wall")
t.equal(world({ "~~~", "~~~", "~~~" }, 1, 1, true), "1,1", "in the water")
t.equal(world({ "###", "#.#", "#.." }, 1, 0), "1,0", "in something solid that has a way out")
t.equal(world({ "#~~", "###" }, 0, 0, true), "0,0", "and one who swims away from it")

-- Not to where one is shut in again, nor onto somebody or into a door.
t.equal(world({ "#######", "#.#####", "####..#", "####.D#", "#######" }, 2, 1), "4,2", "past a yard with no way out")
t.equal(world({ "#########", "####.##..", "..#######" }, 4, 2), "7,1", "not to the yard beside it, that has no way out")
t.equal(world({ "..######", "########", "########", "#####...", }, 1, 2), "5,3",
  "past an edge where the world ends")
t.equal(world({ "####", "##P.", "####" }, 1, 1), "3,1", "past somebody")
t.equal(world({ "######", "###D.#", "######" }, 1, 1), "4,1", "past a door")
t.equal(world({ "#######", "#.###..", "#######" }, 2, 1), "5,1", "and when the wall leads only to the yard")
t.equal(world({ "###", "###" }, 1, 1), "1,1", "with nowhere to go, nothing is done")
t.equal(world({ "....", "...." }, 9, 1), "3,1", "off a map that is smaller now")

t.finish()
