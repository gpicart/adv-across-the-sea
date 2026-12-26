-- The POKéBLOCKs of the POKéPAD's CASE, one of each colour: a cube with a
-- shine, and a small one for the list.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local PokeblockPictures = {}
PokeblockPictures.__index = PokeblockPictures

local shaded = PadPainter.shaded
-- By the engine's number of the colour, from 1.
local COLORS = { "e04838", "4078e0", "f080b0", "48a848", "f0c830", "9850c0", "4848a0", "986038", "70c0f0", "888830",
  "9898a0", "383840", "f4f0e8", "e8b020" }
local HALF, HIGH = 14, 13 -- of the big one: half its width, and how high its sides are

function PokeblockPictures.new() return setmetatable({ big = {}, small = {} }, PokeblockPictures) end

function PokeblockPictures.colorOf(number) return COLORS[number] or COLORS[1] end

-- How far down the edge of the top is at each step from the middle.
local function slope(step) return math.floor(step / 2) end

local function sides(on, base)
  local left, right, edge = shaded(base, 0.82), shaded(base, 0.62), shaded(base, 0.4)
  for step = 0, HALF - 1 do
    local top = HALF - slope(step)
    on:rect(left, HALF - 1 - step, top, 1, HIGH)
    on:rect(right, HALF + step, top, 1, HIGH)
    on:rect(edge, HALF - 1 - step, top + HIGH, 1, 1)
    on:rect(edge, HALF + step, top + HIGH, 1, 1)
  end
  on:rect(edge, 0, HALF - slope(HALF - 1), 1, HIGH)
  on:rect(edge, HALF * 2 - 1, HALF - slope(HALF - 1), 1, HIGH)
end

local function lid(on, base)
  local light, edge = shaded(base, 1.1, 24), shaded(base, 0.4)
  for step = 0, HALF - 1 do
    local upper, lower = slope(step) + 1, HALF - slope(step)
    for _, x in ipairs({ HALF - 1 - step, HALF + step }) do
      on:rect(light, x, upper, 1, lower - upper)
      on:rect(edge, x, upper - 1, 1, 1)
    end
  end
end

local function shine(on, base)
  local bright = shaded(base, 1.2, 70)
  for step = 0, 5 do on:rect(bright, HALF - 7 + step, 7 - slope(step), 2, 1) end
  on:rect(bright, 2, HALF - 2, 1, 6)
  on:rect(bright, 3, HALF + 6, 1, 2)
end

local function big(base)
  local on = PassPainter.new(HALF * 2, HALF + HIGH + 1)
  sides(on, base)
  lid(on, base)
  shine(on, base)
  return on:image()
end

local function small(base)
  local on = PassPainter.new(9, 9)
  PadPainter.round(on, shaded(base, 0.4), 0, 0, 9, 9, 2)
  on:rect(shaded(base, 0.82), 1, 1, 7, 7)
  on:rect(shaded(base, 1.1, 24), 1, 1, 7, 4)
  on:rect(shaded(base, 1.2, 70), 2, 2, 2, 1)
  return on:image()
end

function PokeblockPictures:drawBig(number, x, y)
  self.big[number] = self.big[number] or big(PokeblockPictures.colorOf(number))
  love.graphics.draw(self.big[number], x, y)
end

function PokeblockPictures:drawSmall(number, x, y)
  self.small[number] = self.small[number] or small(PokeblockPictures.colorOf(number))
  love.graphics.draw(self.small[number], x, y)
end

return PokeblockPictures
