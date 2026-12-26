-- Walks all of Johto's maps inside Emerald: each cell lets through what the
-- map's file says, the sea moves, painting a map takes little time, its memory
-- is given back, and every door leads somewhere and back.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/johto.lua
--
-- SHOT_DIR gets a picture of each corner, the middle and each building of every map.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M = Kit.U, Kit.M
local SOURCES = "mods.adv_across_the_sea.src."
local SLOWEST = 1.0 -- seconds to paint a map
local TRIPS, ALLOWED = 5, 1.03 -- the memory of the last trip against the second's
local LANDING = 0x63 -- a door to the left
local STEPS = { { "up", 0, -1 }, { "down", 0, 1 }, { "left", -1, 0 }, { "right", 1, 0 } }

local function sources(name) return require(SOURCES .. name) end

-- Nobody and nothing on the map but the player, and no scenes.
local function alone(place)
  for _, events in ipairs({ Kit.game.data.maps[place.id], M.Space.bundle.events[place.id] }) do
    events.objects, events.coordEvents, events.bgEvents = {}, {}, {}
    events.mapScripts = { onFrame = {}, onWarpIntoMap = {}, onDiveWarp = {} }
  end
end

-- The cells that can be walked from (x, y).  A door is not walked through.
local function reachable(blocks, x, y)
  local grid, doors = blocks.grid, {}
  for _, door in ipairs(grid.place.doors or {}) do doors[door[2] * grid.width + door[1]] = true end
  local seen, todo = {}, { { x, y } }
  local count = 0
  while #todo > 0 do
    local at = table.remove(todo)
    local cx, cy = at[1], at[2]
    local inside = cx >= 0 and cy >= 0 and cx < grid.width and cy < grid.height
    local key = cy * grid.width + cx
    if inside and not seen[key] and not doors[key] and blocks:cell(cx, cy).coll == 0 then
      seen[key], count = true, count + 1
      for _, step in ipairs(STEPS) do todo[#todo + 1] = { cx + step[2], cy + step[3] } end
    end
  end
  return seen, count
end

-- A cell to begin on: outside a path, and in a house the one before its door.
local function startOf(blocks)
  local grid, place = blocks.grid, blocks.grid.place
  if place.room then
    local door = place.doors[1]
    return door[1], door[2] + (door[3] == "down" and -1 or 1)
  end
  for y = 1, grid.height - 2 do
    for x = 1, grid.width - 2 do
      local road = not grid.letter or grid:letter(x, y) == "." -- a painted map has no letters
      if road and blocks:cell(x, y).coll == 0 then return x, y end
    end
  end
end

-- Every cell against the engine's own rule for entering it.
local function cells(game, place, blocks)
  local wrong, grid = 0, blocks.grid
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      local open = M.Collision.canEnter(game, x, y, { ignoreObjects = true, fromX = x, fromY = y }) and true or false
      if open ~= (blocks:cell(x, y).coll == 0) then wrong = wrong + 1 end
    end
  end
  Kit.equal(wrong, 0, place.id .. ": cells that do not do what its file says")
end

-- On foot: along each direction until something is in the way, several times.
local function walk(place, blocks, x, y)
  local seen, grid = reachable(blocks, x, y), blocks.grid
  local moved, wrong = 0, 0
  for _, turn in ipairs({ 4, 2, 3, 1, 4, 1, 3, 2 }) do
    local step = STEPS[turn]
    repeat
      local cx, cy = M.Player.cellX + step[2], M.Player.cellY + step[3]
      local free = cx >= 0 and cx < grid.width and seen[cy * grid.width + cx]
      if not free and blocks:cell(cx, cy).coll == 0 then break end -- a door
      local went = Kit.step(step[1])
      if (went or false) ~= (free or false) then wrong = wrong + 1 end
      if went then moved = moved + 1 end
    until not went or moved > 200
  end
  Kit.check(moved > 6 and wrong == 0, ("%s: %d steps, %d went wrong"):format(place.id, moved, wrong))
end

-- Twice: the first press may only turn the player.
local function press(way)
  Kit.step(way)
  Kit.step(way)
end

-- Up each thing's stairs, trying their sides at each step.
local function stairs(place, blocks)
  for _, thing in ipairs(place.things) do
    local kind = place.grid and sources("MapThings")[thing[1]]
    if kind and kind.steps then
      local steps = {}
      for _, step in ipairs(kind.steps) do
        if step[1] < kind.cells[1] and step[2] < kind.cells[2] then steps[#steps + 1] = step end
      end
      local x, foot, aside = thing[2] + steps[1][1], thing[3], 0
      Kit.go(place.id, x, foot + 1)
      for _ = 1, #steps do
        press("up")
        press("right")
        if blocks:cell(M.Player.cellX, M.Player.cellY).behavior ~= LANDING then press("left") end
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

local function shots(place, blocks, x0, y0)
  local seen, grid = reachable(blocks, x0, y0), blocks.grid
  local spots = place.room and { { 0.5, 0.5 } } or { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 }, { 0.5, 0.5 } }
  for _, thing in ipairs(place.grid and place.things or {}) do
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

local function newImport(region)
  local Regions, Cache = sources("RegionImport"), require("src.import.CacheFs")
  local kanto = Regions.find(sources("Regions")[1], { CacheFs = Cache, GameVersion = require("src.core.GameVersion"),
    isReady = require("src.import.RomImporter").isReady })
  local tiles = sources("HostTiles").new(kanto, require("src.import.gba.native_pack").decodePalettes)
  local nobody = { exists = function() return false end, read = function() end }
  return sources("OwnImport").new(region, sources("MapThings"), tiles, nobody)
end

local function timePainting(place, import)
  local start = love.timer.getTime()
  import:files(place.id)
  local first = love.timer.getTime() - start
  Kit.check(first < SLOWEST, ("%s: painted in %.0f ms, %d blocks"):format(place.id, first * 1000,
    #import.blocks[place.id].list))
end

-- Every door of the map, walked into, and back through the one it leads to.
local function doors(place)
  for i, door in ipairs(place.doors or {}) do
    local way = ({ door = "up", down = "down", left = "left", right = "right", stairsUp = "right",
      stairsDown = "left" })[door[3]]
    local step = ({ up = { 0, 1 }, down = { 0, -1 }, left = { 1, 0 }, right = { -1, 0 } })[way]
    local x, y = door[1] + step[1], door[2] + step[2]
    if way == "left" then x, y = door[1], door[2] + 1 end -- a landing, from its stairs
    Kit.go(place.id, x, y)
    if x == door[1] and way == "left" then press("up") end
    for _ = 1, 4 do
      if M.Map.current == place.id and not M.Warp._busy then press(way) end
    end
    Kit.waitFor(function() return M.Map.current == door.to and not M.Warp._busy end, 300)
    U.wait(60)
    Kit.check(M.Map.current == door.to, ("%s: door %d leads to %s"):format(place.id, i, Kit.where()))
  end
end

local function visit(place, import)
  local blocks = import.blocks[place.id]
  local x, y = startOf(blocks)
  timePainting(place, import)
  local began = love.timer.getTime()
  Kit.check(Kit.go(place.id, x, y), ("%s: there, in %.1f s"):format(place.id, love.timer.getTime() - began))
  Kit.equal(Kit.game.mods.exports.adv_across_the_sea.regionOf(place.id), "johto", place.id .. "'s region")
  cells(Kit.game, place, blocks)
  walk(place, blocks, x, y)
  if place.grid then
    sea(place)
    memory(place, x, y)
  end
  stairs(place, blocks)
  shots(place, blocks, x, y)
  doors(place)
end

return Kit.run("johto", {
  function()
    M.Tiles = require("src.core.game3.tileset_native")
    local region = sources("Johto")
    local import = newImport(region)
    for _, place in ipairs(region.places) do alone(place) end
    for _, place in ipairs(region.places) do visit(place, import) end
  end,
})
