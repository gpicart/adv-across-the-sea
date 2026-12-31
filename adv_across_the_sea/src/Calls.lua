-- When the POKéPAD rings: at the end of a step, outside, as Emerald's own
-- calls do, and one at a time.  All of them, the story's (src/CallList.lua),
-- the trainers' (src/Rematches.lua), the DAY-CAREs' (src/DayCares.lua) and Emerald's, share a gap of steps with
-- no call.
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")

local Calls = {}
Calls.__index = Calls

Calls.GAP = 300
-- What just happened is told as soon as the player is outside (`soon`, in
-- src/CallList.lua): it only waits for this after another call.
Calls.SOON_GAP = 50
-- A save that was just opened is not on its first steps: what had to be told
-- would wait for the whole gap again each time.
Calls.SETTLE = 10
-- A trainer who wants to talk waits longer, and then it is a matter of luck,
-- as in Emerald: three times in ten, asked every ten steps.
Calls.TRAINERS_GAP = 900
local EVERY, TRIES, LUCK = 10, 10, 3
local KEY = "calls" -- in the mod's bucket: the day of the last time, by id
local REGIONS = { "kanto", "hoenn", "johto" }
local DAYS = { "sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday" }

-- `own`: box (src/CallBox.lua), list, save, clock() ({ weekday, 1 is Sunday,
-- hour }), region(id), its row of src/RegionRows.lua, contacts
-- (src/PhoneContacts.lua), mothers (src/Mothers.lua), trainers, by region (src/Rematches.lua),
-- random(count), from 1, hasSailed(), whether the player has taken the boat,
-- isSold(flag), whether a house is bought,
-- radio, when there is one: isHeld() and give(),
-- and has, by what a row needs of another mod: whether it is on.
function Calls.new(engine, own)
  local self = setmetatable({ engine = engine, own = own, box = own.box, list = own.list }, Calls)
  self:open()
  return self
end

function Calls:hasFlag(region, name)
  local flags, space = self.engine.Flags, self.engine.Space
  return flags.getFlag(space.getStore(), nil, region.flag(name)) == true
end

local function isAmong(list, value)
  for _, one in ipairs(list) do
    if one == value then return true end
  end
  return false
end

local function isWithin(hours, hour)
  local from, to = hours[1], hours[2]
  if from <= to then return hour >= from and hour < to end
  return hour >= from or hour < to
end

-- Whether the story has got to it.
function Calls:isTold(row, region)
  for _, name in ipairs(row.flags or {}) do
    if not self:hasFlag(region, name) then return false end
  end
  for _, name in ipairs(row.without or {}) do
    if self:hasFlag(region, name) then return false end
  end
  if row.league and not region.league() then return false end
  local badges = region.badges()
  return badges >= (row.badges or 0) and badges <= (row.most or badges)
end

-- Whether the player knows who calls, and that one is where the row says.
function Calls:isKnown(row)
  local contacts = self.own.contacts
  local mapmaker = contacts:whereIsMapmaker()
  if row.waits and mapmaker ~= row.waits then return false end
  if row.met ~= nil and row.met ~= (mapmaker ~= nil) then return false end
  return not row.contact or contacts:hasNumber(row.contact)
end

-- What it is in the save.
local function nameOf(row) return row.tells or row.id end

-- Whether it is its time, and it has not rung already.
function Calls:isTime(row)
  local last = (self.own.save:get(KEY, nil) or {})[nameOf(row)]
  if last and not (row.daily and last ~= OwnCalendar.today(OwnCalendar.now)) then return false end
  local clock = self.own.clock()
  if row.days and not isAmong(row.days, DAYS[clock.weekday]) then return false end
  return not row.hours or isWithin(row.hours, clock.hour)
end

-- Whether what it tells of is in the game.
function Calls:isThere(row) return not row.needs or self.own.has[row.needs]() end

