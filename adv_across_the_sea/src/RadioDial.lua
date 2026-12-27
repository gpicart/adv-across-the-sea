-- The dial of the RADIO: which station it is on, what is on the air there at
-- this hour, and how far what is said has got.  Pure Lua.
--
-- A station: { at = <its number on the dial>, programs = { ... } }, the first
-- program whose hours fit being the one that is heard.
-- A program:
--   name, host   as they are read
--   from, to     its hours, from 0 to 24; without them, all day
--   round()      what is said, a list of sentences; when it ends it is asked
--                again
--   ask()        what it asks when that ends, or nil: { names, cry(),
--                answer(choice) }, the answer giving what is said to it
--   picture()    who is heard, as src/PhonePictures.lua takes it; or nil
-- One of music has songs() instead of round(), and nothing is said
-- (src/RadioMusic.lua).
local RadioDial = {}
RadioDial.__index = RadioDial

local LETTERS, REST = 32, 3.2 -- letters a second, and seconds a page is left to be read

-- `own`: hour(); pages(sentences), as src/RadioTalk.lua's; count(text), its
-- letters.
function RadioDial.new(own) return setmetatable({ own = own, places = {} }, RadioDial) end

-- `stations`: those of the region; each keeps its place on the dial.
function RadioDial:open(id, stations)
  self.id, self.stations = id, stations
  self:tuneIn()
end

function RadioDial:station() return self.stations[self.places[self.id] or 1] end

local function isOn(program, hour)
  return not program.from or hour >= program.from and hour < program.to
end

function RadioDial:programAt(station)
  for _, program in ipairs(station and station.programs or {}) do
    if isOn(program, self.own.hour()) then return program end
  end
end

function RadioDial:read()
  self.pages, self.page, self.age = self.program.round and self.own.pages(self.program.round()) or {}, 1, 0
  self.picture = self.program.picture()
end

function RadioDial:tuneIn()
  self.program, self.pages, self.page, self.age = self:programAt(self:station()), nil, 1, 0
  self.picture, self.question = nil, nil
  if self.program then self:read() end
end

-- To the next station, round the dial; whether there was one.
function RadioDial:turn(by)
  local count = #self.stations
  if count < 2 then return false end
  self.places[self.id] = ((self.places[self.id] or 1) - 1 + by) % count + 1
  self:tuneIn()
  return true
end

function RadioDial:lines() return self.pages and self.pages[self.page] or {} end

function RadioDial:letters()
  local count = 0
  for _, line in ipairs(self:lines()) do count = count + self.own.count(line) end
  return count
end

-- How many letters of the page have been heard.
function RadioDial:revealed() return math.floor(self.age * LETTERS) end
function RadioDial:isSaid() return self:revealed() >= self:letters() end

function RadioDial:ask(question)
  self.question, self.choice, self.pages = question, 1, {}
  question.cry()
end

-- To the next of the names it asks about; whether it asks.
function RadioDial:choose(by)
  if not self.question then return false end
  self.choice = (self.choice - 1 + by) % #self.question.names + 1
  return true
end

function RadioDial:answer()
  local words = self.question.answer(self.choice)
  self.question, self.pages, self.page, self.age = nil, self.own.pages(words), 1, 0
  self.picture = self.program.picture()
end

-- The program that is on may have ended meanwhile.
function RadioDial:next()
  if self:programAt(self:station()) ~= self.program then return self:tuneIn() end
  if not self.program or self.program.songs then return end
  self.page, self.age = self.page + 1, 0
  if self.pages[self.page] then return end
  local question = self.program.ask and self.program.ask()
  if question then self:ask(question) else self:read() end
end

-- The whole page at once, or the next one; or the answer.
function RadioDial:hurry()
  if self.question then return self:answer() end
  if not self:isSaid() then
    self.age = self:letters() / LETTERS
  else
    self:next()
  end
end

function RadioDial:tick(dt)
  if not self.program or self.question then return end
  self.age = self.age + dt
  if self.age > self:letters() / LETTERS + REST then self:next() end
end

return RadioDial
