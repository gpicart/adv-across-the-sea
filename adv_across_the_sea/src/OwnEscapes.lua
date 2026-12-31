-- Where in Johto an ESCAPE ROPE and DIG take the player out: its caves and
-- the insides that Crystal counts as one, the same as there.
local OwnEscapes = {}

-- By the place's name after JO_, how it begins.
local PLACES = { "BURNED_TOWER_", "DARK_CAVE_", "DRAGONS_DEN_", "GOLDENROD_CELLAR", "GOLDENROD_SWITCH_ROOM",
  "GOLDENROD_UNDERGROUND", "GOLDENROD_WAREHOUSE", "ICE_PATH_", "ILEX_FOREST", "LIGHTHOUSE_", "MT_MORTAR_",
  "MT_SILVER_1F", "MT_SILVER_2F", "MT_SILVER_ROOMS", "MT_SILVER_TOP", "ROCKET_HIDEOUT_", "RUINS_AERODACTYL",
  "RUINS_HO_OH", "RUINS_INNER_CHAMBER", "RUINS_KABUTO", "RUINS_OMANYTE", "SLOWPOKE_WELL_", "SPROUT_TOWER_",
  "TIN_TOWER_", "TOHJO_FALLS", "UNION_CAVE_", "VICTORY_ROAD", "WHIRL_ISLAND_" }
local ROOF = "JO_TIN_TOWER_ROOF" -- it is in the open
local FOREST = "JO_ILEX_FOREST" -- an escape from it can't lead to it

function OwnEscapes.isAllowed(id)
  local name = id ~= ROOF and id:match("^JO_(.+)$")
  for _, start in ipairs(name and PLACES or {}) do
    if name:sub(1, #start) == start then return true end
  end
  return false
end

-- The engine asks DIG for a map of the kind of the caves.
local function wrapDig(moves, map)
  local own = moves.isDungeon
  function moves.isDungeon(...) return own(...) or OwnEscapes.isAllowed(map() or "") end
end

-- Where one stands before each kind of way (src/Doorways.lua).
local BEFORE = { door = { 0, 1 }, opening = { 0, 1 }, up = { 0, 1 }, down = { 0, -1 }, left = { 1, 0 },
  right = { -1, 0 } }

-- The engine leaves the player a cell under the way by which they went in,
-- which is only right for a door that is seen from the front.
local function before(place, from)
  for _, door in ipairs(place and place.doors or {}) do
    local to = BEFORE[door[3]]
    if to and door[1] == from.x and door[2] == from.y - 1 then
      return { map = from.map, warpId = from.warpId, x = door[1] + to[1], y = door[2] + to[2] }
    end
  end
  return from
end

-- The engine keeps where the player went in from the open, and for it the
-- forest is that too.  `places`: the region's, by id; `session()`: the game's.
-- What is called for each map that is entered.
function OwnEscapes.keeper(places, session)
  local last
  return function()
    local now = session()
    local from = now and now.escapeWarp
    if not from or from == last then return end
    if from.map ~= FOREST then last = before(places[from.map], from) end
    now.escapeWarp = last
  end
end

function OwnEscapes.install(region, engine, events)
  local places = {}
  for _, place in ipairs(region.places) do places[place.id] = place end
  wrapDig(engine.FieldMoves, function() return engine.Map.current end)
  local keep = OwnEscapes.keeper(places, engine.Runtime.getSession)
  for _, event in ipairs({ "save.loaded", "map.entered" }) do events:on(event, keep) end
end

return OwnEscapes
