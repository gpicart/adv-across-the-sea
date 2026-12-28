-- People blown away: a flash, the ground shakes, each flies off turning,
-- smaller and smaller, and far away something twinkles.  Under a roof, stones
-- fall where they went through.
local OverMap = require((...):gsub("[^.]+$", "") .. "OverMap")

local BlastOff = {}
BlastOff.__index = BlastOff

local CELL = 16
local FLASH, FLIGHT, LATER, SHAKE, TWINKLE, OVER = 0.18, 1.0, 0.12, 0.7, 1.45, 2.1 -- seconds
local UP, SMALL, TURNS = 150, 0.35, 1.5 -- how far, how small at the end, and how many times round
local STONES, FALL = 14, 170 -- how many, and pixels each second
local STONE = { { 0.42, 0.26, 0.29 }, { 0.58, 0.44, 0.42 }, { 0.80, 0.69, 0.58 } }
local STAR = { 1, 0.97, 0.75 }

-- `engine`: FieldSheets, FieldView, OwSprites, Audio, Player; `now()` the time
-- in seconds; `songs`: the sounds, { bang, fly, star }.
function BlastOff.new(engine, songs, now)
  return setmetatable({ engine = engine, songs = songs, now = now }, BlastOff)
end

-- `people`: { x, y, sprite }, by their cells; `done()` once it is over.
function BlastOff:start(people, done, isOutside)
  self.isOutside = isOutside
  self.people, self.done, self.since, self.played = people, done, self.now(), {}
  self:sound("bang")
end

function BlastOff:sound(name)
  if self.played[name] then return end
  self.played[name] = true
  self.engine.Audio.playSe(self.songs[name])
end

-- Where somebody is `time` seconds after the bang, and how big and how turned;
-- `side` is -1, 0 or 1.
function BlastOff.flight(time, side)
  local part = math.max(0, math.min(1, time / FLIGHT))
  local turned = part * TURNS * 2 * math.pi * (side < 0 and -1 or 1)
  return side * 34 * part, -UP * part * part, 1 - (1 - SMALL) * part, turned
end

function BlastOff:drawPerson(person, index, time, camX, camY)
  local sprite = self.engine.OwSprites.getDraw(person.sprite)
  if not sprite then return end
  local side = index - (#self.people + 1) / 2
  local x, y, size, turned = BlastOff.flight(time - FLASH - LATER * (index - 1), side)
  love.graphics.draw(sprite.image, sprite.quads[0],
    math.floor(person.x * CELL + CELL / 2 + x - camX),
    math.floor(person.y * CELL + CELL - sprite.height / 2 + y - camY),
    turned, size, size, sprite.width / 2, sprite.height / 2)
end

-- Each stone has a place and a moment of its own, always the same.
function BlastOff:drawStones(time, camX, camY)
  local middle, top = self.people[2] or self.people[1], self.engine.Player.cellY * CELL - 100
  for i = 1, STONES do
    local wait, fallen = 0.35 + (i * 37 % 50) / 100, (i * 53 % 60) + 50
    local y = (time - wait) * FALL
    if y > 0 and y < fallen + 40 then
      local size = 2 + i % 3
      love.graphics.setColor(STONE[i % #STONE + 1])
      love.graphics.rectangle("fill", math.floor(middle.x * CELL + 8 + (i * 29 % 84) - 42 - camX),
        math.floor(top + y - camY), size, size)
    end
  end
end

function BlastOff:drawStar(time, camX, camY)
  local part = (time - TWINKLE) / (OVER - TWINKLE)
  if part < 0 then return end
  self:sound("star")
  local arm = math.floor(math.sin(part * math.pi) * 7)
  local x = self.engine.Player.cellX * CELL + 58 - camX
  local y = self.engine.Player.cellY * CELL - 58 - camY
  love.graphics.setColor(STAR)
  love.graphics.rectangle("fill", x - arm, y, arm * 2 + 1, 1)
  love.graphics.rectangle("fill", x, y - arm, 1, arm * 2 + 1)
  if arm > 3 then love.graphics.rectangle("fill", x - 1, y - 1, 3, 3) end
end

function BlastOff:shake(time)
  local isShaking = time < SHAKE
  self.engine.FieldView.setCameraPanning(0, isShaking and math.floor(time * 30) % 2 * 4 - 2 or 0)
end

function BlastOff:finish()
  local done = self.done
  self.people, self.done = nil, nil
  self.engine.FieldView.setCameraPanning(0, 0)
  done()
end

function BlastOff:draw(camX, camY)
  if not self.people then return end
  local time = self.now() - self.since
  if time >= OVER then return self:finish() end
  self:shake(time)
  if time > FLASH then self:sound("fly") end
  love.graphics.setColor(1, 1, 1, 1)
  for i, person in ipairs(self.people) do self:drawPerson(person, i, time, camX, camY) end
  if not self.isOutside then self:drawStones(time, camX, camY) end
  self:drawStar(time, camX, camY)
  if time < FLASH then
    love.graphics.setColor(1, 1, 1, 1 - time / FLASH * 0.6)
    love.graphics.rectangle("fill", -CELL * 20, -CELL * 20, CELL * 60, CELL * 60)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

function BlastOff:install()
  OverMap.install(self.engine, function(camX, camY) self:draw(camX, camY) end)
end

return BlastOff
