-- Running everywhere (src/RunAnywhere.lua): with B, in buildings of the
-- regions, on the ground that Emerald says no on, and not without the shoes.
-- Logs and bridges that sink under the player end as after a walk.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/running.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local WAYS = { { "left", -1, 0 }, { "right", 1, 0 }, { "up", 0, -1 }, { "down", 0, 1 } }
local SETTLE = 60 -- frames until the logs and the bridges are still

local ROOMS = { "FR_PLAYERS_HOUSE_1F", "FR_VIRIDIAN_CITY_POKEMON_CENTER_1F", "FR_PEWTER_CITY_MART",
  "FR_CELADON_CITY_GYM", "EM_LITTLEROOT_TOWN_BRENDANS_HOUSE_1F", "EM_OLDALE_TOWN_POKEMON_CENTER_1F",
  "EM_OLDALE_TOWN_MART", "EM_RUSTBORO_CITY_GYM", "JO_VIOLET_NAMES_HOUSE", "JO_AZALEA_GYM", "JO_VIOLET_GYM" }
local GROUND = {
  { "EM_ROUTE120", "LONG_GRASS" }, { "EM_LAVARIDGE_TOWN", "HOT_SPRINGS" }, { "EM_FORTREE_CITY", "FORTREE_BRIDGE" },
  { "EM_PACIFIDLOG_TOWN", "PACIFIDLOG_HORIZONTAL_LOG_LEFT" }, { "EM_PACIFIDLOG_TOWN", "PACIFIDLOG_VERTICAL_LOG_TOP" },
}

local function shoes(on)
  Kit.setFlag(M.Constants.of("emerald"):require("flags", "FLAG_SYS_B_DASH"), on)
end

local function isFree(x, y)
  local collision = M.Collision
  return collision.inBounds(x, y) and collision.isWalkable(x, y) and not collision.isWater(x, y)
    and not collision.warpAt(x, y) and not M.Objects.blocks(x, y)
end

local function isOpen(x, y, way)
  local nx, ny = x + way[2], y + way[3]
  return isFree(nx, ny) and M.Collision.canEnter(Kit.game, nx, ny,
    { fromX = x, fromY = y, dir = way[1], elevation = M.Collision.elevationAt(x, y) })
end

-- Two free cells in a line, the first on the ground asked for if any.
local function stretch(ground)
  local layout = M.Collision._mapDef.midLayout
  for y = 0, layout.height - 1 do
    for x = 0, layout.width - 1 do
      if isFree(x, y) and (not ground or M.Collision.behavior(x, y) == ground) then
        for _, way in ipairs(WAYS) do
          if isOpen(x, y, way) then return x, y, way[1] end
        end
      end
    end
  end
end

-- A step, with B down unless `isWalk`: whether the player moved, ran, and in
-- how many frames.  The way is let go as the step begins, or it would be two.
local function dash(way, isWalk)
  local player, input = M.Player, Kit.game.input
  local x, y, frames = player.cellX, player.cellY, 0
  input.state.b = not isWalk
  Kit.waitFor(function()
    U.hold(Kit.game, way, 1)
    return player.moving
  end, 60)
  local ran = player.running
  Kit.waitFor(function()
    frames = frames + 1
    return not player.moving
  end, 60)
  input.state.b = false
  return player.cellX ~= x or player.cellY ~= y, ran, frames
end

local function layoutNow()
  local layout, cells = M.Collision._mapDef.midLayout, {}
  for y = 0, layout.height - 1 do
    for x = 0, layout.width - 1 do cells[#cells + 1] = layout:midAt(x, y) end
  end
  return table.concat(cells, ",")
end

local function runsOn(map, name, ground)
  Kit.go(map, 1, 1, "down")
  local x, y, way = stretch(ground)
  if not check(x, name .. " has room to run") then return end
  Kit.go(map, x, y, way)
  U.wait(SETTLE)
  local moved, ran, frames = dash(way)
  check(moved and ran, ("%s: runs %s from %d,%d (%d frames)"):format(name, way, x, y, frames))
  return x, y, way
end

local function rooms()
  shoes(true)
  for _, map in ipairs(ROOMS) do
    runsOn(map, map)
    if map:find("GYM") then Kit.shot("running-" .. map) end
  end
end

local BACK = { left = "right", right = "left", up = "down", down = "up" }

-- There and back several times from a cell: the ground it leaves.
local function trips(map, x, y, way, isWalk)
  Kit.go(map, x, y, way)
  U.wait(SETTLE)
  for _ = 1, 4 do
    dash(way, isWalk)
    dash(BACK[way], isWalk)
  end
  U.wait(SETTLE)
  return Kit.where(), layoutNow()
end

local function ground()
  local MB = require("src.core.game3.mb")
  for _, row in ipairs(GROUND) do
    local map, name = row[1], row[2]
    local x, y, way = runsOn(map, name, MB.id(name))
    if x then
      local _, walked = trips(map, x, y, way, true)
      local at, ran = trips(map, x, y, way)
      equal(at, ("%s %d,%d"):format(map, x, y), name .. ": back at the start")
      check(ran == walked, name .. ": the ground is as after a walk")
    end
  end
end

-- The puzzle of SOOTOPOLIS CITY's GYM: each cell of ice cracks on the way.
local function ice()
  local map, collision = "EM_SOOTOPOLIS_CITY_GYM_1F", M.Collision
  local MB = require("src.core.game3.mb")
  shoes(true)
  local x, y, way = runsOn(map, "THIN_ICE", MB.id("THIN_ICE"))
  if not x then return end
  Kit.go("EM_OLDALE_TOWN", 10, 10) -- away and back, and the ice is whole again
  Kit.go(map, x, y, way)
  U.wait(SETTLE)
  local seen = {}
  for _ = 1, 2 do
    dash(way)
    seen[#seen + 1] = { M.Player.cellX, M.Player.cellY }
  end
  U.wait(SETTLE)
  for i, cell in ipairs(seen) do
    equal(collision.behavior(cell[1], cell[2]), MB.id("CRACKED_ICE"), "ice " .. i .. " cracks under who runs")
  end
end

local function withoutShoes()
  shoes(false)
  for _, map in ipairs({ ROOMS[1], ROOMS[5], "EM_OLDALE_TOWN" }) do
    Kit.go(map, 1, 1, "down")
    local x, y, way = stretch()
    Kit.go(map, x, y, way)
    local moved, ran = dash(way)
    check(moved and not ran, map .. ": without the shoes one walks")
  end
end

return Kit.run("running", { rooms, ground, ice, withoutShoes })
