-- The DAY-CAREs, each region with its own: who is left in Kanto stays in
-- Kanto, and has an EGG there.  The engine has one for the whole save (and
-- ROUTE 5's, of a single POKéMON), which goes on being Hoenn's; the others are
-- beside it in the save.  All of them grow at every step, wherever the player
-- is.
--
-- A save from before may have POKéMON in that only one: they are waiting in
-- the first DAY-CARE where the player talks to somebody.
--
-- Whoever is there gives their number the first time, for the PHONE.
local folder = (...):gsub("[^.]+$", "")
local PhoneNumber = require(folder .. "PhoneNumber")
local PhoneWords = require(folder .. "PhoneWords")

local DayCares = {}
DayCares.__index = DayCares

DayCares.NAME = "DAY-CARE MAN"
local NUMBERS = "dayCareNumbers" -- in the mod's bucket: who gave theirs, by contact
local OWN = "acrossTheSea" -- beside the engine's DAY-CARE in the save: each region's
local PLACES = 2

-- `own`: host, the region the engine's is of; here(), the region the player is
-- in; regions, a list of ids; eggFlags, the flag of each region's game for an
-- EGG that waits, by id; hasPhone(region), whether numbers can be kept there;
-- save.
function DayCares.new(engine, own)
  return setmetatable({ engine = engine, own = own, asked = {} }, DayCares)
end

-- What this mod keeps, in the table where the engine keeps its own.
function DayCares:root(session)
  self.hostState(session)
  local root = session.modData[self.engine.DayCare.saveKey(session)]
  root[OWN] = root[OWN] or { regions = {} }
  return root[OWN]
end

local function ready(state)
  state.steps = state.steps or { 0, 0 }
  state.stepCounter = state.stepCounter or 0
  return state
end

-- A region's DAY-CARE.
function DayCares:state(region, session)
  session = self.engine.DayCare.sessionOf(session)
  if not session then return nil end
  if region == self.own.host then return self.hostState(session) end
  local regions = self:root(session).regions
  regions[region] = ready(regions[region] or {})
  return regions[region]
end

-- The only one of a save from before goes to the region where the player asks
-- first.
function DayCares:settle(session)
  local root, here = self:root(session), self.own.here()
  if root.settled then return end
  root.settled = true
  if here == self.own.host then return end
  local from, to = self.hostState(session), self:state(here, session)
  for key, value in pairs(from) do to[key] = value end
  for key in pairs(to) do from[key] = nil end
  ready(from)
end

-- The one where the player is, as the engine asks for it.
function DayCares:current(session)
  session = self.engine.DayCare.sessionOf(session)
  if not session then return nil end
  local region = self:root(session).settled and self.own.here() or self.own.host
  return self:state(region, session)
end

-- One step in a DAY-CARE that is far away.
function DayCares:grow(region, session)
  local state, count = self:state(region, session), 0
  for place = 1, PLACES do
    if self.engine.DayCare.mon(state, place) then
      state.steps[place] = state.steps[place] + 1
      count = count + 1
    end
  end
  self.engine.Breeding.tryProduceEgg(session, state, count)
end

-- The engine only raises the flag of its own game.  Kanto and Johto have the
-- same one: it is of the region the player is in.
function DayCares:raiseFlags(session)
  local engine, flags, raised = self.engine, self.own.eggFlags, {}
  local function waits(region) return engine.DayCare.isEggPending(self:state(region, session)) end
  for region, flag in pairs(flags) do raised[flag] = raised[flag] or waits(region) end
  local here = self.own.here()
  if flags[here] then raised[flags[here]] = waits(here) end
  for flag, on in pairs(raised) do engine.Flags.setFlag(engine.Space.getStore(), nil, flag, on) end
end

function DayCares:stepAway(session)
  session = self.engine.DayCare.sessionOf(session)
  if not (session and self:root(session).settled) then return end
  local here = self.own.here()
  for _, region in ipairs(self.own.regions) do
    if region ~= here then self:grow(region, session) end
  end
  self:raiseFlags(session)
end

function DayCares:hasNumber(id)
  return (self.own.save:get(NUMBERS, nil) or {})[id] == true
end

function DayCares:keepNumber(id)
  local all = { [id] = true }
  for one in pairs(self.own.save:get(NUMBERS, nil) or {}) do all[one] = true end
  self.own.save:set(NUMBERS, all)
end

-- Somebody of the DAY-CARE `id` is talking to the player: once they are done,
-- the number.
function DayCares:meet(id)
  if self.asked[id] or self:hasNumber(id) or not self.own.hasPhone(self.own.here()) then return end
  self.asked[id] = true
  local engine = self.engine
  engine.Task.spawn(function()
    if engine.Space.vm:isRunning() then return false end
    PhoneNumber.announce(engine, DayCares.NAME, PhoneWords.dayCare.gives, function()
      self.asked[id] = nil
      self:keepNumber(id)
    end)
    return true
  end)
end

-- Whoever was about to give a number in another save is not any more.
function DayCares:restart() self.asked = {} end

local function grown(engine, mon, steps)
  local words, levels = PhoneWords.dayCare, engine.DayCare.levelsGained(mon, steps)
  local row = levels == 0 and words.same or levels == 1 and words.one or words.many
  return row:format(engine.DayCare.nickname(mon), levels)
end

function DayCares:saysOfOne()
  local engine, state = self.engine, self.engine.DayCare.route5Of()
  if not state.mon then return PhoneWords.dayCare.empty end
  return PhoneWords.dayCare.hello .. "\\p" .. grown(engine, state.mon, state.steps)
end

function DayCares:saysOfTwo(state)
  local engine, pages = self.engine, { PhoneWords.dayCare.hello }
  for place = 1, PLACES do
    local mon = engine.DayCare.mon(state, place)
    if mon then pages[#pages + 1] = grown(engine, mon, state.steps[place]) end
  end
  if #pages == 1 then return PhoneWords.dayCare.empty end
  if #pages > PLACES then
    local score = engine.Breeding.compatibility(state, engine.Runtime.getSession())
    for _, row in ipairs(PhoneWords.dayCare.together) do
      if score >= row.from then pages[PLACES + 2] = row.says end
    end
  end
  return table.concat(pages, "\\p")
end

-- What the contact `person` (src/PhoneContacts.lua) of a region says, as it
-- takes it; nil before the player has the number.
function DayCares:says(region, person)
  if not self:hasNumber(person.id) then return nil end
  if person.single then return { words = self:saysOfOne() } end
  local state = self:state(region)
  if self.engine.DayCare.isEggPending(state) then
    return { words = PhoneWords.dayCare.egg:format(person.place), key = "egg" .. tostring(state.offspringPersonality) }
  end
  return { words = self:saysOfTwo(state) }
end

-- The scripts of the people there ask for a DAY-CARE through these.
function DayCares:installPeople()
  local natives = self.engine.DayCareNatives
  function natives.stateOf(session)
    session = self.engine.DayCare.sessionOf(session)
    if not session then return nil end
    self:settle(session)
    self:meet(self.own.here() .. ".dayCare")
    return self:current(session)
  end
  local route5Of = natives.route5Of or self.engine.DayCare.route5Of
  function natives.route5Of(session)
    self:meet(self.own.here() .. ".dayCareRoute5")
    return route5Of(session)
  end
end

function DayCares:install()
  local dayCare = self.engine.DayCare
  self.hostState = dayCare.stateOf
  function dayCare.stateOf(session) return self:current(session) end
  local step = dayCare.step
  function dayCare.step(session)
    local count, hatches = step(session)
    self:stepAway(session)
    return count, hatches
  end
  self:installPeople()
end

return DayCares
