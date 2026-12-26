-- Those of a story written here who are on maps of the region across the sea:
-- its `visits`, each { id = <map>, people, signs, instead }.  The first two are
-- as in src/OwnEvents.lua, after the map's own; `instead` has what some of the
-- map's people do from now on, by their number, and the step `theirs` is what
-- they did before.
local OwnEvents = require((...):gsub("[^.]+$", "") .. "OwnEvents")

local OwnVisits = {}

local function join(into, more, first)
  for i = first, #more do into[#into + 1] = more[i] end
end

-- `events` are the game's by map, and `writer` and `sprite` as in
-- src/OwnEvents.lua.
function OwnVisits.add(region, events, writer, sprite)
  for _, visit in ipairs(region.visits or {}) do
    local there = assert(events[visit.id], visit.id)
    local out = OwnEvents.of(region, visit, writer, sprite, there.objects)
    for number, steps in pairs(visit.instead or {}) do
      out.objects[number].scriptKey =
        writer:talk(("%s:%s:instead%d"):format(region.id, visit.id, number), {}, steps)
    end
    join(there.objects, out.objects, #there.objects + 1)
    join(there.bgEvents, out.bgEvents, 1)
  end
end

return OwnVisits
