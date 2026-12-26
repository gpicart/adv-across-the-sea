-- The places where START has a short list of its own: what the POKéPAD says of
-- each one, and how its rows look.  Pure Lua.
--
-- By the engine's name for the list: `name`, on the top bar; `picture`, the
-- postcard (src/PadPictures.lua); `line`, under it, or facts(own), pairs of
-- words; `hints`, what the bottom line says of a row, where the tiles' own
-- words do not do.
local PadTiles = require((...):gsub("[^.]+$", "") .. "PadTiles")

local PadPlaces = {}

PadPlaces.ROWS = 7 -- how many fit

local PEAK = 7 -- the floors under the top of the Battle Pyramid

PadPlaces.KINDS = {
  safari = { name = "SAFARI ZONE", picture = "safari", hints = { retire = "Leave the SAFARI ZONE." },
    facts = function(own)
      return { { "BALLS", ("%d/%d"):format(own.balls, own.mostBalls) },
        { "STEPS", ("%d/%d"):format(own.steps, own.mostSteps) } }
    end },
  pyramid = { name = "BATTLE PYRAMID", picture = "pyramid", hints = { pyramid_bag = "What you found on the way." },
    facts = function(own)
      return { own.floor < PEAK and { "FLOOR", tostring(own.floor + 1) } or { "THE PEAK" } }
    end },
  pike = { name = "BATTLE PIKE", picture = "pike", line = "PICK A PATH" },
  multi_partner = { name = "BATTLE TOWER", picture = "tower", line = "PICK A PARTNER" },
  link = { name = "LINK ROOM", picture = "link", line = "LINKED" },
  union = { name = "UNION ROOM", picture = "link", line = "LINKED" },
}

-- Rows that are not among the tiles.
local OTHERS = {
  retire = { name = "RETIRE", color = "c4b8e0", hint = "Leave this place." },
  retire_frontier = { name = "RETIRE", color = "c4b8e0", hint = "Give up the climb." },
  rest_frontier = { name = "REST", color = "c4b4f0", hint = "Save and go on later." },
}
local SAME = { pyramid_bag = "bag", trainer_link = "trainer" }

local function tileOf(id)
  if OTHERS[id] then return OTHERS[id] end
  if PadTiles.OTHERS[id] then return PadTiles.OTHERS[id] end
  for _, tile in ipairs(PadTiles.PLACES) do
    for _, row in ipairs(tile.rows) do
      if row == (SAME[id] or id) then return tile end
    end
  end
end

-- What the list says, from START's own rows.
function PadPlaces.rows(kind, entries)
  local out, hints = {}, PadPlaces.KINDS[kind].hints or {}
  for index, entry in ipairs(entries) do
    local tile = tileOf(entry.id)
    out[index] = {
      name = tile and tile.name or entry.label, color = tile and tile.color or PadTiles.PLAIN.color,
      hint = hints[entry.id] or tile and tile.hint or PadTiles.PLAIN.hint,
    }
  end
  return out
end

function PadPlaces.facts(kind, own)
  local place = PadPlaces.KINDS[kind]
  return place.facts and place.facts(own) or { { place.line } }
end

-- How many rows are above the first one that is seen: the chosen one is in
-- the middle when there are more than fit.
function PadPlaces.above(chosen, count)
  local middle = chosen - math.ceil(PadPlaces.ROWS / 2)
  return math.max(0, math.min(middle, count - PadPlaces.ROWS))
end

return PadPlaces
