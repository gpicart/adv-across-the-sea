-- People who fall out of the sky, turning, each on a cell: a bounce, some dust,
-- and there they are.
local OverMap = require((...):gsub("[^.]+$", "") .. "OverMap")

local Tumble = {}
Tumble.__index = Tumble

local CELL = 16
local FALL, LATER, BOUNCE, STAYS = 0.6, 0.14, 0.24, 0.35 -- seconds
local TURNS, HOP = 2, 7
local PUFFS = { { -1, 0.2 }, { -0.6, 0.6 }, { 0.6, 0.6 }, { 1, 0.2 } } -- which way each goes
local DUST = { 0.93, 0.9, 0.82 }

-- `engine`: FieldSheets, OwSprites, Player, Audio; `sound`: when one lands;
-- `now()`: in seconds.
function Tumble.new(engine, sound, now) return setmetatable({ engine = engine, sound = sound, now = now }, Tumble) end

-- `people`: { x, y, sprite, to = { x, y } }, by cells; `done()` when all are
-- on their feet.
function Tumble:start(people, done)
  self.people, self.done, self.since, self.landed = people, done, self.now(), {}
end

function Tumble.length(count) return FALL + LATER * (count - 1) + BOUNCE + STAYS end

-- Where one is `time` seconds after they are let go, in cells, how turned, and
-- how long ago they landed.
function Tumble.place(person, index, time)
  local own = time - LATER * (index - 1)
  local part = math.max(0, math.min(1, own / FALL))
  local bounce = math.max(0, math.min(1, (own - FALL) / BOUNCE))
  return person.x + (person.to.x - person.x) * part,
    person.y + (person.to.y - person.y) * part * part - math.sin(bounce * math.pi) * HOP / CELL,
    (1 - part) * TURNS * 2 * math.pi, own - FALL
end

local function drawDust(x, y, age)
  if age < 0 or age > STAYS then return end
  local part = age / STAYS
  love.graphics.setColor(DUST[1], DUST[2], DUST[3], 1 - part)
  for _, way in ipairs(PUFFS) do
    love.graphics.circle("fill", math.floor(x + way[1] * (5 + 11 * part)), math.floor(y - way[2] * 9 * part),
      3 - 2 * part)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

function Tumble:drawPerson(person, index, time, camX, camY)
  local sprite = self.engine.OwSprites.getDraw(person.sprite)
  if not sprite then return end
  local x, y, turned, age = Tumble.place(person, index, time)
  x, y = math.floor(x * CELL + CELL / 2 - camX), math.floor(y * CELL + CELL - camY)
  if age >= 0 and not self.landed[index] then
    self.landed[index] = true
    self.engine.Audio.playSe(self.sound)
  end
  drawDust(x, y, age)
  love.graphics.draw(sprite.image, sprite.quads[0], x, y - math.floor(sprite.height / 2), turned, 1, 1,
    sprite.width / 2, sprite.height / 2)
end

function Tumble:draw(camX, camY)
  if not self.people then return end
  local time = self.now() - self.since
  love.graphics.setColor(1, 1, 1, 1)
  for i, person in ipairs(self.people) do self:drawPerson(person, i, time, camX, camY) end
  if time < Tumble.length(#self.people) then return end
  local done = self.done
  self.people, self.done = nil, nil
  done()
end

function Tumble:install()
  OverMap.install(self.engine, function(camX, camY) self:draw(camX, camY) end)
end

return Tumble
