-- The RADIO, of the POKéPAD (docs/dev/radio-plan.md): each region has its
-- stations, and only those are heard there.  A layer of the engine's menus,
-- over START's.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local RadioDial = require(folder .. "RadioDial")
local RadioScreen = require(folder .. "RadioScreen")
local RadioTalk = require(folder .. "RadioTalk")

local Radio = {}
Radio.__index = Radio

local LAYER, KEY = "adv_radio", "radio"
local TURNS, CHOICES = { l = -1, left = -1, r = 1, right = 1 }, { up = -1, down = 1 }

-- `own`: music (src/RadioMusic.lua), backgroundOf(name), the number of
-- the song under a program, or nil; save, the mod's; facts(), as PadFrame asks; here(), the region's id; stations, a
-- function by region that gives its list; pictures (src/PhonePictures.lua);
-- isHeld(), whether the player has one.
function Radio.new(engine, own)
  local font = engine.Font
  local frame = PadFrame.new(font, own.facts, function(share) engine.Renderer.battleDim = share end)
  frame:tick(1) -- the cover is up already, with the tiles on it
  local function measure(text) return font.measure(text, RadioScreen.LOOK) end
  local dial = RadioDial.new({ hour = function() return own.facts().hour end, count = font.countChars,
    pages = function(sentences) return RadioTalk.pages(sentences, RadioScreen.WIDTH, measure) end })
  local self = setmetatable({ engine = engine, own = own, dial = dial, screen = RadioScreen.new(frame), time = 0 },
    Radio)
  self.layer = {
    draw = function() self:draw() end,
    update = function(dt) self:tick(dt or 1 / 60) end,
    handleInput = function(input) self:handleInput(input) end,
  }
  return self
end

function Radio:isHeld() return self.own.isHeld() end

-- What is on, at this hour, where the dial of `region` is.
function Radio:onAir(region)
  local stations = self.own.stations[region]
  return stations and self.dial:programAt(stations()[self.dial.places[region] or 1])
end

-- The music goes on in a game that is continued.
function Radio:keep()
  local music = self.own.music
  self.own.save:set(KEY, music.program and { region = music.region, place = self.dial.places[music.region] or 1,
    isOff = music.isOff } or false)
end

function Radio:forget()
  self.own.music:reset()
  self.dial.places = {}
end

-- Off, on the station it was.
function Radio:hush()
  if not self.own.music:isOn() then return end
  self.own.music:switch()
  self:keep()
end

function Radio:resume()
  local kept = self.own.save:get(KEY, nil)
  if not kept then return end
  self.dial.places[kept.region] = kept.place
  self.own.music:tune(self:onAir(kept.region), kept.region, kept.isOff)
end

-- What is on the dial now is heard: its music, or the song under its words.
function Radio:listen()
  local program, music = self.dial.program, self.own.music
  self.heard = program
  music:tune(program, self.region)
  music:accompany(program and not program.songs and self.own.backgroundOf(program.name) or nil)
  self:keep()
end

function Radio:open()
  self.region = self.own.here()
  local stations = self.own.stations[self.region]
  self.dial:open(self.region, stations and stations() or {})
  self:listen()
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
  self:sound("SE_POKENAV_ON")
end

function Radio:close()
  self.engine.Stack.pop(LAYER)
  self.own.music:accompany(nil)
  self:sound("SE_POKENAV_OFF")
end

function Radio:sound(name) self.engine.Kit.playSe(name) end

function Radio:tick(dt)
  self.time = self.time + dt
  self.dial:tick(dt)
  if self.dial.program ~= self.heard then self:listen() end -- the hour has changed
end

-- Which name, and the cry once more; whether it was one of those.
function Radio:handleQuestion(input)
  for button, by in pairs(CHOICES) do
    if input:wasPressed(button) and self.dial:choose(by) then
      self:sound("SE_SELECT")
      return true
    end
  end
  if not input:wasPressed("select") then return false end
  self.dial.question.cry()
  return true
end

-- A for the next song, or for the music to be back; SELECT for silence.
function Radio:handleMusic(input)
  local music, isNext = self.own.music, input:wasPressed("a")
  local now = music:now()
  if input:wasPressed("select") or isNext and not now.isOn then
    music:switch()
    self:keep()
    self:sound("SE_SELECT")
  elseif isNext and not now.isOnly then
    music:next()
  end
end

function Radio:handleInput(input)
  if input:wasPressed("b") or input:wasPressed("start") then return self:close() end
  if self.own.music:now() then
    self:handleMusic(input)
  elseif input:wasPressed("a") then
    return self.dial:hurry()
  end
  if self.dial.question and self:handleQuestion(input) then return end
  for button, by in pairs(TURNS) do
    if input:wasPressed(button) and self.dial:turn(by) then
      self:listen()
      return self:sound("SE_SELECT")
    end
  end
end

function Radio:draw()
  local picture = self.dial.picture
  self.screen:draw(self.dial, self.region, { picture = picture and self.own.pictures:get(picture),
    song = self.own.music:now(), time = self.time })
end

return Radio
