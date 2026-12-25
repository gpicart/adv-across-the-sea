-- Opens every map of a region and writes what it is and how it looks, once
-- in the region's own game and once inside Emerald, for tools/maps_compare.py
-- to tell the two apart (tools/maps.sh runs all of it).
--
-- Both games are put in the same state: everyone is on the map, whatever the
-- story says, facing down and still, and no script runs.  The weather is
-- compared as a number and left out of the picture: each game draws the same
-- shade and fog in its own tone.  FireRed's drawing of a place, shown on
-- entering some, is left out too: Emerald has none yet.
--
--   OUT     the folder for <map>.txt and <map>.png
--   SHARD   "i/n": only the maps i, i+n, i+2n... (default 0/1)
--   ONLY    a space list of maps
local U = require("tests.drivers.util")

local OUT = assert(os.getenv("OUT"), "OUT is not set")
local GameVersion = require("src.core.GameVersion")
local HOST = GameVersion.get() == "emerald"
local SPRITES = HOST and 10000 or 0
local TAG = HOST and "kanto." or ""
local PLAZA = "FR_UNION_ROOM_PLAZA" -- the engine's own, not one of the game's maps
-- FireRed's WANDER_AROUND_SLOWER, which Emerald lacks, and WANDER_AROUND.
local SLOWER, WANDER = 80, 2
local STEPS = 90 -- how far the moving tiles are taken before the picture

local function log(...) print("[maps]", ...) end

local function waitFor(test, frames)
  for _ = 1, frames do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function newGame(game)
  local Runtime = require("src.core.game3.runtime")
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  assert(waitFor(function() return Runtime.getSession() and game.phase == "field" end, 2500), "no new game")
  U.wait(60)
  return Runtime
end

-- The same still state in both games.
local function holdStill()
  local Space = require("src.core.game3.scripting.space")
  for _, events in pairs(Space.bundle.events) do
    events.mapScripts, events.coordEvents = {}, {}
    for _, person in ipairs(events.objects or {}) do
      person.scriptKey, person.trainerType = nil, 0
    end
  end
  Space.objectVisible = function() return true end
  require("src.core.game3.objects").update = function() end
  require("src.ui.game3.map_name_popup").show = function() end
  require("src.ui.game3.map_preview_screen").show = function() return false end
  local Player = require("src.core.game3.player")
  local Animation = require("src.core.game3.tileset_anim")
  local step = Animation.step
  Animation.step = function() end
  return Player, function()
    Animation.counter = 0
    for _ = 1, STEPS do step() end
  end
end

