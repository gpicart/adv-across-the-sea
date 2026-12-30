-- Draws the JUKEBOX, with the look of the POKéPAD: the record that sounds and,
-- beside it, the songs of a region.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PassPainter = require(folder .. "PassPainter")
local RadioDisc = require(folder .. "RadioDisc")
local RadioPainter = require(folder .. "RadioPainter")
local TodayPainter = require(folder .. "TodayPainter")

local JukeboxScreen = {}
JukeboxScreen.__index = JukeboxScreen

local ink = PadPainter.ink
local LIST = { x = 94, y = 31, width = 130, pitch = 14, seen = 7, name = 14 }
local STUDIO = { x = 18, y = 33 }
local SAID = { x = 16, y = 106, width = 72, pitch = 11 }
local INK = { name = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true), note = ink("8c8468", nil, true) }
local NOTE = { "..aa.", "..a.a", "..a..", "aaa..", "aaa.." }
local LEDS = { count = 9, x = 5, y = 62, pitch = 7, speed = 6, colors = { "ff6b84", "ffde63", "73e78c", "6bc6ff" },
  off = "3c3450" }

function JukeboxScreen.new(engine)
  local frame = PadFrame.new(engine.Font, nil, function(share) engine.Renderer.battleDim = share end)
  return setmetatable({ frame = frame, pieces = PadPieces.new(frame.font), disc = RadioDisc.new(), walls = {} },
    JukeboxScreen)
end

local function box(hex, x, y, width, height)
  love.graphics.setColor(PassPainter.color(hex))
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

function JukeboxScreen:wall(region)
  self.walls[region] = self.walls[region] or RadioPainter.wall(TodayPainter.REGIONS[region].color)
  return self.walls[region]
end

-- The lights under the record, which run while it turns.
local function drawLights(time)
  for led = 0, LEDS.count - 1 do
    local hex = time and LEDS.colors[(led - math.floor(time * LEDS.speed)) % #LEDS.colors + 1] or LEDS.off
    box("0a0a12", STUDIO.x + LEDS.x + led * LEDS.pitch - 1, STUDIO.y + LEDS.y - 1, 5, 6)
    box(hex, STUDIO.x + LEDS.x + led * LEDS.pitch, STUDIO.y + LEDS.y, 3, 4)
  end
end

function JukeboxScreen:drawRecord(view)
  local region = view.region or view.lists[view.list].region
  local time = view.song and self.frame.age
  love.graphics.draw(self:wall(region), STUDIO.x - 2, STUDIO.y - 2)
  love.graphics.draw(self.disc:turned(region, view.song and view.song.isBattle, time or 0), STUDIO.x, STUDIO.y)
  drawLights(time)
  if time then RadioDisc.drawNotes(STUDIO.x, STUDIO.y, time, box) end
end

function JukeboxScreen:drawSaid(view)
  self.frame:middle(view.song and "PLAYING" or "OFF", SAID.x, SAID.y, SAID.width, INK.note)
  local name = view.song and view.song.name or "The room's music"
  self.frame:middle(self.frame:fitted(name, SAID.width, INK.name), SAID.x, SAID.y + SAID.pitch, SAID.width, INK.name)
end

function JukeboxScreen:drawNote(x, y)
  self.note = self.note or PadPainter.picture({ colors = { a = "be2c2c" }, rows = NOTE })
  love.graphics.draw(self.note, x, y)
end

function JukeboxScreen:drawSongs(view)
  local songs = view.lists[view.list].songs
  self.pieces:drawList(LIST, #songs, view.cursor, function(index, y, right, isChosen)
    if view.isOn(index) then self:drawNote(LIST.x + 5, y + 5) end
    local name = self.frame:fitted(songs[index].name, right - LIST.x - LIST.name - 2, INK.name)
    self.frame.font.draw(name, LIST.x + LIST.name, y + 1, isChosen and INK.chosen or INK.name)
  end)
end

function JukeboxScreen.tabs(lists)
  local out = {}
  for number, list in ipairs(lists) do
    local region = TodayPainter.REGIONS[list.region]
    out[number] = { name = region.name, color = region.color }
  end
  return out
end

-- `view`: lists, list, cursor, isOn(at), and the region and the song that are
-- on, as src/JukeboxPage.lua gives it.
function JukeboxScreen:draw(view)
  self.frame:draw(function()
    self.pieces:drawTitle("JUKEBOX")
    self.pieces:drawTabs(JukeboxScreen.tabs(view.lists), view.list)
    self:drawRecord(view)
    self:drawSaid(view)
    self:drawSongs(view)
    self.pieces:drawKeys({ { "A", view.isOn(view.cursor) and "Stop" or "Play" }, { "<>", "Region" }, { "B", "Back" } })
  end)
end

return JukeboxScreen
