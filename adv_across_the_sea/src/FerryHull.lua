-- The ferry is larger than the cell that a person of a map has: nobody surfs
-- through it.
local FerryHull = {}

-- The cells of the ship, from the boat's own at { 0, 0 }: moored along a pier
-- it is four cells long; seen from its bow (FerryPicture.lua), two wide.
local ALONG = { left = -1, right = 2, top = -1, bottom = 0 }
local AHEAD = { left = 0, right = 1, top = -2, bottom = 1 }
local MOORED = { left = 2, right = 3, top = -2, bottom = 1 } -- its cell is on the pier

function FerryHull.covers(boat, x, y)
  local hull = boat.isMoored and MOORED or boat.facing == "down" and AHEAD or ALONG
  x, y = x - boat.x, y - boat.y
  return x >= hull.left and x <= hull.right and y >= hull.top and y <= hull.bottom
end

-- The boats' places, by the map they are on.
local function boatsOf(shores)
  local out = {}
  for _, shore in ipairs(shores) do
    out[shore.harbour.map], out[shore.landing.map] = shore.harbour.boat, shore.landing.boat
  end
  return out
end

-- The ships at the piers that lie on the water of the next map, by that one.
local function shipsOver(shores)
  local out = {}
  for _, shore in ipairs(shores) do
    local boat = shore.harbour.boat
    if boat.over then
      out[boat.over.map] = { x = boat.over.x, y = boat.over.y, facing = boat.facing, isMoored = boat.isMoored }
    end
  end
  return out
end

-- `engine` has Objects, who is on the map; Ghosts, who is seen on the one it
-- goes on to; and Map.  `localId` is the boat's number among the people of any
-- map.
function FerryHull.install(engine, shores, localId)
  local objects, ghosts, boats = engine.Objects, engine.Ghosts, boatsOf(shores)
  local blocks, blocksOn, over = objects.blocks, ghosts.blocksOn, shipsOver(shores)
  -- The boat of a pier is always there.
  local function isUnder(map, x, y) return over[map] ~= nil and FerryHull.covers(over[map], x, y) end
  function objects.blocks(x, y, ...)
    if blocks(x, y, ...) or isUnder(engine.Map.current, x, y) then return true end
    local boat = boats[engine.Map.current]
    local seen = boat and objects._byId[localId]
    return seen ~= nil and seen.visible and not seen.hidden and FerryHull.covers(boat, x, y) or false
  end
  -- Where the boat is, its own cell is taken already.
  function ghosts.blocksOn(map, def, x, y)
    if blocksOn(map, def, x, y) or isUnder(map, x, y) then return true end
    local boat = boats[map]
    return boat ~= nil and FerryHull.covers(boat, x, y) and blocksOn(map, def, boat.x, boat.y) or false
  end
end

return FerryHull
