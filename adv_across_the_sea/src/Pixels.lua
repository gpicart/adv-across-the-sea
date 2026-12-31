-- A small canvas for pixel art drawn by code: few colours, the light always
-- from the upper left, and a pattern of dots between one tone and the next.
local Pixels = {}
Pixels.__index = Pixels

-- Bayer's 4 by 4 pattern: from which share on a pixel takes the next tone.
local DOTS = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } }

local SOFT = 0.4 -- how much the dots mix the wide tones of a sky or a field

-- `put(x, y, rgb)` gets each pixel, counted from 0.
function Pixels.new(width, height, put)
  return setmetatable({ width = width, height = height, put = put }, Pixels)
end

-- What `draw(pixels)` leaves on a clear canvas, to be shown on the screen.
function Pixels.image(width, height, draw)
  local data = love.image.newImageData(width, height)
  draw(Pixels.new(width, height, function(x, y, rgb)
    data:setPixel(x, y, rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  end))
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

function Pixels:dot(rgb, x, y)
  x, y = math.floor(x), math.floor(y)
  if rgb and x >= 0 and y >= 0 and x < self.width and y < self.height then self.put(x, y, rgb) end
end

-- Something here shines at night: `kind` is one of those of src/NightLights.lua.
function Pixels:light(kind, x, y, w, h)
  self.lights = self.lights or {}
  self.lights[#self.lights + 1] = { kind = kind, x = x, y = y, w = w, h = h }
end

-- The leaves of a door, which was just drawn; `kind` is one of those of
-- src/DoorLeaves.lua.  Only src/Picture.lua keeps what they look like.
function Pixels:door(kind, x, y, w, h, behind)
  if not self.get then return end
  local seen = {}
  for at = 0, w * h - 1 do seen[at] = self.get(x + at % w, y + math.floor(at / w)) end
  self.doors = self.doors or {}
  self.doors[#self.doors + 1] = { kind = kind, x = x, y = y, w = w, h = h, seen = seen,
    behind = behind and behind.pixels }
end

function Pixels:box(rgb, x, y, w, h)
  for line = y, y + h - 1 do
    for column = x, x + w - 1 do self:dot(rgb, column, line) end
  end
end

-- One of `tones` for a value from 0 to 1.  `soft`: how much the dots mix two.
function Pixels.tone(tones, value, x, y, soft)
  local dots = (DOTS[y % 4 + 1][x % 4 + 1] + 0.5) / 16 - 0.5
  local at = math.floor(value * #tones + dots * (soft or 1)) + 1
  return tones[math.max(1, math.min(#tones, at))]
end

-- The same number from 0 to 1 every time.
function Pixels.chance(x, y, seed)
  local value = math.sin(x * 127.1 + y * 311.7 + (seed or 0) * 74.7) * 43758.5453
  return value - math.floor(value)
end

-- A line that goes up and down without a rule, from -1 to 1.
function Pixels.rough(x, seed, length)
  local total, size = 0, 1
  for octave = 1, 3 do
    local at = x / length * 2 ^ (octave - 1)
    local from, share = math.floor(at), at - math.floor(at)
    local a, b = Pixels.chance(from, octave, seed), Pixels.chance(from + 1, octave, seed)
    total = total + (a + (b - a) * share * share * (3 - 2 * share) - 0.5) * size
    size = size / 2
  end
  return total * 8 / 7
end

-- From one tone to the next downwards.
function Pixels:sky(tones, y, h)
  for line = y, y + h - 1 do
    for x = 0, self.width - 1 do self:dot(Pixels.tone(tones, (line - y) / h, x, line, SOFT), x, line) end
  end
end

-- How much light a round thing gets at a pixel, from 0 to 1; nil outside.
local function lightAt(balls, x, y)
  local nearest, light = -1, nil
  for _, ball in ipairs(balls) do
    local dx, dy, r = x - ball[1], y - ball[2], ball[3]
    local depth = r * r - dx * dx - dy * dy
    if depth >= 0 and depth > nearest then
      nearest = depth
      light = 0.5 * math.sqrt(depth) / r + 0.45 - 0.35 * dx / r - 0.5 * dy / r
    end
  end
  return light and math.max(0, math.min(0.999, light))
end

-- Clouds and treetops: balls { x, y, radius } in one, the first tone the
-- darkest.  `opts`: `edge` its outline, `floor` where it is cut, `leaves` how
-- uneven it is.
function Pixels:balls(tones, balls, opts)
  local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
  for _, ball in ipairs(balls) do
    left, right = math.min(left, ball[1] - ball[3]), math.max(right, ball[1] + ball[3])
    top, bottom = math.min(top, ball[2] - ball[3]), math.max(bottom, ball[2] + ball[3])
  end
  for y = math.floor(top), math.min(opts.floor or bottom, math.ceil(bottom)) do
    for x = math.floor(left), math.ceil(right) do
      local light = lightAt(balls, x, y)
      if light then
        local rim = not (lightAt(balls, x + 1, y) and lightAt(balls, x - 1, y) and lightAt(balls, x, y + 1)
          and lightAt(balls, x, y - 1))
        light = light + (Pixels.chance(math.floor(x / 2), y, 3) - 0.5) * (opts.leaves or 0)
        self:dot(rim and opts.edge or Pixels.tone(tones, light, x, y, opts.soft), x, y)
      end
    end
  end
end

-- Ground to the bottom under a rough edge; `opts`: height, length, seed, edge
-- (the colour of its first line) and depth (over how many lines it darkens).
function Pixels:ground(tones, y, opts)
  for x = 0, self.width - 1 do
    local top = math.floor(y + opts.height * Pixels.rough(x, opts.seed, opts.length) + 0.5)
    self:dot(opts.edge, x, top)
    for line = top + (opts.edge and 1 or 0), self.height - 1 do
      self:dot(Pixels.tone(tones, (line - top) / opts.depth, x, line, SOFT), x, line)
    end
  end
end

-- A mountain with a side in the light and one in the shade.  `opts`: x and y
-- of its top, `flat` half the width of it, foot, slope, seed, `light` and
-- `shade` tones, `edge`, and `cap` { light, shade, height } of snow or fire.
function Pixels:mountain(opts)
  for y = opts.y, opts.foot do
    local down = y - opts.y
    local half = opts.flat + down * opts.slope * (0.75 + 0.45 * down / (opts.foot - opts.y))
    local left = math.floor(opts.x - half + 3 * Pixels.rough(y, opts.seed, 9))
    local right = math.floor(opts.x + half + 3 * Pixels.rough(y, opts.seed + 1, 9))
    local ridge = opts.x + down * 0.18 + 9 * Pixels.rough(y, opts.seed + 2, 13) * math.min(1, down / 8)
    for x = left, right do
      local lit = x < ridge + 5 * Pixels.rough(x + y, opts.seed + 3, 7)
      -- Gullies that run down from the top.
      local fold = Pixels.rough((x - opts.x) / (half + 6) * 60, opts.seed + 4, 7) * 0.5 + 0.5
      local cap = opts.cap
      local capped = cap and down < cap.height + 14 * Pixels.rough((x - opts.x) * 1.0, opts.seed + 5, 6)
      local tones = capped and (lit and cap.light or cap.shade) or (lit and opts.light or opts.shade)
      local rim = x == left or x == right or down == 0
      self:dot(rim and opts.edge or Pixels.tone(tones, fold, x, y, 0.6), x, y)
    end
  end
end

-- A picture written with letters, each a colour of `colors`.
function Pixels:stamp(rows, colors, x, y)
  for line, row in ipairs(rows) do
    for column = 1, #row do self:dot(colors[row:sub(column, column)], x + column - 1, y + line - 1) end
  end
end

return Pixels
