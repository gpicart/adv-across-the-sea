-- The whole adventure as one list of stops: a region's opening and story, the
-- boat, the other region's story, and the mapmaker's last battle.  Between
-- them the bot's own lists are played as they are.
local S = require("tools.journey.helper")
local EnginePart = require("tools.story.engine_part")
local Crossing = require("tools.journey.crossing")
local Hoenn = require("tools.story.emerald")
local Kanto = require("tools.story.kanto.story")("firered")
local Johto = require("tools.journey.johto.story")
local STORIES = { hoenn = Hoenn, kanto = Kanto, johto = Johto }

-- What the bot's lists begin with and an opening has already been through.
local PLAYED = {
  hoenn = { start = true, route103 = true, pokedex = true },
  kanto = { start = true, parcel = true, pokedex = true },
  johto = {},
}

local function menuRows() return require("src.ui.game3.party_menu").ACTIONS end

-- A region's parts, its stops called "<region>.<stop>".
local function partsOf(region, story)
  local out = {}
  for i, part in ipairs(story.parts) do
    local stops = {}
    for _, stop in ipairs(part.stops or EnginePart.stops(part.file, menuRows)) do
      local isPlayed = stop.id == "start" or i == 1 and PLAYED[region][stop.id]
      if not isPlayed then stops[#stops + 1] = { id = region .. "." .. stop.id, run = stop.run } end
    end
    out[i] = setmetatable({ stops = stops }, { __index = part })
  end
  return out
end

-- By badges, the region the player is in's own.  In the second region the
-- mods' shops count the first one's badges too: they are open from the start,
-- and the bot would look for them closed.
local OPEN = 3
local function placesOf(kind, second)
  return setmetatable({}, { __index = function(_, badges)
    local region = S.region()
    if region == second and badges < OPEN then return nil end
    return STORIES[region][kind][badges]
  end })
end

-- The stops between: no team of their own, the last part's goes on.
local function between(list)
  local last = list[#list]
  return function(stops)
    for _, stop in ipairs(stops) do last.stops[#last.stops + 1] = stop end
  end
end

-- RAIKOU and ENTEI go somewhere else when a save is opened, as any roamer:
-- where they were is not looked for.
local function forgetRoamers()
  local Reopen = require("tools.story.reopen")
  local snapshot = Reopen.snapshot
  function Reopen.snapshot(...)
    local out = {}
    for _, line in ipairs(snapshot(...)) do
      if not line:find("/roamingPack/%d+/map = ") then out[#out + 1] = line end
    end
    return out
  end
end

-- Johto by itself: its story from NEW GAME on.
local function johto()
  forgetRoamers()
  return {
    version = "emerald", helper = "tools.journey.helper", opening = Crossing.opening("johto"), unsaved = {},
    marts = Johto.marts, tutors = Johto.tutors, parts = partsOf("johto", Johto),
  }
end

return function(first)
  if first == "johto" then return johto() end
  local second = assert(({ hoenn = "kanto", kanto = "hoenn" })[first], "JOURNEY is hoenn, kanto or johto")
  local lists = { hoenn = partsOf("hoenn", Hoenn), kanto = partsOf("kanto", Kanto) }
  between(lists[first])(Crossing.away(first))
  between(lists[second])(Crossing.last(second))
  local parts = {}
  for _, region in ipairs({ first, second }) do
    for _, part in ipairs(lists[region]) do parts[#parts + 1] = part end
  end
  return {
    version = "emerald",
    helper = "tools.journey.helper",
    opening = Crossing.opening(first),
    unsaved = { ["hoenn.hall_of_fame"] = true, ["kanto.hall_of_fame"] = true },
    marts = placesOf("marts", second),
    tutors = placesOf("tutors", second),
    parts = parts,
  }
end
