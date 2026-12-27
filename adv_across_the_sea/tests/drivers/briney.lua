-- MR. BRINEY's trips, with the ferry of the regions where the first trip left
-- it: neither his boat nor the player goes through it.  Every trip of his is
-- sailed by the game's own script.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check = Kit.M, Kit.check

local HOENN = 2 -- its row in Shores.lua
local SPEED = 20 -- frames from one A to the next
local LONGEST = 4 -- cells between two looks
local SHOT_EVERY = tonumber(os.getenv("SHOT_EVERY") or "") -- frames of the trip, to look at it

-- `from` is where the player boards; `shown` are the flags that hide him and his
-- boat there.
local DEWFORD = { "FLAG_HIDE_MR_BRINEY_DEWFORD_TOWN", "FLAG_HIDE_MR_BRINEY_BOAT_DEWFORD_TOWN" }
local BEACH = { "FLAG_HIDE_ROUTE_109_MR_BRINEY", "FLAG_HIDE_ROUTE_109_MR_BRINEY_BOAT" }
local TRIPS = {
  { name = "from ROUTE 104 to DEWFORD TOWN", script = "Route104_MrBrineysHouse_EventScript_SailToDewford",
    from = { "EM_ROUTE104", 16, 57 }, to = "EM_DEWFORD_TOWN", shown = {} },
  { name = "from DEWFORD TOWN to ROUTE 104", script = "DewfordTown_EventScript_SailToPetalburg",
    from = { "EM_DEWFORD_TOWN", 11, 9, "right" }, to = "EM_ROUTE104_MR_BRINEYS_HOUSE", shown = DEWFORD },
  { name = "from DEWFORD TOWN to ROUTE 109", script = "DewfordTown_EventScript_SailToSlateport",
    from = { "EM_DEWFORD_TOWN", 11, 9, "right" }, to = "EM_ROUTE109", shown = DEWFORD },
  { name = "from ROUTE 109 to DEWFORD TOWN", script = "Route109_EventScript_SailToDewford",
    from = { "EM_ROUTE109", 21, 23, "down" }, to = "EM_DEWFORD_TOWN", shown = BEACH },
}
local FACING = { down = 1, up = 2, left = 3, right = 4 }

local Shores, Hull

local function setup()
  Shores = require("mods.adv_across_the_sea.src.Shores")
  Hull = require("mods.adv_across_the_sea.src.FerryHull")
  Kit.setFlag(Shores[HOENN].own.noBoat, false)
end

-- Is this cell of the map in the ferry of its pier or of its landing?
local function isInFerry(map, x, y)
  for _, shore in ipairs(Shores) do
    for _, place in ipairs({ shore.harbour, shore.landing }) do
      if place.map == map and Hull.covers(place.boat, x, y) then return true end
      local over = place.boat.over
      if over and over.map == map and M.Objects.blocks(x, y) and Hull.covers(
        { x = over.x, y = over.y, facing = place.boat.facing, isMoored = true }, x, y) then return true end
    end
  end
  return false
end

-- The cells from a look to the next, for he sails up to three between two; a
-- longer way is a warp.
local function between(last, now)
  local far = math.max(math.abs(now.x - last.x), math.abs(now.y - last.y))
  if last.map ~= now.map or far > LONGEST then return { now } end
  local cells = {}
  for i = 1, math.max(far, 1) do
    local part = far == 0 and 0 or i / far
    cells[i] = { map = now.map, x = math.floor(last.x + (now.x - last.x) * part + 0.5),
      y = math.floor(last.y + (now.y - last.y) * part + 0.5) }
  end
  return cells
end

local function here() return { map = M.Map.current, x = M.Player.cellX, y = M.Player.cellY } end

-- Sails until the script ends; the first cell of the ferry it went through.
local function sail(name)
  local last, through = here(), nil
  for frame = 1, 12000 do
    if frame > SPEED * 3 and not Kit.busy() then break end
    if frame % SPEED == 0 then Kit.U.hold(Kit.game, "a", 1) else coroutine.yield() end
    local now = here()
    for _, cell in ipairs(between(last, now)) do
      if isInFerry(cell.map, cell.x, cell.y) then through = through or ("%s %d,%d"):format(cell.map, cell.x, cell.y) end
    end
    last = now
    if SHOT_EVERY and frame % SHOT_EVERY == 0 then Kit.shot(("%s-%05d"):format(name:gsub("%W+", "-"), frame)) end
  end
  return through
end

local function trip(row)
  return function()
    local constants = require("src.core.game3.constants").of("emerald")
    for _, name in ipairs(row.shown) do Kit.setFlag(constants:flag(name), false) end
    Kit.go(unpack(row.from))
    M.Space.startScript(M.Space.scriptKey(row.script), 2, FACING[row.from[4] or "down"])
    local through = sail(row.name)
    Kit.equal(M.Map.current, row.to, row.name)
    check(not through, "his boat keeps clear of the ferry" .. (through and ": " .. through or ""))
  end
end

local parts = { setup }
for _, row in ipairs(TRIPS) do parts[#parts + 1] = trip(row) end
return Kit.run("briney", parts)
