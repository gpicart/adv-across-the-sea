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

local LAYER = "adv_radio"
local TURNS, CHOICES = { l = -1, left = -1, r = 1, right = 1 }, { up = -1, down = 1 }

-- `own`: facts(), as PadFrame asks; here(), the region's id; stations, a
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

function Radio:open()
  self.region = self.own.here()
  local stations = self.own.stations[self.region]
  self.dial:open(self.region, stations and stations() or {})
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
  self:sound("SE_POKENAV_ON")
end

function Radio:close()
  self.engine.Stack.pop(LAYER)
  self:sound("SE_POKENAV_OFF")
end

function Radio:sound(name) self.engine.Kit.playSe(name) end

function Radio:tick(dt)
  self.time = self.time + dt
  self.dial:tick(dt)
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

function Radio:handleInput(input)
  if input:wasPressed("b") or input:wasPressed("start") then return self:close() end
  if input:wasPressed("a") then return self.dial:hurry() end
  if self.dial.question and self:handleQuestion(input) then return end
  for button, by in pairs(TURNS) do
    if input:wasPressed(button) and self.dial:turn(by) then return self:sound("SE_SELECT") end
  end
end

function Radio:draw()
  local picture = self.dial.picture
  self.screen:draw(self.dial, self.region, picture and self.own.pictures:get(picture), self.time)
end

return Radio
