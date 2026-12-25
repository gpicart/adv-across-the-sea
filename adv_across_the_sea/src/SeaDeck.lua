-- The deck of a ship in the middle of the sea: the S.S. ANNE's, from the
-- region's own maps, without the pier beside it nor the people on it.  Nobody
-- walks here: a scene begins as the player arrives and ends when they leave.
local SeaDeck = { MAP = "FR_SEA_DECK" }

local MODEL = "FR_SSANNE_DECK"
local SEA, RAIL = 0x12B, 0x35C
-- Where the pier is drawn.
local PIER = { left = 11, right = 16, rail = 4 }
local SOLID = 0xFF

local function cells(layout)
  local out = {}
  for i, cell in ipairs(layout.cells) do out[i] = cell end
  for y = 0, PIER.rail do
    for x = PIER.left, PIER.right do
      out[y * layout.width + x + 1] = { mid = y == PIER.rail and RAIL or SEA, coll = SOLID, elev = 0 }
    end
  end
  return out
end

-- Adds it to the game's `maps`; `events` are its people and its scene.
function SeaDeck.install(engine, maps, bundle, events)
  local model, deck = assert(maps[MODEL], MODEL), {}
  for key, value in pairs(model) do deck[key] = value end
  local layout = model.midLayout
  local decoded = {}
  for key, value in pairs(layout) do decoded[key] = value end
  decoded.cells = cells(layout)
  deck.midLayout = engine.LayoutNative.fromDecoded(decoded, SeaDeck.MAP, deck.pair)
  deck.warps, deck.showMapName = {}, 0
  maps[SeaDeck.MAP], bundle.events[SeaDeck.MAP] = deck, events
  engine.Space.attachEventsToMaps({ [SeaDeck.MAP] = deck }, bundle)
end

return SeaDeck