-- Whether a region that is not this one has its LEAGUE still to be won.
function Calls:isLeagueLeft(id)
  for _, other in ipairs(REGIONS) do
    local region = other ~= id and self.own.region(other)
    if region and not region.league() then return true end
  end
  return false
end

-- Whether the player still has what it tells of to do.
function Calls:isNews(row)
  if row.radio and (not self.own.radio or self.own.radio.isHeld()) then return false end
  if row.sells and self.own.isSold(row.sells) then return false end
  if row.beyond and not self:isLeagueLeft(row.region) then return false end
  return not (row.ashore and self.own.hasSailed())
end

-- Whether the player is where it rings.
function Calls:isHere(row, region)
  local here = self.engine.Map.current
  if row.map then return here == row.map end
  return row.anywhere or region.owns(here)
end

-- `isSoon`: only among those that do not wait.
function Calls:due(isSoon)
  for _, row in ipairs(self.list) do
    local region = (row.soon or not isSoon) and self.own.region(row.region)
    if region and self:isHere(row, region) and self:isTime(row) and self:isTold(row, region)
      and self:isKnown(row) and self:isThere(row) and self:isNews(row) then
      return row
    end
  end
end

-- One of the trainers of the region the player is in.
function Calls:trainer()
  if self.steps < Calls.TRAINERS_GAP or self.steps % EVERY > 0 or self.own.random(TRIES) > LUCK then return nil end
  for id, trainers in pairs(self.own.trainers) do
    local region = self.own.region(id)
    if region and region.owns(self.engine.Map.current) then
      return trainers:caller(function(row) return self:isTime(row) end)
    end
  end
end

-- The DAY-CARE of the region the player is in, about an EGG.
function Calls:egg()
  for _, id in ipairs(REGIONS) do
    local region = self.own.region(id)
    if region and region.owns(self.engine.Map.current) then return self.own.contacts:eggCall(id) end
  end
end

function Calls:remember(row)
  if row.heard then return row.heard() end
  local kept = {}
  for id, day in pairs(self.own.save:get(KEY, nil) or {}) do kept[id] = day end
  kept[nameOf(row)] = OwnCalendar.today(OwnCalendar.now)
  self.own.save:set(KEY, kept)
end

-- Who calls, by name, and the words.
function Calls:spoken(row)
  local mothers = self.own.mothers
  if row.name ~= mothers.NAME then return row.name, row.words end
  return mothers:name(row.region), mothers:words(row.region, row.words, row.elsewhere)
end

function Calls:ring(row, session)
  local engine = self.engine
  self:remember(row)
  if row.radio then self.own.radio.give() end
  self:restart()
  local name, words = self:spoken(row)
  local text = { ir = engine.TextIR.fromAscii(words), ctx = engine.MatchCall.textCtx(session) }
  engine.StepEvents.queueEvent({ type = "match_call", run = function(done)
    self.box:start({ session = session, name = name, text = text, onDone = done })
  end })
end

-- The gap begins again: after any call.
function Calls:restart() self.steps, self.soonFrom = 0, Calls.SOON_GAP end

-- A save was opened.
function Calls:open() self.steps, self.soonFrom = Calls.GAP - Calls.SETTLE, Calls.GAP end

-- Who calls at this step, if anybody.
function Calls:caller()
  if self.steps < self.soonFrom then return nil end
  local row = self:due(true)
  if row or self.steps < Calls.GAP then return row end
  return self:egg() or self:due() or self:trainer()
end

-- Emerald asks at each step that had nothing else in it.
function Calls:install()
  local match = self.engine.MatchCall
  local own = match.tryStartMatchCall
  self.box:install(function() self:restart() end)
  function match.tryStartMatchCall(session, game)
    self.steps = self.steps + 1
    if not session then return false end
    local row = match.mapAllowsMatchCall(session) and self:caller()
    if not row then return self.steps >= Calls.GAP and own(session, game) end
    self:ring(row, session)
    return true
  end
end

return Calls
