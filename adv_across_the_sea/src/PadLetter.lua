-- A letter as the game shows it, made small: the engine draws it once on a
-- picture of its own, which is then shrunk whole.
local PadLetter = {}
PadLetter.__index = PadLetter

local WIDTH, HEIGHT = 240, 160
local SAMPLES = 3 -- across and down, for each small pixel
local OWN = { "open", "_mail", "_design", "_hasText", "_lines", "_session", "_fade" }

-- `reader`: the engine's page of a letter; `width`: of the small one.
function PadLetter.new(reader, width)
  return setmetatable({ reader = reader, width = width, height = math.floor(width * HEIGHT / WIDTH), made = {} },
    PadLetter)
end

-- The engine's page draws the letter it was opened with: it is lent this one.
function PadLetter:drawWhole(letter, session)
  local reader, before = self.reader, {}
  for _, key in ipairs(OWN) do before[key] = reader[key] end
  local design, hasText = reader.designOf(letter)
  reader.open, reader._mail, reader._design, reader._hasText = true, letter, design, hasText
  reader._lines, reader._session, reader._fade = hasText and reader.lines(letter, design) or {}, session, 0
  local ok, why = pcall(reader.draw)
  for _, key in ipairs(OWN) do reader[key] = before[key] end
  if not ok then error(why, 0) end
end

function PadLetter:pixels(letter, session)
  local g = love.graphics
  local canvas = g.newCanvas(WIDTH, HEIGHT)
  g.push("all")
  g.reset()
  g.setCanvas(canvas)
  g.clear(0, 0, 0, 1)
  self:drawWhole(letter, session)
  g.pop()
  return canvas:newImageData()
end

-- The middle colour of what a small pixel covers.
local function blend(pixels, x, y, by)
  local red, green, blue = 0, 0, 0
  for step = 0, SAMPLES * SAMPLES - 1 do
    local across, down = step % SAMPLES, math.floor(step / SAMPLES)
    local r, g, b = pixels:getPixel(math.floor((x + (across + 0.5) / SAMPLES) * by),
      math.floor((y + (down + 0.5) / SAMPLES) * by))
    red, green, blue = red + r, green + g, blue + b
  end
  local all = SAMPLES * SAMPLES
  return red / all, green / all, blue / all, 1
end

function PadLetter:shrunk(letter, session)
  local pixels, by = self:pixels(letter, session), WIDTH / self.width
  local out = love.image.newImageData(self.width, self.height)
  out:mapPixel(function(x, y) return blend(pixels, x, y, by) end)
  local image = love.graphics.newImage(out)
  image:setFilter("nearest", "nearest")
  return image
end

function PadLetter:of(letter, session)
  local words = table.concat(letter.words or {}, " ")
  local key = table.concat({ letter.itemId or 0, tostring(letter.playerName), words }, "/")
  self.made[key] = self.made[key] or self:shrunk(letter, session)
  return self.made[key]
end

return PadLetter