local function mapIds(maps)
  local index, count = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
  index, count = tonumber(index), tonumber(count)
  local only = os.getenv("ONLY")
  local all, mine = {}, {}
  for id in pairs(maps) do
    local kanto = id ~= PLAZA and (id:find("^FR_") or id:find("^SEVII_"))
    if kanto and (not only or (" " .. only .. " "):find(" " .. id .. " ", 1, true)) then all[#all + 1] = id end
  end
  table.sort(all)
  for i, id in ipairs(all) do
    if (i - 1) % count == index then mine[#mine + 1] = id end
  end
  return mine
end

local function sorted(rows)
  table.sort(rows)
  return table.concat(rows, "\n")
end

local function places(kind, rows)
  local out = {}
  for key, row in pairs(rows or {}) do
    local fields = {}
    for name, value in pairs(type(row) == "table" and row or { row }) do
      if type(value) ~= "table" then fields[#fields + 1] = name .. "=" .. tostring(value) end
    end
    table.sort(fields)
    out[#out + 1] = kind .. " " .. tostring(key) .. " " .. table.concat(fields, " ")
  end
  return sorted(out)
end

local function movement(person)
  local id = require("src.core.game3.movement_types").canon(GameVersion.get(), person.movementType)
  return id == SLOWER and WANDER or id
end

local function people(def)
  local Space = require("src.core.game3.scripting.space")
  local out = {}
  for _, person in ipairs(def.objects or {}) do
    local sprite = Space.resolveObjectGraphicsId(person)
    out[#out + 1] = ("person %s at %s,%s,%s sprite %s moves %s %s,%s"):format(person.localId, person.x, person.y,
      person.elevation, sprite and sprite - SPRITES,
      movement(person), person.rangeX, person.rangeY)
  end
  return sorted(out)
end

-- Every cell: its block, whether it can be walked, and what it does.
local function cells(def)
  local Collision = require("src.core.game3.collision")
  local out = {}
  for y = 0, def.height - 1 do
    local row = {}
    for x = 0, def.width - 1 do
      row[#row + 1] = ("%s:%s:%s:%s"):format(def.midLayout:midAt(x, y), Collision.behaviorOn(def, x, y),
        def.midLayout:collAt(x, y), def.midLayout:elevAt(x, y))
    end
    out[#out + 1] = "cells " .. y .. " " .. table.concat(row, " ")
  end
  return table.concat(out, "\n")
end

local function flat(value)
  if type(value) ~= "table" then return tostring(value) end
  local out = {}
  for key, child in pairs(value) do out[#out + 1] = tostring(key) .. "=" .. flat(child) end
  table.sort(out)
  return "{" .. table.concat(out, " ") .. "}"
end

-- The song by its name (Emerald's import calls FireRed's MUS_RG_), the wild
-- Pokemon and which floors they come out of.
local function wildAndMusic(id, def)
  local Encounters = require("src.core.game3.encounters")
  local constants = require("src.core.game3.constants").of(GameVersion.get())
  local song = constants:name("songs", def.music, "MUS_") or tostring(def.music)
  return ("music %s\nwild %s\nfloors %s"):format((song:gsub("^MUS_RG_", "MUS_")), flat(Encounters.tableFor(id)),
    flat((Encounters._encounterTypes or {})[def.pair]))
end

local FIELDS = { "width", "height", "kind", "environment", "pair", "regionMapSectionId", "showMapName", "floorNum",
  "weather", "mapType", "cave", "allowEscaping", "allowRunning", "bikingAllowed", "battleType", "borderWidth",
  "borderHeight" }

local function describe(id, def)
  local out = {}
  for _, name in ipairs(FIELDS) do
    local value = tostring(def[name])
    if name == "pair" then value = value:sub(#TAG + 1) end
    out[#out + 1] = name .. " " .. value
  end
  out[#out + 1] = places("warp", def.warps)
  out[#out + 1] = places("neighbor", def.connections)
  out[#out + 1] = people(def)
  out[#out + 1] = wildAndMusic(id, def)
  out[#out + 1] = cells(def)
  return table.concat(out, "\n") .. "\n"
end

-- Where to stand: the free cell nearest to the middle.
local function standing(def)
  local best, bx, by
  for y = 0, def.height - 1 do
    for x = 0, def.width - 1 do
      local far = math.abs(x - def.width / 2) + math.abs(y - def.height / 2)
      if def.midLayout:collAt(x, y) == 0 and (not best or far < best) then best, bx, by = far, x, y end
    end
  end
  return bx or 0, by or 0
end

local function save(path, text)
  local file = assert(io.open(path, "wb"))
  file:write(text)
  file:close()
end

local function openMap(game, Runtime, id, def)
  local Warp, Map = require("src.core.game3.warp"), require("src.core.game3.map")
  local x, y = standing(def)
  waitFor(function() return not Warp._busy end, 900)
  Warp.request(Runtime._mod, game, id, x, y, "down")
  U.wait(20)
  return waitFor(function() return not Warp._busy and Map.current == id end, 900)
end

local function faceDown()
  for _, person in ipairs(require("src.core.game3.objects").forDraw()) do person.facing = "down" end
end

local function run(game)
  local Runtime = newGame(game)
  local Player, animate = holdStill()
  local maps = game.data.maps
  local ids = mapIds(maps)
  for _, id in ipairs(ids) do
    local described = describe(id, maps[id])
    maps[id].weather = 0
    if openMap(game, Runtime, id, maps[id]) then
      U.wait(30)
      Player.visible = false
      faceDown()
      animate()
      U.wait(2)
      save(OUT .. "/" .. id .. ".txt", described)
      U.still(game, OUT .. "/" .. id .. ".png")
    else
      log("NOT OPENED", id)
    end
  end
  log("done", #ids)
end

return function(game)
  local ok, why = xpcall(function() run(game) end, debug.traceback)
  if not ok then log("ERROR", why) end
  os.exit(ok and 0 or 1)
end
