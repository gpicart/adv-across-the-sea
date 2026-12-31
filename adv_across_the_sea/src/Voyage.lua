-- The boat between two regions (Shores.lua): where it takes the player, and
-- the crossing.
local folder = (...):gsub("[^.]+$", "")
local Arrival = require(folder .. "Arrival")

local Voyage = {}
Voyage.__index = Voyage

local BADGES = 8
Voyage.BADGES_TO_SAIL = 3
local GIRL = 1
local WON = "FLAG_SYS_GAME_CLEAR"
-- Two places of FireRed's ferry, by the way it goes between them.
local FERRY = { east = { 8, 0 }, west = { 0, 8 } }

-- The same for a region that is read from no game: `story` is its
-- src/OwnStory.lua.
function Voyage.ownIds(story)
  local region = story.region
  return {
    flag = function(name) return assert(story.flags[name], name) end,
    var = function(name) return assert(story.vars[name], name) end,
    sprite = function(name) return (story:sprite(name)) end,
    heal = function(placeId)
      for _, place in ipairs(region.places) do
        if place.id == placeId then return region.heals + assert(place.heal, placeId) end
      end
      error("no such place: " .. placeId)
    end,
  }
end

-- A region's names as the numbers Emerald knows them by.  `row` is main.lua's
-- for the region; without one the names are Emerald's own.
function Voyage.ids(numbers, row)
  local names = row and row.numbers.from or numbers.to
  local function finder(kind, move)
    return function(name)
      local id = assert(names[kind].byName[name], name)
      if not row then return id end
      return row.numbers[move](row.numbers, id)
    end
  end
  return {
    flag = finder("flags", "flag"), var = finder("vars", "var"), heal = finder("heal_locations", "heal"),
    sprite = function(name)
      return assert(names.event_objects.byName[name], name) + (row and row.region.sprites or 0)
    end,
  }
end

-- `rows` are main.lua's, one a region, those with a game first; `news()` is
-- SecondRegion.lua's.
function Voyage.new(engine, shores, rows, news)
  local self = setmetatable({ engine = engine, shores = shores, rows = rows, news = news, ids = {} }, Voyage)
  local numbers = rows[1].numbers
  self.host = Voyage.ids(numbers)
  for _, shore in ipairs(shores) do
    local row = self:rowOf(shore)
    self.ids[shore] = row and row.story and Voyage.ownIds(row.story) or Voyage.ids(numbers, row)
  end
  return self
end

function Voyage:rowOf(shore)
  for _, row in ipairs(self.rows) do
    if row.region.id == shore.region then return row end
  end
end

function Voyage:store()
  return self.engine.Space.store
end

function Voyage:badges(shore)
  local first, count = self.ids[shore].flag(shore.badges), 0
  for id = first, first + BADGES - 1 do
    if self:store().flags[id] then count = count + 1 end
  end
  return count
end

function Voyage:hasBegun(shore)
  return (self:store().vars[self.ids[shore].var(shore.begun.var)] or 0) >= shore.begun.from
end

