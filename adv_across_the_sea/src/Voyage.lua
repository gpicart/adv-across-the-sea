-- The boat between two regions (Shores.lua): where it takes the player, and
-- the crossing.
local folder = (...):gsub("[^.]+$", "")
local Arrival = require(folder .. "Arrival")

local Voyage = {}
Voyage.__index = Voyage

local BADGES = 8
Voyage.BADGES_TO_SAIL = 3
local GIRL = 1
-- Two places of FireRed's ferry, by the way it goes between them.
local FERRY = { east = { 8, 0 }, west = { 0, 8 } }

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

-- `rows` are main.lua's, one a region.
function Voyage.new(engine, shores, rows)
  local self = setmetatable({ engine = engine, shores = shores, rows = rows, ids = {} }, Voyage)
  local numbers = rows[1].numbers
  self.host = Voyage.ids(numbers)
  for _, shore in ipairs(shores) do self.ids[shore] = Voyage.ids(numbers, self:rowOf(shore)) end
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

-- The other end of the crossing.
function Voyage:across(shore)
  for _, other in ipairs(self.shores) do
    if other ~= shore then return other end
  end
end

-- From a pier it takes three badges; whoever landed on a beach can go back.
function Voyage:canSail(shore, place)
  return place == shore.landing or self:badges(shore) >= Voyage.BADGES_TO_SAIL
end

function Voyage:destination(shore)
  return self:badges(shore) >= Voyage.BADGES_TO_SAIL and shore.harbour or shore.landing
end

-- Nobody waits on a landing until the first trip there.
function Voyage:seed(store)
  for _, shore in ipairs(self.shores) do
    if not store.flags[shore.own.seeded] then
      for _, name in ipairs({ "seeded", "noBoat", "noProfessor" }) do store.flags[shore.own[name]] = true end
    end
  end
end

function Voyage:installSeed(flags)
  local own = flags.loadInto
  function flags.loadInto(store, saved)
    local loaded = own(store, saved)
    self:seed(store)
    return loaded
  end
end

-- The region's story starts here, with somebody to say so.
function Voyage:begin(shore, left)
  local store, ids = self:store(), self.ids[shore]
  local session = self.engine.Runtime.getSession()
  local starter = store.vars[self.ids[left].var("VAR_STARTER_MON")] or 0
  Arrival.apply(shore.after, ids, store, session.gender == GIRL, starter)
  store.flags[shore.own.noBoat], store.flags[shore.own.noProfessor] = false, false
  store.vars[shore.own.welcome] = 1
  self.engine.HealLocations.applyToSession(session, ids.heal(shore.rest))
end

function Voyage:land(shore, left)
  local place = self:destination(shore)
  if not self:hasBegun(shore) then self:begin(shore, left) end
  local lands, engine = place.lands, self.engine
  engine.Warp.scripted(engine.Runtime._mod, engine.Runtime._game, "seagallop", place.map, lands.x, lands.y,
    lands.facing, function() engine.Player.facing = lands.facing end)
end

-- The crossing, on a dark screen.  The next map ends the script that calls it.
function Voyage:sail(ctx, left)
  local shore = self:across(left)
  local from, to = unpack(FERRY[shore.sails])
  self.engine.Natives.awaitState(ctx, function() return false end)
  self.engine.Seagallop.start(from, to, function() self:land(shore, left) end)
end

return Voyage
