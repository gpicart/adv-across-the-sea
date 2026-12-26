-- The box people talk in and the menus open in: the POKéPAD's paper with an
-- edge of bronze, painted once for each size.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local BoxPainter = {}
BoxPainter.__index = BoxPainter

local C, round = PadPainter.COLORS, PadPainter.round
local OUTLINE, PAPER, WAVE = "3c2c14", "fffaea", "f1e6c8"
local RADIUS, EDGE = 6, 3
-- The arrow that waits for a button, and how low it is in each of its steps.
local TIP = { colors = { r = "be2c2c", s = "dcccaa" }, rows = {
  "rrrrrrr.", ".rrrrrss", "..rrrss.", "...rss..", "....s..." } }
local BOUNCE = { 0, 1, 2, 1 }

function BoxPainter.new()
  return setmetatable({ boxes = {} }, BoxPainter)
end

-- Waves as those of the POKéPAD's page.
local function waves(on, width, height)
  for y = EDGE + 7, height - 8, 9 do
    for x = EDGE + 6, width - 16, 16 do
      on:rect(WAVE, x, y, 2, 1)
      on:rect(WAVE, x + 2, y - 1, 5, 1)
      on:rect(WAVE, x + 7, y, 2, 1)
    end
  end
end

local function paint(width, height)
  local on = PassPainter.new(width, height)
  for inset, hex in ipairs({ OUTLINE, C.brass, C.bronze, PAPER }) do
    local cut = inset - 1
    round(on, hex, cut, cut, width - cut * 2, height - cut * 2, RADIUS - cut)
  end
  on:rect(C.bright, RADIUS, 1, width - RADIUS * 2, 1)
  waves(on, width, height)
  return on:image()
end

function BoxPainter:draw(x, y, width, height)
  local key = width .. "x" .. height
  self.boxes[key] = self.boxes[key] or paint(width, height)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.boxes[key], x, y)
end

-- `x`, `y`: where the letter after the last one would go; `step` counts up.
function BoxPainter:drawTip(x, y, step)
  self.tip = self.tip or PadPainter.picture(TIP)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.tip, x + 2, y + 5 + BOUNCE[math.floor(tonumber(step) or 0) % #BOUNCE + 1])
end

return BoxPainter
