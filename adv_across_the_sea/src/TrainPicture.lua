-- The ride as it is seen: the layers of src/TrainScenery.lua, the MAGNET
-- TRAIN, and the player at one of its windows.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local TrainScenery = require(folder .. "TrainScenery")

local TrainPicture = {}
TrainPicture.__index = TrainPicture

local WIDTH, HEIGHT, TILE = 240, 160, TrainScenery.TILE
local LONG, HIGH, NOSE, BACK = 332, 41, 62, 9 -- the train's
local FLOATS = 3 -- how far over the rail
local WAY = 2592 -- how far the rail goes by in a ride, in whole stretches
local BEACHES = { 760, 1980 } -- along it, where the sea begins and ends
local SEAT = { x = 223, y = 8, w = 18, h = 14 } -- the player's window
local PANES = { 14, 60, 78, 96, 114, 132, 150, 192, 246, 264 } -- the others
local HEAD = 7 -- how far down the player is, so that only the head shows
local NIGHT = { 0.34, 0.38, 0.66 }

local INK, WHITE = { 40, 48, 80 }, { 255, 255, 255 }
local BODY = { { 255, 255, 255 }, { 232, 236, 248 }, { 192, 200, 224 }, { 144, 152, 192 } }
local BLUE = { { 88, 152, 232 }, { 48, 104, 200 }, { 32, 72, 152 } }
local GLASS = { { 176, 224, 248 }, { 72, 112, 176 }, { 40, 64, 120 } }
local RED, GLOW = { 224, 72, 64 }, { 255, 224, 144 }

-- Where the roof is at a column: the nose comes down to a point, and the back
-- is round.
local function roofAt(x)
  if x < BACK then return math.floor((1 - x / BACK) ^ 2 * BACK + 0.5) end
  local ahead = x - (LONG - NOSE)
  if ahead <= 0 then return 0 end
  return math.floor((ahead / NOSE) ^ 2.1 * (HIGH - 11) + 0.5)
end

local function toneAt(y, roof)
  local down = y - roof
  if y >= HIGH - 5 then return y == HIGH - 5 and BLUE[1] or y >= HIGH - 2 and BLUE[3] or BLUE[2] end
  if y == HIGH - 8 or y == HIGH - 7 then return RED end
  if down <= 2 then return BLUE[down == 1 and 1 or 2] end
  return down < 7 and BODY[1] or y < HIGH - 12 and BODY[2] or BODY[3]
end

local function body(p)
  for x = 0, LONG - 1 do
    local roof = roofAt(x)
    for y = roof, HIGH - 1 do
      local rim = y == roof or y == HIGH - 1 or x == 0 or x == LONG - 1 or roofAt(x + 1) > y or roofAt(x - 1) > y
      p:dot(rim and INK or toneAt(y, roof), x, y)
    end
  end
end

local function pane(p, x, y, w, h, glass)
  p:box(INK, x, y, w, h)
  p:box(glass[2], x + 1, y + 1, w - 2, h - 2)
  p:box(glass[1], x + 1, y + 1, w - 2, 2)
  for line = 1, w > h and h - 2 or 0 do p:box(glass[1], x + w - 3 - line, y + line, 2, 1) end
  p:box(glass[3], x + 1, y + h - 2, w - 2, 1)
end

-- Where one car ends and the next begins, with its door.
local function joint(p, x)
  p:box(INK, x, 1, 3, HIGH - 2)
  p:box(BODY[4], x + 1, 2, 1, HIGH - 4)
  p:box(BODY[4], x + 8, 8, 11, HIGH - 14)
  p:box(BODY[1], x + 9, 9, 9, HIGH - 16)
  pane(p, x + 10, 11, 7, 10, GLASS)
end

local LAMPS = { GLOW, { 248, 200, 112 }, { 216, 152, 88 } }

local function cockpit(p, glass)
  for x = LONG - 47, LONG - 25 do
    local top = roofAt(x) + 3
    p:box(INK, x, top, 1, 9)
    p:box(x % 9 < 3 and glass[1] or glass[2], x, top + 1, 1, 7)
  end
  p:box(GLOW, LONG - 13, HIGH - 11, 6, 2)
  p:box(WHITE, LONG - 11, HIGH - 11, 3, 1)
end

-- The train on the canvas `p`; `night`: its lights are on.
function TrainPicture.paint(p, night)
  local glass = night and LAMPS or GLASS
  body(p)
  for _, x in ipairs({ 34, 166 }) do joint(p, x) end
  for _, x in ipairs(PANES) do
    pane(p, x, 11, 14, 11, glass)
  end
  p:box(INK, SEAT.x - 1, SEAT.y - 1, SEAT.w + 2, SEAT.h + 2)
  p:box(glass[2], SEAT.x, SEAT.y, SEAT.w, SEAT.h)
  p:box(glass[1], SEAT.x, SEAT.y, SEAT.w, 2)
  cockpit(p, glass)
end

local function train(night)
  return Pixels.image(LONG, HIGH, function(p) TrainPicture.paint(p, night) end)
end

