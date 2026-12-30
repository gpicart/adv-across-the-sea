-- Draws the poster of the LEAGUEs that were won, with the look of the POKéPAD:
-- the list of the wins and, on a stage, the team of the one under the cursor.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PassPainter = require(folder .. "PassPainter")
local TodayPainter = require(folder .. "TodayPainter")

local WinsScreen = {}
WinsScreen.__index = WinsScreen

local S, C, ink, round = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink, PadPainter.round
local LIST = { x = 16, y = 31, width = 98, pitch = 14, seen = 7, number = 4, chip = 24 }
local STAGE = { x = 117, y = 32, width = 107, height = 74, left = 4, column = 33, line = 34, top = 1,
  floor = 25, deep = 10 }
local SAID = { y = 107, pitch = 11 }
local CHIP = TodayPainter.CHIP
local INK = { name = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true), note = ink("8c8468", nil, true),
  level = ink("ffffff", nil, true) }
local PLAIN = "6c7894" -- the stage of a win whose region is not known
local MONTHS = { "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC" }
local FRAMES_A_SECOND = 4

function WinsScreen.new(engine)
  local frame = PadFrame.new(engine.Font, nil, function(share) engine.Renderer.battleDim = share end)
  return setmetatable({ engine = engine, frame = frame, pieces = PadPieces.new(frame.font), stages = {}, chips = {} },
    WinsScreen)
end

-- A wall in the colour of the region with two lights on it, and curtains.
local function stage(hex)
  local wide, high = STAGE.width, STAGE.height
  local on = PassPainter.new(wide, high)
  round(on, C.brown, 0, 0, wide, high, 4)
  round(on, C.brass, 1, 1, wide - 2, high - 2, 3)
  on:rect(PadPainter.shaded(hex, 0.62), 3, 3, wide - 6, high - 6)
  for y = 3, high - 4 do
    local half = 6 + math.floor((y - 3) * 0.55)
    for _, x in ipairs({ 28, wide - 29 }) do
      local from, to = math.max(3, x - half), math.min(wide - 3, x + half)
      on:rect(PadPainter.shaded(hex, 0.8), from, y, to - from, 1)
    end
    on:rect(hex, 28 + math.floor((y - 3) * 0.55), y, math.max(0, wide - 57 - 2 * math.floor((y - 3) * 0.55)), 1)
  end
  for _, x in ipairs({ 3, wide - 6 }) do
    for fold = 0, 2 do on:rect(fold % 2 == 0 and "8c2438" or "c23c4c", x + fold, 3, 1, high - 6) end
  end
  for line = 0, 1 do
    local floor = STAGE.top + STAGE.floor + line * STAGE.line
    on:rect(C.bright, 6, floor, wide - 12, 1)
    on:rect(PadPainter.shaded(hex, 0.36), 6, floor + 1, wide - 12, STAGE.deep - 1)
  end
  return on:image()
end

function WinsScreen:stage(region)
  local hex = region and TodayPainter.REGIONS[region].color or PLAIN
  self.stages[hex] = self.stages[hex] or stage(hex)
  return self.stages[hex]
end

function WinsScreen:drawChip(region, x, y)
  local look = TodayPainter.REGIONS[region]
  self.chips[region] = self.chips[region] or TodayPainter.chip(look.color)
  love.graphics.draw(self.chips[region], x, y)
  self.frame:middle(look.name, x, y - 2, CHIP.width, ink(look.ink, nil, true))
end

function WinsScreen:drawRight(text, x, y, look)
  self.frame.font.draw(text, x - self.frame.font.measure(text, look), y, look)
end

function WinsScreen:drawWins(view)
  self.pieces:drawList(LIST, #view.wins, view.cursor, function(index, y, right, isChosen)
    local win, look = view.wins[index], isChosen and INK.chosen or INK.name
    self.frame.font.draw(tostring(win.number), LIST.x + LIST.number, y + 1, look)
    if win.region then self:drawChip(win.region, LIST.x + LIST.chip, y + 2) end
    self:drawRight(win.time or "-", right - 3, y + 1, isChosen and INK.chosen or INK.note)
  end)
end

-- One of the team in its place, from 0, who moves.
function WinsScreen:drawMon(mon, place)
  local icon = self.engine.Pokemon.icon(tonumber(mon.species))
  if not icon then return end
  local x = STAGE.x + STAGE.left + place % 3 * STAGE.column
  local y = STAGE.y + STAGE.top + math.floor(place / 3) * STAGE.line
  local frame = math.floor(self.frame.age * FRAMES_A_SECOND) % icon.frames
  love.graphics.draw(icon.image, icon.quads[frame], x, y - 5)
  self.frame:middle("Lv" .. tostring(mon.level), x, y + STAGE.floor - 2, STAGE.column, INK.level)
end

-- "KANTO LEAGUE", or nothing when it is not known.
function WinsScreen.title(win)
  return win.region and TodayPainter.REGIONS[win.region].name .. " LEAGUE" or "POKéMON LEAGUE"
end

function WinsScreen.note(win)
  local day = win.day and ("%s %d, %d"):format(MONTHS[win.month], win.day, win.year)
  return day or win.time and "After " .. win.time or "Some time ago"
end

function WinsScreen:drawWin(win)
  love.graphics.draw(self:stage(win.region), STAGE.x, STAGE.y)
  for place = 0, 5 do
    local mon = win.team[place + 1]
    if mon and (tonumber(mon.species) or 0) ~= 0 then self:drawMon(mon, place) end
  end
  self.frame:middle(WinsScreen.title(win), STAGE.x, SAID.y, STAGE.width, INK.name)
  self.frame:middle(WinsScreen.note(win), STAGE.x, SAID.y + SAID.pitch, STAGE.width, INK.note)
end

function WinsScreen:drawNothing()
  self.frame:middle("No LEAGUE won yet.", S.x, 70, S.width, INK.name)
  self.frame:middle("Your first team of CHAMPIONS will be here.", S.x, 84, S.width, INK.note)
end

-- `view`: { wins, cursor }, as src/WinLog.lua's list() gives them.
function WinsScreen:draw(view)
  local win = view.wins[view.cursor]
  self.frame:draw(function()
    self.pieces:drawTitle("CHAMPION POSTER")
    if not win then
      self:drawNothing()
      return self.pieces:drawKeys({ { "B", "Back" } })
    end
    local count = view.wins[1].number
    self:drawRight(count .. (count == 1 and " WIN" or " WINS"), S.x + S.width - 6, S.y + 1, PadFrame.INK.time)
    self:drawWins(view)
    self:drawWin(win)
    self.pieces:drawKeys({ { "A", "Photo" }, { "B", "Back" } })
  end)
end

return WinsScreen
