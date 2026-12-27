-- The odd signals of Johto's RADIO, which cover every station where they are
-- heard: TEAM ROCKET's, round MAHOGANY TOWN, until nobody is left in the
-- hideout; and the one of the RUINS OF ALPH, which the UNOWN answer.

local RadioSignals = {}

local NAME = "?????"
local ROCKETS, RUINS = { "JO_MAHOGANY_", "JO_ROUTE_43", "JO_LAKE_", "JO_ROCKET_HIDEOUT_" }, "JO_RUINS_"
local SHOP, QUESTION_MARK = "JO_MAHOGANY_SHOP", 439 -- the UNOWN that is one, among the pictures

RadioSignals.UNOWN = "unown"

local function isIn(map, prefix) return map:sub(1, #prefix) == prefix end

-- `own`: map(), the id of the player's.
local function rockets(own)
  local function round()
    local map = own.map()
    local near = isIn(map, SHOP) and "It comes from under the floor!"
      or isIn(map, "JO_MAHOGANY_") and "It's very strong in this town."
      or isIn(map, "JO_ROCKET_") and "It comes from a machine down here!"
      or "It's stronger to the south."
    return { "Bzzz… Kreee… Bzzz…", "Nobody speaks. It's the same noise, over and over.",
      "Your POKéMON can't keep still in their BALLS.", near }
  end
  return { name = NAME, host = "On every station", round = round, picture = function() end }
end

-- Crystal has a song for it.
local function ruins(songs, crystal)
  local id = crystal and crystal.RuinsOfAlphRadio or assert(songs.MUS_SEALED_CHAMBER)
  local song = { { id = id, name = "It's not a voice…" } }
  return { name = NAME, host = "On every station", note = "Somebody answers it.", calls = RadioSignals.UNOWN,
    songs = function() return song end, picture = function() return { mon = QUESTION_MARK } end }
end

-- What is heard on every station of the map, or nil.  `own`: map(), songs,
-- the engine's numbers by name, crystal, src/GscMusic.lua's or nil, and
-- isHideoutEmpty().
function RadioSignals.new(own)
  local ofRockets, ofRuins = rockets(own), ruins(own.songs, own.crystal)
  return function()
    local map = own.map() or ""
    if isIn(map, RUINS) then return ofRuins end
    if own.isHideoutEmpty() then return end
    for _, prefix in ipairs(ROCKETS) do
      if isIn(map, prefix) then return ofRockets end
    end
  end
end

return RadioSignals
