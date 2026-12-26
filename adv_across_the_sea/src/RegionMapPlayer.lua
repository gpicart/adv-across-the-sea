-- Where the player is on their region's map, as the region's own game counts
-- it: a cave or a house is where its door is.
local AsGame = require((...):gsub("[^.]+$", "") .. "AsGame")

local RegionMapPlayer = {}

local ELSEWHERE = 196 -- the place of a map that is wherever the player came from
local CAVE = 4 -- the kind of map where Emerald makes the player's face blink

-- What the engine's code asks of the session.  A way out to another region
-- tells nothing here.
local function situation(engine, owns)
  local session, maps = engine.Runtime.getSession(), engine.Field._game.data.maps
  local function ours(warp) return warp and owns(warp.map) and warp or nil end
  return {
    map = engine.Map.current, x = engine.Player.cellX, y = engine.Player.cellY,
    escapeWarp = ours(session.escapeWarp), dynamicWarp = ours(session.dynamicWarp),
    def = function(id) return assert(maps[id], id) end,
  }
end

local function section(at)
  local sec = at.def(at.map).regionMapSectionId
  local from = at.dynamicWarp or at.escapeWarp
  if sec == ELSEWHERE and from then sec = at.def(from.map).regionMapSectionId end
  return sec
end

-- For a map that its game does not have, such as the station in Saffron City.
local function firstSquare(layout, sec)
  for y, line in pairs(layout and layout.map or {}) do
    for x, id in pairs(line) do
      if id == sec then return x, y end
    end
  end
end

-- `row` is main.lua's; `maps` are its pages (RegionMapPages).  Returns the
-- page's number, the square's column and row in the region's grid (nil when
-- its game could not tell either) and whether it is in a cave.
function RegionMapPlayer.find(engine, row, maps)
  local at, position = situation(engine, row.owns), engine.MapPosition
  local found = AsGame.run(engine, row.import.game, function()
    local sec = section(at)
    local page = sec == ELSEWHERE and 0 or position.regionFor(sec, maps.layouts)
    local known, x, y = pcall(position.playerCell, at, maps.geometry)
    if not known then x, y = firstSquare(maps.layouts[page], sec) end
    return { page = page + 1, x = x, y = y }
  end)
  return found.page, found.x, found.y, at.def(at.map).mapType == CAVE
end

return RegionMapPlayer
