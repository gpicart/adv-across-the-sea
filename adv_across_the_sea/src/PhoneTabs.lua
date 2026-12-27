-- The contacts of a region in the PHONE's three tabs: the people of the
-- story, those who want a battle today, and the trainers by the road they are
-- on.  Pure Lua.
local PhoneTabs = {}

PhoneTabs.ORDER = { "people", "battle", "roads" }

-- Who waits for a battle goes before who will ask for one when called.
local WANTS = { ready = 1, ask = 2 }

local function noteOf(road)
  if road.wanting == 1 then return "1 wants to battle" end
  if road.wanting > 0 then return road.wanting .. " want to battle" end
  return #road.contacts == 1 and "1 TRAINER" or #road.contacts .. " TRAINERS"
end

local function newRoad(name)
  local road = { id = name, name = name, contacts = {}, wanting = 0, spots = {} }
  road.picture = { spots = road.spots }
  return road
end

local function addTo(road, contact)
  road.contacts[#road.contacts + 1] = contact
  road.spots[#road.spots + 1] = contact.spot
  local rank = WANTS[contact.mark]
  if not rank then return end
  road.wanting = road.wanting + 1
  if not road.mark or rank < WANTS[road.mark] then road.mark = contact.mark end
end

-- Roads in the order they come: { id, name, contacts, mark (the most urgent
-- of theirs), note, picture }.
local function roadsOf(contacts)
  local roads, byName = {}, {}
  for _, contact in ipairs(contacts) do
    local name = contact.road
    if name then
      if not byName[name] then
        byName[name] = newRoad(name)
        roads[#roads + 1] = byName[name]
      end
      addTo(byName[name], contact)
    end
  end
  for _, road in ipairs(roads) do road.note = noteOf(road) end
  return roads
end

local function withMark(contacts, mark, out)
  for _, contact in ipairs(contacts) do
    if contact.mark == mark then out[#out + 1] = contact end
  end
  return out
end

-- { people, battle, roads }, lists.  A contact with no `road` is of the story.
function PhoneTabs.of(contacts)
  local people = {}
  for _, contact in ipairs(contacts) do
    if not contact.road then people[#people + 1] = contact end
  end
  local battle = withMark(contacts, "ask", withMark(contacts, "ready", {}))
  return { people = people, battle = battle, roads = roadsOf(contacts) }
end

return PhoneTabs
