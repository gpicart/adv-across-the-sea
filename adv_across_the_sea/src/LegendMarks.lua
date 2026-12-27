-- What the mapmaker's map has written on it afterwards: a pennant where each
-- legendary POKéMON is (src/LegendHunt.lua), and a card with the chosen one's.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local SeaChart = require(folder .. "SeaChart")

local LegendMarks = {}
LegendMarks.__index = LegendMarks

local function rgb(r, g, b) return { r, g, b } end
local INK, PAPER, SHADE = SeaChart.COLORS.ink, SeaChart.COLORS.pale, SeaChart.COLORS.paper
local WHITE, GREEN = rgb(255, 255, 255), rgb(56, 128, 72)

-- A pennant stands on the pixel under its pole; the marks of what is over lie
-- around theirs.
local PENNANT = { "ii.......", "ilaai....", "ilaaaai..", "ilaaaaaai", "ibaaaai..", "ibbai....", "ii.......",
  "ii.......", "ii.......", "ii......." }
local TICK = { "..iiiii..", ".ipppppi.", "ippppppgi", "ipppppggi", "igppggppi", "igggggppi", "ipggppppi",
  ".ipppppi.", "..iiiii.." }
local CROSS = { "..iiiii..", ".ipppppi.", "ipapppapi", "ippapappi", "ipppapppi", "ippapappi", "ipapppapi",
  ".ipppppi.", "..iiiii.." }
local LOOKS = {
  waits = { art = PENNANT, a = rgb(168, 72, 184), b = rgb(112, 40, 136), l = rgb(224, 152, 232) },
  roams = { art = PENNANT, a = rgb(240, 176, 40), b = rgb(192, 112, 24), l = rgb(255, 232, 136) },
  unseen = { art = PENNANT, a = rgb(248, 240, 224), b = rgb(192, 176, 152), l = WHITE },
  caught = { art = TICK, isOver = true, g = GREEN, p = PAPER },
  gone = { art = CROSS, isOver = true, a = INK, p = rgb(192, 176, 160) },
}
-- Its corner is the layout's of the sheet.
local CARD = { width = 114, height = 41, picture = 36, line = 12 }
local NOTES = { caught = "CAUGHT!", gone = "IT'S GONE FOR GOOD" }
local STEPS = { left = -1, up = -1, right = 1, down = 1, a = 1 }
local SWAY = 16 -- frames between one step of the chosen one and the next

-- `marks`: LegendHunt's.  It begins on the first one that can be caught.
function LegendMarks.new(engine, marks)
  local self = setmetatable({ engine = engine, marks = marks, at = 1, ticks = 0 }, LegendMarks)
  self.pixels = Pixels.new(SeaChart.WIDTH, SeaChart.HEIGHT, function(x, y, color)
    love.graphics.setColor(color[1] / 255, color[2] / 255, color[3] / 255, 1)
    love.graphics.rectangle("fill", x, y, 1, 1)
  end)
  for i = #marks, 1, -1 do
    if not LOOKS[marks[i].state].isOver then self.at = i end
  end
  return self
end

function LegendMarks:frame(input)
  self.ticks = self.ticks + 1
  for key, step in pairs(STEPS) do
    if input.new[key] then
      self.at = (self.at - 1 + step) % #self.marks + 1
      self.ticks = 0
      return self.engine.Kit.playSe("SE_SELECT")
    end
  end
end

-- In as many lines as the card needs.
function LegendMarks.wrap(text, width, measure)
  local lines = {}
  for word in text:gmatch("%S+") do
    local longer = lines[#lines] and lines[#lines] .. " " .. word
    if longer and measure(longer) <= width then lines[#lines] = longer else lines[#lines + 1] = word end
  end
  return lines
end

function LegendMarks:drawMark(one, isChosen)
  local look = LOOKS[one.state]
  local colors = { i = INK, a = look.a, b = look.b, l = look.l, g = look.g, p = look.p }
  if look.isOver then return self.pixels:stamp(look.art, colors, one.x - 4, one.y - 4) end
  local lift = isChosen and math.floor(self.ticks / SWAY) % 2 or 0
  self.pixels:stamp(look.art, colors, one.x - 1, one.y - #look.art + 1 - lift)
end

-- The corners around the chosen one.
function LegendMarks:drawCorners(one)
  local isOver = LOOKS[one.state].isOver
  local left, top = one.x - (isOver and 7 or 4), one.y - (isOver and 6 or 13)
  local right, bottom = one.x + (isOver and 7 or 10), one.y + (isOver and 6 or 3)
  for _, layer in ipairs({ { INK, 1 }, { WHITE, 0 } }) do
    for _, corner in ipairs({ { left, top, 1, 1 }, { right, top, -1, 1 }, { left, bottom, 1, -1 },
      { right, bottom, -1, -1 } }) do
      for step = 0, 3 do
        self.pixels:dot(layer[1], corner[1] + corner[3] * step + layer[2], corner[2] + layer[2])
        self.pixels:dot(layer[1], corner[1] + layer[2], corner[2] + corner[4] * step + layer[2])
      end
    end
  end
end

-- One that nobody has seen yet is only a shadow.
function LegendMarks:drawPicture(one, at)
  local icon = self.engine.Pokemon.icon(one.species)
  if not icon then return end
  local shade = one.state == "unseen" and 0.25 or 1
  love.graphics.setColor(shade, shade * 0.8, shade * 0.7, 1)
  if shade == 1 then love.graphics.setColor(1, 1, 1, 1) end
  local frame = math.floor(self.ticks / SWAY) % icon.frames
  love.graphics.draw(icon.image, icon.quads[LOOKS[one.state].isOver and 0 or frame], at.x + 2, at.y + 4)
end

-- `write(text, x, y, color)`.
function LegendMarks:drawCard(one, write)
  local pixels, font, at = self.pixels, self.engine.Font, SeaChart.layout.card
  pixels:box(INK, at.x, at.y, CARD.width, CARD.height)
  pixels:box(PAPER, at.x + 1, at.y + 1, CARD.width - 2, CARD.height - 2)
  pixels:box(SHADE, at.x + 1, at.y + CARD.height - 3, CARD.width - 2, 2)
  self:drawPicture(one, at)
  local lines = LegendMarks.wrap(NOTES[one.state] or one.place, CARD.width - CARD.picture - 1, font.measure)
  local x, y = at.x + CARD.picture, at.y + (#lines > 1 and 1 or 7)
  write(one.state == "unseen" and "? ? ?" or self.engine.Pokemon.name(one.species), x, y)
  for i, line in ipairs(lines) do
    write(line, x, y + i * CARD.line, one.state == "caught" and GREEN or nil)
  end
end

function LegendMarks:draw(write)
  for i, one in ipairs(self.marks) do
    if i ~= self.at then self:drawMark(one) end
  end
  local chosen = self.marks[self.at]
  self:drawMark(chosen, true)
  self:drawCorners(chosen)
  self:drawCard(chosen, write)
  love.graphics.setColor(1, 1, 1, 1)
end

return LegendMarks
