-- The mapmaker starts with his weather.  The games' own AI hardly ever calls
-- for rain, sun or sand, and his party is made for it.
local MapmakerWeather = { ID = "across_the_sea_weather" }

local MOVES = { "MOVE_RAIN_DANCE", "MOVE_SUNNY_DAY", "MOVE_SANDSTORM" }
local AHEAD = 3 -- of the 100 that a move starts with; one that defeats gets 4 or more

-- What the engine asks of a layer of the AI: a move's new score.  He calls
-- once, for the weather of the moment to pass before he does it again, and
-- not when he is about to fall.  To defeat somebody at once is still better.
function MapmakerWeather.layer(moves)
  local calls = {}
  for _, name in ipairs(MOVES) do calls[assert(moves[name], name)] = true end
  return { kind = "layer", score = function(view, move, score)
    if not calls[move.num] then return score end
    local mon = view.user.mon
    if view.battle.weather or mon.hp * 2 < mon.maxHp then return 0 end
    return score + AHEAD
  end }
end

return MapmakerWeather
