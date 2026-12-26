-- The insides that are the same in every town: the POKéMON CENTER and the
-- MART, which are those of the region across the sea with other people in
-- them (src/OwnMaps.lua, `like`).
local TownInsides = {}

local INSIDE = 8
local NURSE_ONLY = 1

-- The mat of a building like these is three cells wide, and leads out by any.
local function mat(x, y, town, at)
  local out = {}
  for i, column in ipairs({ x, x - 1, x + 1 }) do
    out[i] = { column, y, "down", to = town, at = at, aside = i > 1 }
  end
  return out
end

-- `at`: which of the town's doors leads here; `heal`: its number among the
-- region's, which is never moved.
function TownInsides.center(id, town, at, heal, people)
  local all = { { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 2, 6, "right", name = "upstairs", talk = {
    { "say", "Upstairs you'll be able to link up\nwith friends far away.\\p"
      .. "The cable hasn't reached JOHTO yet.\nPlease come back another day!" },
  } } }
  for _, row in ipairs(people) do all[#all + 1] = row end
  return { id = id, mapType = INSIDE, like = "FR_VIRIDIAN_CITY_POKEMON_CENTER_1F", keep = NURSE_ONLY, heal = heal,
    doors = mat(7, 8, town, at), people = all, signs = {} }
end

-- `clerk`: what the one behind the counter does.
function TownInsides.mart(id, town, at, clerk, people)
  local all = { { "OBJ_EVENT_GFX_CLERK", 2, 3, "right", talk = clerk } }
  for _, row in ipairs(people) do all[#all + 1] = row end
  return { id = id, mapType = INSIDE, like = "FR_VIRIDIAN_CITY_MART", doors = mat(4, 7, town, at), people = all,
    signs = {} }
end

return TownInsides
