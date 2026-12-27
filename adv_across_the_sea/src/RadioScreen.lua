-- Draws the RADIO, of the POKéPAD: the dial with the stations of the region,
-- the studio of the one that is heard and, beside it, what is said.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PadFrame = require(folder .. "PadFrame")
local PassPainter = require(folder .. "PassPainter")
local RadioDisc = require(folder .. "RadioDisc")
local RadioPainter = require(folder .. "RadioPainter")
local TodayPainter = require(folder .. "TodayPainter")

local RadioScreen = {}
RadioScreen.__index = RadioScreen

local C, ink = PadPainter.COLORS, PadPainter.ink
local DIAL, STUDIO, LIVE = RadioPainter.DIAL, RadioPainter.STUDIO, RadioPainter.LIVE
local TEXT = { x = 94, name = 53, host = 85, line = 98, pitch = 13 }
RadioScreen.WIDTH = 130 -- of a line of what is said
local WAVE = { x = 95, foot = 83, bars = 32, pitch = 4, high = 10, low = 2 }
local CHOICE = { x = 93, top = 86, width = 132, color = "f8dc82" }
local ASKED = "Which one? SELECT: again."
local SONG = { x = 95, y = 117, width = 126, off = "The music is off." }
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

-- A record that turns while it sounds, with nobody there.
function RadioScreen:drawDisc(region, isBattle, seen)
  local isOn = seen.song.isOn
  love.graphics.draw(self.disc:turned(region, isBattle, isOn and seen.time or 0), STUDIO.x, STUDIO.y)
end

function RadioScreen:drawStudio(region, seen, program)
  local picture, isOn = seen.picture, program ~= nil and not (seen.song and not seen.song.isOn)
  local art = self.art
  love.graphics.draw(art.walls[program and region or "quiet"], STUDIO.x - 2, STUDIO.y - 2)
  if picture and picture.image then
    local width, height = picture.image:getDimensions()
    local quad = love.graphics.newQuad(0, 0, width, math.min(SEEN, height), width, height)
    love.graphics.draw(picture.image, quad, STUDIO.x + math.floor((STUDIO.width - width) / 2), STUDIO.y)
  elseif seen.song then
    self:drawDisc(region, program.isBattle, seen)
  end
  love.graphics.draw(art.desk, STUDIO.x, STUDIO.y)
  box(isOn and LIT.on or LIT.off, LIVE.x, LIVE.y, LIVE.width, LIVE.height)
  self.frame:middle("LIVE", LIVE.x, LIVE.y - 3, LIVE.width, INK.live)
  if seen.song and seen.song.isOn then RadioDisc.drawNotes(STUDIO.x, STUDIO.y, seen.time, box) end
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

-- The names to choose from, where the host and what is said are.
function RadioScreen:drawQuestion(question, choice)
  for number, name in ipairs(question.names) do
    local y, isChosen = CHOICE.top + (number - 1) * TEXT.pitch, number == choice
    if isChosen then
      box(CHOICE.color, CHOICE.x, y, CHOICE.width, TEXT.pitch)
      PadFrame.arrow(CHOICE.x + 3, y + 3)
    end
    self.font.draw(name, CHOICE.x + 11, y, isChosen and INK.name or INK.said)
  end
end

-- The name of the song and how much of it is left or, when it goes on for
-- ever, what it does.
function RadioScreen:drawSong(program, song, color)
  self:drawSaid({ song.isOn and song.name or SONG.off, song.isOn and program.note or nil })
  if program.note or not song.isOn then return end
  local heard = math.floor(SONG.width * song.share)
  box(C.rule, SONG.x, SONG.y, SONG.width, 3)
  box(color, SONG.x, SONG.y, heard, 3)
  box(C.brown, SONG.x + heard - 2, SONG.y - 2, 5, 7)
  box(C.bright, SONG.x + heard - 1, SONG.y - 1, 3, 5)
end

function RadioScreen:drawProgram(dial, color, seen)
  local program, song = dial.program, seen.song
  local isLoud = not program or dial.question ~= nil or not dial:isSaid()
  if song then isLoud = song.isOn end
  self.font.draw(program and program.name or NOISE.name, TEXT.x, TEXT.name, INK.name)
  drawWave(program and color or C.rule, seen.time, isLoud)
  if dial.question then return self:drawQuestion(dial.question, dial.choice) end
  if program then self.font.draw(program.host, TEXT.x, TEXT.host, INK.host) end
  if song then return self:drawSong(program, song, color) end
  self:drawSaid(program and dial:lines() or NOISE.lines, program and dial:revealed())
end

local function footOf(dial, song)
  if dial.question then return ASKED end
  if not dial.program then return NOISE.foot end
  if song and not song.isOn then return "SELECT on, L R to tune." end
  if song then return song.isOnly and "SELECT off, L R to tune." or "A next, SELECT off, L R to tune." end
  return #dial.stations > 1 and "A for more, L R to tune." or "A to hear more."
end

-- `dial`: src/RadioDial.lua's; `region`: whose it is.  `seen`: picture, that
-- is { image, whole }, as src/PhonePictures.lua's, or nil; song, what
-- src/RadioMusic.lua's now() says; time, in seconds.
function RadioScreen:draw(dial, region, seen)
  self.art, self.disc = self.art or RadioPainter.all(), self.disc or RadioDisc.new()
  local color = TodayPainter.REGIONS[region].color
  self.frame:draw(function()
    self.frame:drawTop("RADIO")
    self:drawDial(dial, color)
    self:drawStudio(region, seen, dial.program)
    self:drawProgram(dial, color, seen)
    self.frame:drawWords(footOf(dial, seen.song))
  end)
end

return RadioScreen
