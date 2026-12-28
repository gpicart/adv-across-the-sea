-- People blown away: a flash, the ground shakes, each flies off turning,
-- smaller and smaller, to a corner of the screen, and something twinkles where
-- each is lost from sight.  Under a roof, stones fall where they went through.
local OverMap = require((...):gsub("[^.]+$", "") .. "OverMap")

local BlastOff = {}
BlastOff.__index = BlastOff

local CELL = 16
local FLASH, FLIGHT, LATER, SHAKE = 0.18, 1.0, 0.12, 0.7 -- seconds
local TWINKLE, SHINES, APART = 1.4, 0.9, 0.16 -- when the first one shines, how long, and until the next
local SMALL, TURNS = 0.2, 1.5 -- how small at the end, and how many times round
local UP, ASIDE = 150, 34 -- how far they go when the stars are their balloon's
local STONES, FALL = 14, 170 -- how many, and pixels each second
local STONE = { { 0.42, 0.26, 0.29 }, { 0.58, 0.44, 0.42 }, { 0.80, 0.69, 0.58 } }
local STAR = { 1, 0.97, 0.75 }
local STARS = { { -11, 4 }, { 1, -9 }, { 10, 7 } } -- around the place where they are lost from sight
BlastOff.MARGIN = 18 -- how far that place is from a corner of the screen

-- `engine`: FieldSheets, FieldView, OwSprites, Audio, Player; `now()` the time
-- in seconds; `songs`: the sounds, { bang, fly, star }.
function BlastOff.new(engine, songs, now)
  return setmetatable({ engine = engine, songs = songs, now = now }, BlastOff)
end

-- `people`: { x, y, sprite }, by their cells; `done()` once it is over; `sky`:
-- nil under a roof, else { balloon }: the { x, y } of the map where their
-- balloon is lost from sight, if they were in one; the stars are there then.
function BlastOff:start(people, done, sky)
  self.isOutside, self.balloon = sky ~= nil, sky and sky.balloon
  self.far = self.balloon or OverMap.corner(self.engine, 1, BlastOff.MARGIN)
  self.people, self.done, self.since, self.played = people, done, self.now(), {}
  self:sound("bang")
end

-- When all of it is over.
function BlastOff.length(count) return TWINKLE + SHINES + APART * (count - 1) end

function BlastOff:sound(name, moment)
  moment = moment or name
  if self.played[moment] then return end
  self.played[moment] = true
  self.engine.Audio.playSe(self.songs[name])
end

-- The way somebody at { x, y } of the map has ahead: to their own star or,
-- out of a balloon, up; `side` is -1, 0 or 1.
function BlastOff:way(index, side, x, y)
  if self.balloon then return { x = side * ASIDE, y = -UP } end
  return { x = self.far.x + STARS[index][1] - x, y = self.far.y + STARS[index][2] - y }
end

-- How far along `way` somebody is `time` seconds after the bang, how big and
-- how turned; nil once they are lost from sight.
function BlastOff.flight(time, side, way)
  local part = math.max(0, time / FLIGHT)
  if part >= 1 then return nil end
  local gone = part * part
  return way.x * gone, way.y * gone, 1 - (1 - SMALL) * part, part * TURNS * 2 * math.pi * (side < 0 and -1 or 1)
end

function BlastOff:drawPerson(person, index, time, camX, camY)
  local sprite = self.engine.OwSprites.getDraw(person.sprite)
  if not sprite then return end
  local side = index - (#self.people + 1) / 2
  local fromX, fromY = person.x * CELL + CELL / 2, person.y * CELL + CELL - sprite.height / 2
  local x, y, size, turned = BlastOff.flight(time - FLASH - LATER * (index - 1), side,
    self:way(index, side, fromX, fromY))
  if not x then return end
  love.graphics.draw(sprite.image, sprite.quads[0], math.floor(fromX + x - camX), math.floor(fromY + y - camY), turned,
    size, size, sprite.width / 2, sprite.height / 2)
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

function BlastOff:drawStar(index, time, camX, camY)
  local part = (time - TWINKLE - APART * (index - 1)) / SHINES
  if part < 0 or part >= 1 then return end
  self:sound("star", index)
  local arm = math.floor(math.sin(part * math.pi) * 6)
  local x = math.floor(self.far.x + STARS[index][1] - camX)
  local y = math.floor(self.far.y + STARS[index][2] - camY)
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
  if time >= BlastOff.length(#self.people) then return self:finish() end
  self:shake(time)
  if time > FLASH then self:sound("fly") end
  love.graphics.setColor(1, 1, 1, 1)
  for i, person in ipairs(self.people) do self:drawPerson(person, i, time, camX, camY) end
  if not self.isOutside then self:drawStones(time, camX, camY) end
  for i = 1, #self.people do self:drawStar(i, time, camX, camY) end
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