-- The parts of the train that shine at night.
local function litParts()
  local out = {}
  local function add(x, y, w, h)
    out[#out + 1] = { x = x, y = y, quad = love.graphics.newQuad(x, y, w, h, LONG, HIGH) }
  end
  for _, x in ipairs(PANES) do add(x + 1, 12, 12, 9) end
  add(SEAT.x, SEAT.y, SEAT.w, SEAT.h)
  for x = LONG - 47, LONG - 25 do add(x, roofAt(x) + 4, 1, 7) end
  add(LONG - 13, HIGH - 11, 6, 2)
  return out
end

-- `rider(x, y)` draws the player with their upper left corner there.
function TrainPicture.new(rider, night)
  return setmetatable({ rider = rider, night = night, sky = TrainScenery.sky(),
    clouds = TrainScenery.clouds(), far = TrainScenery.far(), lights = night and TrainScenery.lights(),
    land = TrainScenery.land(), rail = TrainScenery.rail(), sea = TrainScenery.ground(true),
    grass = TrainScenery.ground(false), train = train(night), lit = litParts() }, TrainPicture)
end

local function light(night) love.graphics.setColor(night and NIGHT or { 1, 1, 1 }) end

-- The rail and its ground, from `gone` on.
function TrainPicture:drawRail(gone)
  local first = math.floor(gone / TILE)
  for i = first, first + math.ceil(WIDTH / TILE) do
    local at, x = i * TILE, i * TILE - gone
    love.graphics.draw(at >= BEACHES[1] and at < BEACHES[2] and self.sea or self.grass, x, 0)
    love.graphics.draw(self.rail, x, 0)
  end
end

-- What holds the train: a light between it and the rail.
local function drawMagnets(x, y, ticks)
  local beat = 0.55 + 0.25 * math.sin(ticks / 5)
  love.graphics.setColor(0.55, 0.9, 1, beat)
  love.graphics.rectangle("fill", x + 4, y, LONG - 22, 2)
  love.graphics.setColor(1, 1, 1, beat)
  for i = 0, 11 do love.graphics.rectangle("fill", x + 10 + (i * 32 + ticks * 3) % (LONG - 40), y, 8, 1) end
end

-- `ahead`: how far from its place on the screen, forwards; `east`: whether it
-- goes to the right.
function TrainPicture:drawTrain(ahead, east, ticks)
  local y = TrainScenery.DECK - HIGH - FLOATS + (ticks % 40 < 20 and 0 or 1)
  local back = math.floor((WIDTH - SEAT.w) / 2 - SEAT.x + ahead)
  local left = east and back or WIDTH - back - LONG
  drawMagnets(left, TrainScenery.DECK - 3, ticks)
  light(self.night)
  love.graphics.draw(self.train, east and left or left + LONG, y, 0, east and 1 or -1, 1)
  if self.night then self:drawLights(left, y, east) end
  local seat = east and left + SEAT.x or left + LONG - SEAT.x - SEAT.w
  self:drawRider(seat, y + SEAT.y)
end

-- At night the windows are as bright as in the picture.
function TrainPicture:drawLights(left, y, east)
  love.graphics.setColor(1, 1, 1, 0.8)
  for _, lit in ipairs(self.lit) do
    love.graphics.draw(self.train, lit.quad, east and left + lit.x or left + LONG - lit.x, y + lit.y, 0,
      east and 1 or -1, 1)
  end
end

function TrainPicture:drawRider(x, y)
  local sx, sy, sw, sh = love.graphics.getScissor()
  love.graphics.intersectScissor(x, y, SEAT.w, SEAT.h)
  love.graphics.setColor(1, 1, 1, 1)
  self.rider(x + 1, y + HEAD)
  love.graphics.setScissor(sx, sy, sw, sh)
end

local STARS = 34

local function drawStars()
  for i = 1, STARS do
    local x, y = math.floor(Pixels.chance(i, 11) * WIDTH), math.floor(Pixels.chance(i, 12) ^ 1.5 * 44)
    love.graphics.setColor(1, 1, 0.9, i % 3 == 0 and 1 or 0.6)
    love.graphics.rectangle("fill", x, y, 1, 1)
  end
end

-- `at`: from 0, Goldenrod City, to 1, Saffron City.
function TrainPicture:draw(at, ahead, east, ticks)
  love.graphics.setColor(0, 0, 0, 1)
  love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
  light(self.night)
  love.graphics.draw(self.sky, 0, 0)
  if self.night then drawStars() end
  light(self.night)
  love.graphics.draw(self.clouds, 0, 0)
  love.graphics.draw(self.far, -math.floor(at * (TrainScenery.FAR - WIDTH)), 0)
  local along = -math.floor(at * (TrainScenery.LAND - WIDTH))
  love.graphics.draw(self.land, along, 0)
  love.graphics.setColor(1, 1, 1, 1)
  if self.lights then love.graphics.draw(self.lights, along, 0) end
  light(self.night)
  self:drawRail(math.floor(at * WAY))
  self:drawTrain(ahead, east, ticks)
  love.graphics.setColor(1, 1, 1, 1)
end

return TrainPicture