-- The other ends of the crossing, in their order.
function Voyage:across(shore)
  local out = {}
  for _, other in ipairs(self.shores) do
    if other ~= shore then out[#out + 1] = other end
  end
  return out
end

-- The first trip takes three badges of the region it leaves.  Whoever has
-- sailed once can take the boat anywhere, from every pier and landing.
function Voyage:canSail(shore, place)
  return place == shore.landing or self:hasSailed() or self:badges(shore) >= Voyage.BADGES_TO_SAIL
end

-- Whether the player can get to a region's pier by land.
function Voyage:knowsPier(shore)
  return self:hasBegun(shore) and self:store().flags[self.ids[shore].flag(shore.harbour.known)] == true
end

function Voyage:destination(shore)
  local isPier = self:knowsPier(shore) or self:badges(shore) >= Voyage.BADGES_TO_SAIL
  return isPier and shore.harbour or shore.landing
end

-- Whether the boat left the landing for good: the pier takes the player, who
-- knows the way to it.
function Voyage:hasMoved(shore)
  return self:knowsPier(shore) and self:canSail(shore, shore.harbour)
end

-- The captain and the boat of a landing are not there any more.  It is asked
-- when a map is entered, so nobody sees them go, and nothing is written: who
-- has sailed (Voyage:hasSailed) is still known.
function Voyage:installMove(space)
  local isVisible, shoreOf = space.objectVisible, {}
  for _, shore in ipairs(self.shores) do shoreOf[shore.own.noBoat] = shore end
  function space.objectVisible(person, ...)
    local shore = person and shoreOf[tonumber(person.flag) or 0]
    if shore and self:store() and self:hasMoved(shore) then return false end
    return isVisible(person, ...)
  end
end

-- Nobody waits on a landing until the first trip there.
function Voyage:seed(store)
  for _, shore in ipairs(self.shores) do
    if not store.flags[shore.own.seeded] then
      for _, name in ipairs({ "seeded", "noBoat", "noProfessor" }) do store.flags[shore.own[name]] = true end
    end
  end
end

-- What an older version of the mod left wrong in a save (`mended` in
-- Shores.lua).
function Voyage:mend(store)
  for _, shore in ipairs(self.shores) do
    local ids = self.ids[shore]
    for _, row in ipairs(shore.mended or {}) do
      if (store.vars[ids.var(row.var)] or 0) >= row.from then store.flags[ids.flag(row.set)] = true end
    end
  end
end

function Voyage:installSeed(flags)
  local own = flags.loadInto
  function flags.loadInto(store, saved)
    local loaded = own(store, saved)
    self:seed(store)
    self:mend(store)
    return loaded
  end
end

-- The region's story starts here, with somebody to say so.
function Voyage:begin(shore)
  local store, ids = self:store(), self.ids[shore]
  local session = self.engine.Runtime.getSession()
  Arrival.apply(shore.after, ids, store, session.gender == GIRL)
  store.flags[shore.own.noBoat], store.flags[shore.own.noProfessor] = false, false
  store.vars[shore.own.welcome] = 1
  self.engine.HealLocations.applyToSession(session, ids.heal(shore.rest))
end

-- What the first POKéMON of a region, of `kind`, leaves on its professor's
-- table.
function Voyage:chosen(shore, kind)
  local taken = shore.taken and shore.taken[kind]
  if taken then self:store().flags[self.ids[shore].flag(taken)] = true end
end

-- To a cell of a map, `at` { x, y, facing }, when the boat arrives.
function Voyage:disembark(map, at)
  local engine = self.engine
  engine.Warp.scripted(engine.Runtime._mod, engine.Runtime._game, "seagallop", map, at.x, at.y, at.facing,
    function() engine.Player.facing = at.facing end)
end

function Voyage:land(shore)
  local place = self:destination(shore)
  if not self:hasBegun(shore) then self:begin(shore) end
  self:disembark(place.map, place.lands)
end

-- The crossing from a region to another, on a dark screen: `arrive` is what comes
-- next.  The next map ends the script that calls it.
function Voyage:cross(ctx, left, towards, arrive)
  local from, to = unpack(towards.east > left.east and FERRY.east or FERRY.west)
  self.engine.Natives.awaitState(ctx, function() return false end)
  self.engine.Seagallop.start(from, to, arrive)
end

function Voyage:sail(ctx, left, shore)
  self:cross(ctx, left, shore, function() self:land(shore) end)
end

-- Whether the story of a region began with the boat: it waits on the landing
-- since then.
function Voyage:hasLanded(shore)
  local flags = self:store().flags
  return flags[shore.own.seeded] == true and not flags[shore.own.noBoat]
end

-- The same by the region's id; `host` is Emerald's.
function Voyage:cameTo(regionId, host)
  for _, shore in ipairs(self.shores) do
    if (shore.region or host) == regionId then return self:hasLanded(shore) end
  end
  return false
end

-- Whether the boat has ever taken the player.
function Voyage:hasSailed()
  for _, shore in ipairs(self.shores) do
    if self:hasLanded(shore) then return true end
  end
  return false
end

-- Whether the player is the CHAMPION of a region.
function Voyage:hasWon(shore)
  return self:store().flags[self.ids[shore].flag(shore.won or WON)] == true
end

return Voyage
