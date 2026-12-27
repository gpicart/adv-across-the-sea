-- MAP of the POKéPAD flies: while the player could use FLY where they stand,
-- it opens as FLY's own map, and B goes back to the POKéPAD.
local MapFlight = {}
MapFlight.__index = MapFlight

function MapFlight.new(engine) return setmetatable({ engine = engine }, MapFlight) end

-- Who would fly from here, or nil.
function MapFlight:user(session)
  local engine = self.engine
  local moves, map = engine.FieldMoves, engine.Map.currentDef()
  local mon = moves.partyMoveUser(session.party, "FLY")
  if not mon then return nil end
  local answer = moves.fromMenu("FLY", { party = session.party, mon = mon, session = session,
    store = engine.Space.store, mapType = map and map.mapType })
  return answer and answer.ok and answer.action == "fly" and mon or nil
end

-- `menu`: START's, which stays open behind the map.
function MapFlight:open(menu, session)
  local engine, mon = self.engine, self:user(session)
  local function onClose() engine.Fade.clear() end
  if not mon then return engine.TownMap.show({ session = session, onClose = onClose }) end
  local state = engine.MapScreen.show({ session = session, mode = "fly",
    onPick = function(place, info)
      info.dest = engine.MapScreen.flyWarpDestination(session, place, info.posWithinMapSec)
      menu.close(true)
      engine.Field.flyTo(place, mon, info)
    end,
    onClose = function(isFlying) if not isFlying then onClose() end end,
  })
  state.title = "MAP"
end

return MapFlight
