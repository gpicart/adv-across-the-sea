-- The postcard on the passport's last page: the two shores with the sea
-- between them, and the ship that comes and goes.  By day or by night, as it
-- is outside.
local PassPainter = require((...):gsub("[^.]+$", "") .. "PassPainter")

local PassPostcard = {}
PassPostcard.__index = PassPostcard

local color = PassPainter.color
local WIDTH, HEIGHT, HORIZON = 101, 50, 27
PassPostcard.WIDTH, PassPostcard.HEIGHT = WIDTH, HEIGHT
local MORNING, EVENING = 7, 19

local DAY = {
  sky = { "70a8e8", "98c8f0", "c8e4f8", "f8ecd0" }, sea = { "58b0e8", "4098e0", "3080d0" },
  kanto = { "389048", "80d060", "e8d898" }, hoenn = { "487858", "88b860", "e8d898" },
  light = { "fff8e0", 62, 20, 9 }, crater = "e05838",
  glint = color("d8f0f8", 0.8), smoke = color("f8f8f8", 0.7), hull = color("f8f8f8"), decks = color("d0d8e0"),
  keel = color("c83840"), funnel = color("e8b030"), window = color("384860"), wake = color("f8f8f8", 0.8),
}
local NIGHT = {
  sky = { "182458", "283878", "405090", "8078a8" }, sea = { "305888", "284878", "203c68" },
  kanto = { "183848", "285868", "506078" }, hoenn = { "183040", "284c58", "506078" },
  light = { "f8f0c8", 58, 9, 5 }, crater = "f07040", lamps = true,
  glint = color("a0b8e0", 0.5), smoke = color("7078a0", 0.6), hull = color("8890b8"), decks = color("6870a0"),
  keel = color("702848"), funnel = color("987838"), window = color("f8e080"), wake = color("a0b8e0", 0.7),
}
-- The ship, by part: x, y, width and height.
local SHIP = {
  hull = { { 0, 6, 26, 2 }, { 1, 8, 24, 1 } }, keel = { { 2, 9, 22, 2 } },
  decks = { { 5, 3, 16, 3 }, { 7, 1, 10, 2 } }, funnel = { { 12, -2, 3, 3 } },
  window = { { 7, 4, 2, 1 }, { 10, 4, 2, 1 }, { 13, 4, 2, 1 }, { 16, 4, 2, 1 } },
}
local PARTS = { "hull", "keel", "decks", "funnel", "window" }
local SHIP_WIDTH, PACE = 26, 5 -- pixels a second

local function hill(x, top, center, width) return top * math.exp(-((x - center) / width) ^ 2) end

local function kantosHills(x) return hill(x, 15, 6, 9) + hill(x, 11, 21, 6) + 4 * math.max(0, 1 - x / 34) end

-- Mt. Chimney, with its mouth open.
local function hoennsVolcano(x)
  local from = math.abs(x - 86)
  return math.max(from < 4 and 17 or 21 - from * 1.2, 5 * math.min(1, (x - 68) / 8), 0)
end

local function paint(look)
  local painter = PassPainter.new(WIDTH, HEIGHT)
  painter:bands(look.sky, 0, HORIZON)
  painter:bands(look.sea, HORIZON, HEIGHT - HORIZON)
  if look.lamps then
    for star = 0, 24 do painter:rect("d8d8e8", star * 37 % WIDTH, star * 11 % 18, 1, 1) end
  end
  painter:disc(unpack(look.light))
  painter:coast(look.kanto, 0, 34, HORIZON + 3, kantosHills)
  painter:coast(look.hoenn, 68, WIDTH - 1, HORIZON + 3, hoennsVolcano)
  painter:rect(look.crater, 83, 13, 7, 1)
  if look.lamps then
    for lamp = 0, 4 do
      painter:rect("f8d870", 3 + lamp * 6, HORIZON + lamp % 2, 1, 1)
      painter:rect("f8d870", 74 + lamp * 5, HORIZON + lamp % 2, 1, 1)
    end
  end
  return painter:image()
end

function PassPostcard.new()
  return setmetatable({ day = { look = DAY, image = paint(DAY) }, night = { look = NIGHT, image = paint(NIGHT) } },
    PassPostcard)
end

local function fill(rgb, x, y, width, height)
  love.graphics.setColor(rgb)
  love.graphics.rectangle("fill", math.floor(x), math.floor(y), width, height)
end

-- Where the ship is, and whether it goes east.
function PassPostcard.ship(time)
  local way = WIDTH - SHIP_WIDTH - 8
  local along = time * PACE % (way * 2)
  if along < way then return 4 + along, true end
  return 4 + way * 2 - along, false
end

local function drawShip(look, time)
  local x, east = PassPostcard.ship(time)
  local y = HORIZON + 4 + math.floor(math.sin(time * 2) * 0.6 + 0.5)
  for _, part in ipairs(PARTS) do
    for _, box in ipairs(SHIP[part]) do
      fill(look[part], x + (east and box[1] or SHIP_WIDTH - box[1] - box[3]), y + box[2], box[3], box[4])
    end
  end
  for foam = 0, 2 do
    fill(look.wake, east and x - 2 - foam * 3 or x + SHIP_WIDTH + foam * 3, y + 10 + foam % 2, 2, 1)
  end
end

local function drawAir(look, time)
  for i = 0, 13 do
    local x = (i * 29 + math.floor(time * 2) * (1 + i % 2)) % (WIDTH - 5)
    fill(look.glint, x, HORIZON + 5 + i * 7 % 17, 2 + i % 3, 1)
  end
  for puff = 0, 3 do
    local age = (time * 0.4 + puff) % 4
    fill(look.smoke, 86 + age * 2, 11 - age * 3, 1 + math.floor(age / 1.5), 1 + math.floor(age / 1.5))
  end
end

-- `time` in seconds, `hour` of the day.
function PassPostcard:draw(x, y, time, hour)
  local side = hour >= MORNING and hour < EVENING and self.day or self.night
  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(side.image, 0, 0)
  drawAir(side.look, time)
  drawShip(side.look, time)
  love.graphics.pop()
  love.graphics.setColor(1, 1, 1, 1)
end

return PassPostcard
