-- The music of the RADIO, which goes on while the player walks: which station
-- plays, in which region, and which of its songs is on.  Pure Lua;
-- src/RadioWaves.lua has the engine play it.
--
-- A program of music, for src/RadioDial.lua:
--   songs()   a list of { id, name }; one that is alone goes on for ever
--   calls     who comes to it, a name; or nil
--   note      what is said under its name, or nil
--   rate      how many times as many wild POKéMON come out; without it, as many
local RadioMusic = {}
RadioMusic.__index = RadioMusic

local LONG = 90 -- seconds a song plays when its length is not known

-- `own`: here(), the id of the region the player is in; random(n);
-- length(id), the seconds two turns of a song take, or nil; play(), which has
-- song() heard; restore(), which gives the map its song back; heard(), the song that sounds;
-- onAir(region), the program that is on at this hour where that region's dial
-- is; left(), called when the player goes to another region.
function RadioMusic.new(own) return setmetatable({ own = own }, RadioMusic) end

function RadioMusic:shuffle()
  local before = self.list and self.list[self.at]
  self.list, self.at, self.age = {}, 1, 0
  for i, song in ipairs(self.program.songs()) do
    local place = self.own.random(i)
    self.list[i] = self.list[place]
    self.list[place] = song
  end
  if #self.list > 1 and before and self.list[1].id == before.id then
    self.list[1], self.list[#self.list] = self.list[#self.list], self.list[1]
  end
end

function RadioMusic:isOn() return self.program ~= nil and not self.isOff end

-- What sounds instead of the map's song, or nil.
function RadioMusic:song()
  if not self:isOn() or self.own.here() ~= self.region then return self.background end
  return self.list[self.at].id
end

function RadioMusic:begin()
  self.age = 0
  self.own.play()
end

-- The dial is on `program`, which may have no music, or be nil.
function RadioMusic:tune(program, region, isOff)
  if program and not program.songs then program = nil end
  if self.program == program and (not program or self.region == region) then return end
  local was = self:song()
  self.program, self.region, self.isOff, self.list = program, region, isOff or false, nil
  if program then self:shuffle() end
  if self:song() then
    self:begin()
  elseif was then
    self.own.restore()
  end
end

-- The song under what is said, by its number; nil gives the map its own back.
function RadioMusic:accompany(id)
  if self.background == id then return end
  self.background = id
  self.own.play()
end

function RadioMusic:next()
  if self.at < #self.list then self.at = self.at + 1 else self:shuffle() end
  self:begin()
end

-- On and off, without leaving the station.
function RadioMusic:switch()
  if not self.program then return end
  self.isOff = not self.isOff
  if self.isOff then self.own.restore() else self:begin() end
end

function RadioMusic:reset()
  self.program, self.list, self.isOff, self.background = nil, nil, false, nil
end

-- { name, share of it that has sounded, isOnly, isOn }, or nil
function RadioMusic:now()
  local song = self.list and self.list[self.at]
  if not song then return end
  local length = self.own.length(song.id) or LONG
  return { name = song.name, share = math.min(1, self.age / length), isOnly = #self.list == 1, isOn = self:isOn() }
end

function RadioMusic:rate()
  return self:song() and self.program and self.program.rate or 1
end

function RadioMusic:isCalling(who)
  return self:song() ~= nil and self.program ~= nil and self.program.calls == who
end

-- Another region has other stations, and at another hour there may be another
-- program.  A song waits while a battle or a scene has its own.
function RadioMusic:tick(dt)
  if not self.program then return end
  if self.own.here() ~= self.region then
    self:reset()
    return self.own.left()
  end
  self:tune(self.own.onAir(self.region), self.region, self.isOff)
  local song = self:song()
  if not song or self.own.heard() ~= song then return end
  self.age = self.age + dt
  if #self.list > 1 and self.age > (self.own.length(song) or LONG) then self:next() end
end

return RadioMusic
