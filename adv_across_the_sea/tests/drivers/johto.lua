-- Walks all of Johto's maps inside Emerald: each cell lets through what its
-- letter says, the sea moves, painting a map takes little time and
-- its memory is given back.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/johto.lua
--
-- SHOT_DIR gets a picture of each corner, the middle and each building of every map.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M = Kit.U, Kit.M
local SOURCES = "mods.adv_across_the_sea.src."
local SLOWEST = 1.0 -- seconds to paint a map
local TRIPS, ALLOWED = 5, 1.03 -- the memory of the last trip against the second's
local STEPS = { { "up", 0, -1 }, { "down", 0, 1 }, { "left", -1, 0 }, { "right", 1, 0 } }

local function sources(name) return require(SOURCES .. name) end

-- The cells that can be walked from (x, y), by the letters of the map.
local function reachable(grid, solids, x, y)
  local seen, todo = {}, { { x, y } }
  local count = 0
  while #todo > 0 do
    local at = table.remove(todo)
    local cx, cy = at[1], at[2]
    local inside = cx >= 0 and cy >= 0 and cx < grid.width and cy < grid.height
    local key = cy * grid.width + cx
    if inside and not seen[key] and grid:cell(cx, cy, solids).coll == 0 then
      seen[key], count = true, count + 1
      for _, step in ipairs(STEPS) do todo[#todo + 1] = { cx + step[2], cy + step[3] } end
    end
  end
  return seen, count
end

local function firstPath(grid)
  local solids = grid:solids(sources("MapThings"))
  for y = 1, grid.height - 2 do
    for x = 1, grid.width - 2 do
      if grid:letter(x, y) == "." and not solids[y * grid.width + x] then return x, y end
    end
  end
end

-- Every cell against the engine's own rule for entering it.
local function cells(game, place, grid, solids)
  local wrong = 0
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      local open = M.Collision.canEnter(game, x, y, { ignoreObjects = true, fromX = x, fromY = y }) and true or false
      if open ~= (grid:cell(x, y, solids).coll == 0) then wrong = wrong + 1 end
    end
  end
  Kit.equal(wrong, 0, place.id .. ": cells that do not do what their letter says")
end

-- On foot: along each direction until something is in the way, several times.
local function walk(place, grid, solids, x, y)
  local seen = reachable(grid, solids, x, y)
  local moved, wrong = 0, 0
  for _, turn in ipairs({ 4, 2, 3, 1, 4, 1, 3, 2 }) do
    local step = STEPS[turn]
    repeat
      local free = seen[(M.Player.cellY + step[3]) * grid.width + M.Player.cellX + step[2]]
      local went = Kit.step(step[1])
      if (went or false) ~= (free or false) then wrong = wrong + 1 end
      if went then moved = moved + 1 end
    until not went or moved > 200
  end
  Kit.check(moved > 10 and wrong == 0, ("%s: %d steps, %d went wrong"):format(place.id, moved, wrong))
end

-- Twice: the first press may only turn the player.
local function press(way)
  Kit.step(way)
  Kit.step(way)
end

-- Up each thing's stairs, trying their sides at each step.
local function stairs(place)
  for _, thing in ipairs(place.things) do
    local steps = sources("MapThings")[thing[1]].steps
    if steps then
      local x, foot, aside = thing[2] + steps[1][1], thing[3], 0
      Kit.go(place.id, x, foot + 1)
      for _ = 1, #steps do
        press("up")
        press("right")
        press("left")
        if M.Player.cellX ~= x then aside = aside + 1 end
      end
      press("up")
      Kit.shot(place.id .. "-stairs")
      local up = foot + 1 - M.Player.cellY
      Kit.check(up == #steps and aside == 0, ("%s: %s, %d of %d steps up, %d aside"):format(place.id, thing[1], up,
        #steps, aside))
    end
  end
end

local function sea(place)
  local ts = M.Tiles.get(M.Map._def.pair)
  local changes, before = 0, nil
  for _ = 1, 12 do
    local now = ts.imageData:getString()
    if before and now ~= before then changes = changes + 1 end
    before = now
    U.wait(16)
  end
  Kit.check(changes > 3, place.id .. ": its sea moves")
end

local function shots(place, grid, solids)
  local seen = reachable(grid, solids, firstPath(grid))
  local spots = { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 }, { 0.5, 0.5 } }
  for _, thing in ipairs(place.things) do
    local wide = sources("MapThings")[thing[1]].cells[1]
    if wide >= 4 then spots[#spots + 1] = { (thing[2] + wide / 2) / grid.width, (thing[3] + 1) / grid.height } end
  end
  for i, spot in ipairs(spots) do
    local best, x, y = math.huge, 0, 0
    for key in pairs(seen) do
      local cx, cy = key % grid.width, math.floor(key / grid.width)
      local far = (cx - spot[1] * grid.width) ^ 2 + (cy - spot[2] * grid.height) ^ 2
      if far < best then best, x, y = far, cx, cy end
    end
    Kit.go(place.id, x, y)
    Kit.shot(place.id .. "-" .. i)
    U.wait(3)
  end
end

-- Coming and going: what is painted again and again has to be let go.
local function memory(place, x, y)
  local before, after
  for trip = 1, TRIPS do
    Kit.go("EM_OLDALE_TOWN", 10, 10)
    Kit.go(place.id, x, y)
    collectgarbage()
    collectgarbage()
    after = collectgarbage("count") / 1024 + love.graphics.getStats().texturememory / 1048576
    if trip == 2 then before = after end
  end
  Kit.check(after <= before * ALLOWED, ("%s: %.0f MB after %d trips, %.0f after 2"):format(place.id, after, TRIPS,
    before))
end

local function timePainting(place, region)
  local Regions, Cache = sources("RegionImport"), require("src.import.CacheFs")
  local kanto = Regions.find(sources("Regions")[1], { CacheFs = Cache, GameVersion = require("src.core.GameVersion"),
    isReady = require("src.import.RomImporter").isReady })
  local tiles = sources("HostTiles").new(kanto, require("src.import.gba.native_pack").decodePalettes)
  local import = sources("OwnImport").new(region, sources("MapThings"), tiles)
  local start = love.timer.getTime()
  import:files(place.id)
  local first = love.timer.getTime() - start
  Kit.check(first < SLOWEST, ("%s: painted in %.0f ms, %d blocks"):format(place.id, first * 1000,
    #import.blocks[place.id].list))
end

local function visit(place, region)
  local grid = sources("MapGrid").new(place)
  local solids = grid:solids(sources("MapThings"))
  local x, y = firstPath(grid)
  timePainting(place, region)
  local start = love.timer.getTime()
  Kit.check(Kit.go(place.id, x, y), ("%s: there, in %.1f s"):format(place.id, love.timer.getTime() - start))
  Kit.equal(Kit.game.mods.exports.adv_across_the_sea.regionOf(place.id), "johto", place.id .. "'s region")
  cells(Kit.game, place, grid, solids)
  walk(place, grid, solids, x, y)
  sea(place)
  stairs(place)
  memory(place, x, y)
  shots(place, grid, solids)
end

return Kit.run("johto", {
  function()
    M.Tiles = require("src.core.game3.tileset_native")
    local region = sources("Johto")
    for _, place in ipairs(region.places) do visit(place, region) end
  end,
})
