-- Draws the RADIO, of the POKéPAD: the dial with the stations of the region,
-- the studio of the one that is heard and, beside it, what is said.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PadFrame = require(folder .. "PadFrame")
local PassPainter = require(folder .. "PassPainter")
local RadioPainter = require(folder .. "RadioPainter")
local TodayPainter = require(folder .. "TodayPainter")

local RadioScreen = {}
RadioScreen.__index = RadioScreen

local C, ink = PadPainter.COLORS, PadPainter.ink
local DIAL, STUDIO, LIVE = RadioPainter.DIAL, RadioPainter.STUDIO, RadioPainter.LIVE
local TEXT = { x = 94, name = 53, host = 85, line = 98, pitch = 13 }
RadioScreen.WIDTH = 130 -- of a line of what is said
local WAVE = { x = 95, foot = 83, bars = 32, pitch = 4, high = 10, low = 2 }
local SEEN = 58 -- how much of a picture is over the desk

local INK = {
  name = PadFrame.INK.chosen, host = ink("8c8064", nil, true), said = PadFrame.INK.name,
  number = ink("a8bce8", nil, true), live = ink("ffffff", nil, true),
}
RadioScreen.LOOK = INK.said
local NEEDLE, LIT = { "7c1418", "f04840", "ffb0a0" }, { on = "d82c2c", off = "5c3434" }
local NOISE = { name = "NO STATION", lines = { "Kssh… Kssssh…" }, foot = "No station reaches this place." }

-- `frame`: src/PadFrame.lua's.
function RadioScreen.new(frame) return setmetatable({ frame = frame, font = frame.font }, RadioScreen) end

local function box(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

function RadioScreen:drawDial(dial, color)
  love.graphics.draw(self.art.dial, DIAL.x, DIAL.y)
  for number = 5, 20, 5 do
    self.frame:middle(tostring(number), DIAL.x + RadioPainter.at(number) - 10, DIAL.y + 9, 21, INK.number)
  end
  local tuned = dial:station()
  for _, station in ipairs(dial.stations) do
    local x = DIAL.x + RadioPainter.at(station.at)
    box("0a1024", x - 2, DIAL.y + 12, 5, 5)
    box(PadPainter.shaded(color, 1.5, 20), x - 1, DIAL.y + 13, 3, 3)
  end
  if not tuned then return end
  local x = DIAL.x + RadioPainter.at(tuned.at)
  box(NEEDLE[1], x + 1, DIAL.y + 4, 1, 16)
  box(NEEDLE[2], x - 1, DIAL.y + 4, 2, 16)
  box(NEEDLE[3], x - 1, DIAL.y + 4, 1, 16)
end

-- `picture`: { image, whole }, as src/PhonePictures.lua's.
function RadioScreen:drawStudio(region, picture, isOn)
  local art = self.art
  love.graphics.draw(art.walls[isOn and region or "quiet"], STUDIO.x - 2, STUDIO.y - 2)
  if picture and picture.image then
    local width, height = picture.image:getDimensions()
    local quad = love.graphics.newQuad(0, 0, width, math.min(SEEN, height), width, height)
    love.graphics.draw(picture.image, quad, STUDIO.x + math.floor((STUDIO.width - width) / 2), STUDIO.y)
  end
  love.graphics.draw(art.desk, STUDIO.x, STUDIO.y)
  box(isOn and LIT.on or LIT.off, LIVE.x, LIVE.y, LIVE.width, LIVE.height)
  self.frame:middle("LIVE", LIVE.x, LIVE.y - 3, LIVE.width, INK.live)
end

-- How high a bar is: it moves while somebody talks.
function RadioScreen.bar(number, time, isTalking)
  if not isTalking then return WAVE.low - number % 2 end
  local swing = math.sin(number * 1.7 + time * 9) * math.cos(number * 0.61 + time * 5)
  return math.floor(WAVE.low + math.abs(swing) * WAVE.high)
end

local function drawWave(color, time, isTalking)
  for number = 0, WAVE.bars - 1 do
    local high = RadioScreen.bar(number, time, isTalking)
    local hex = high > 8 and color or high > 4 and PadPainter.shaded(color, 1.2, 60) or C.rule
    box(hex, WAVE.x + number * WAVE.pitch, WAVE.foot - high, 3, high)
  end
end

function RadioScreen:drawSaid(lines, revealed)
  for number, line in ipairs(lines) do
    self.font.draw(line, TEXT.x, TEXT.line + (number - 1) * TEXT.pitch,
      { small = INK.said.small, colors = INK.said.colors, limitChars = revealed and math.max(0, revealed) })
    if revealed then revealed = revealed - self.font.countChars(line) end
  end
end

function RadioScreen:drawProgram(dial, color, time)
  local program = dial.program
  self.font.draw(program and program.name or NOISE.name, TEXT.x, TEXT.name, INK.name)
  if program then self.font.draw(program.host, TEXT.x, TEXT.host, INK.host) end
  drawWave(program and color or C.rule, time, not program or not dial:isSaid())
  self:drawSaid(program and dial:lines() or NOISE.lines, program and dial:revealed())
end

-- `dial`: src/RadioDial.lua's; `region`: whose it is; `time`: seconds.
function RadioScreen:draw(dial, region, picture, time)
  self.art = self.art or RadioPainter.all()
  local color = TodayPainter.REGIONS[region].color
  self.frame:draw(function()
    self.frame:drawTop("RADIO")
    self:drawDial(dial, color)
    self:drawStudio(region, picture, dial.program ~= nil)
    self:drawProgram(dial, color, time)
    local hint = #dial.stations > 1 and "A for more, L R to tune." or "A to hear more."
    self.frame:drawWords(dial.program and hint or NOISE.foot)
  end)
end

return RadioScreen
