-- What the sign that comes down says of a map read from no game, such as
-- Johto's, which are not on Emerald's list of places.  Pure Lua.
local OwnPlaces = {}

local INSIDE = 8 -- constants/map_types.h

-- By how the map's letters begin, those that are not said as they are written.
local SAID = {
  { "WHIRL_ISLAND", "WHIRL ISLANDS" }, { "MT_MORTAR", "MT. MORTAR" }, { "DRAGONS_DEN", "DRAGON'S DEN" },
  { "MT_SILVER", "MT. SILVER" },
  { "DARK_CAVE", "DARK CAVE" }, { "NATIONAL_PARK", "NATIONAL PARK" }, { "LEAGUE_PLATEAU", "INDIGO PLATEAU" },
}

-- Insides with a name of their own, as the towers and hideouts of the games.
local LANDMARKS = {
  { "SPROUT_TOWER", "SPROUT TOWER" }, { "TIN_TOWER", "TIN TOWER" }, { "BURNED_TOWER", "BURNED TOWER" },
  { "RADIO_TOWER", "RADIO TOWER" }, { "LIGHTHOUSE", "LIGHTHOUSE" }, { "ROCKET_HIDEOUT", "ROCKET HIDEOUT" },
  { "GOLDENROD_UNDERGROUND", "UNDERGROUND" }, { "DANCE_THEATER", "DANCE THEATER" },
}

local function among(names, letters)
  for _, row in ipairs(names) do
    if letters:sub(1, #row[1]) == row[1] then return row[2] end
  end
end

-- "JO_UNION_CAVE_B1F" is UNION CAVE.  A house, a shop or a gate has none.
function OwnPlaces.signOf(place)
  if place.unnamed then return end -- a corner of another place
  local letters = place.id:gsub("^%u%u_", "")
  if place.mapType == INSIDE then return among(LANDMARKS, letters) end
  return among(LANDMARKS, letters) or among(SAID, letters) or (letters:gsub("_B?%d+F.*$", ""):gsub("_", " "))
end

return OwnPlaces
