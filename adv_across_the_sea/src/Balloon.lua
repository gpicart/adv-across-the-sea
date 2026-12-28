-- The way out under the sky: a balloon comes down beside the player, the three
-- jump into its basket and up they go, until BlastOff.lua's bang.  They fall
-- out of it, and the balloon goes off on its own, losing its air.
local folder = (...):gsub("[^.]+$", "")
local Art = require(folder .. "BalloonArt")
local OverMap = require(folder .. "OverMap")
local Pixels = require(folder .. "Pixels")

local Balloon = {}
Balloon.__index = Balloon

local CELL = 16
local COMES, HOP, NEXT, STAYS, RISES, LEAKS = 1.3, 0.4, 0.22, 0.25, 1.5, 1.1 -- seconds
local WIDTH, ROPES = #Art.basket[1], 17 -- in pixels: enough for a head under the balloon
local ASIDE, HOVER = 4, 4 -- cells from the middle one, and pixels off the ground
local ABOVE, HIGH, JUMP = 170, 46, 20 -- from where it comes, up to where it goes, and how high they jump
local PLACES, FEET = { -9, 0, 9 }, { 7, 13, 7 } -- where each stands in the basket: MEOWTH on tiptoe
local FRONT = { 1, 3, 2 } -- the one in the middle is short, and goes in front
local DARK = 0.3

-- `engine`: FieldSheets, OwSprites, Audio, Player; `now()` the time in
-- seconds; `songs`: the sounds, { comes, hop }.
function Balloon.new(engine, songs, now)
  return setmetatable({ engine = engine, songs = songs, now = now }, Balloon)
end

function Balloon.height() return #Art.envelope + ROPES + #Art.basket end

-- When the last one is in, and when it blows up.
function Balloon.times(count)
  local aboard = COMES + NEXT * (count - 1) + HOP
  return aboard, aboard + STAYS + RISES
end

-- The middle of the basket's floor while it waits, on the side of the three
-- that is away from the player.
function Balloon.restFor(middle, player)
  local side = player.cellX > middle.x and -ASIDE or ASIDE
  return (middle.x + side) * CELL + CELL / 2, (math.max(middle.y, player.cellY) + 1) * CELL - HOVER
end

-- `people`: { x, y, sprite }, by their cells, from left to right;
-- `done(people)` at the bang, with where each is in the air.
function Balloon:start(people, done)
  self.people, self.done, self.since, self.played = people, done, self.now(), {}
  self.burst = nil
  self.restX, self.restY = Balloon.restFor(people[2] or people[1], self.engine.Player)
  self:sound("comes", "comes")
end

function Balloon:sound(moment, name)
  if self.played[moment] then return end
  self.played[moment] = true
  self.engine.Audio.playSe(self.songs[name])
end

local function part(time, from, length) return math.max(0, math.min(1, (time - from) / length)) end

-- How far above its rest it is, `time` seconds after the start.
function Balloon.lift(time, count)
  local left = 1 - part(time, 0, COMES)
  local up = part(time, Balloon.times(count) + STAYS, RISES)
  return ABOVE * left * left + HIGH * up * up
end

function Balloon:place(time)
  local sway = math.floor(math.sin(time * 2.6) * 2 + 0.5)
  return self.restX + sway, math.floor(self.restY - Balloon.lift(time, #self.people))
end

-- Where the feet of one are: on the ground, in the air or in the basket.
function Balloon:feet(index, time)
  local person, x, y = self.people[index], self:place(time)
  local hop = part(time, COMES + NEXT * (index - 1), HOP)
  local fromX, fromY = person.x * CELL + CELL / 2, (person.y + 1) * CELL
  local toX, toY = x + PLACES[index], y - FEET[index]
  return fromX + (toX - fromX) * hop, fromY + (toY - fromY) * hop - math.sin(hop * math.pi) * JUMP, hop
end

local function paint(rows, height)
  return Pixels.image(WIDTH, height or #rows, function(pixels)
    for y = 0, (height or 1) - 1, #rows do pixels:stamp(rows, Art.colors, 0, y) end
  end)
end

function Balloon:pictures()
  self.images = self.images
    or { envelope = paint(Art.envelope), ropes = paint(Art.ropes, ROPES), basket = paint(Art.basket) }
  return self.images
end

function Balloon:drawPerson(index, time, camX, camY)
  local sprite = self.engine.OwSprites.getDraw(self.people[index].sprite)
  if not sprite then return end
  local x, y = self:feet(index, time)
  love.graphics.draw(sprite.image, sprite.quads[0], math.floor(x - sprite.width / 2 - camX),
    math.floor(y - sprite.height - camY))
end

function Balloon:drawShadow(time, camX, camY)
  local near = 1 - math.min(1, Balloon.lift(time, #self.people) / ABOVE)
  love.graphics.setColor(0, 0, 0, DARK * near)
  love.graphics.ellipse("fill", self.restX - camX, self.restY + HOVER - 1 - camY, 6 + 9 * near, 2 + 2 * near)
  love.graphics.setColor(1, 1, 1, 1)
end

-- Its picture by the middle of the floor; `people()` draws whoever is inside,
-- behind the front of the basket.
function Balloon:drawPicture(people)
  local images, left = self:pictures(), -WIDTH / 2
  local basket = -#Art.basket
  love.graphics.draw(images.ropes, left, basket - ROPES)
  love.graphics.draw(images.envelope, left, basket - ROPES - #Art.envelope)
  if people then people() end
  love.graphics.draw(images.basket, left, basket)
end

function Balloon:drawWhole(time, camX, camY)
  local x, y = self:place(time)
  local left, top = math.floor(x - camX), math.floor(y - camY)
  local function draw(isInside)
    for _, index in ipairs(FRONT) do
      local _, _, hop = self:feet(index, time)
      if self.people[index] and (hop == 1) == isInside then self:drawPerson(index, time, camX, camY) end
    end
  end
  love.graphics.push()
  love.graphics.translate(left, top)
  self:drawPicture(function()
    love.graphics.translate(-left, -top)
    draw(true)
    love.graphics.translate(left, top)
  end)
  love.graphics.pop()
  draw(false)
end

-- Where it is `time` seconds after the bang, how big and how turned; nil once
-- it is gone.
function Balloon.leak(time)
  local gone = time / LEAKS
  if gone >= 1 then return nil end
  return math.sin(gone * 15) * 26 * (1 - gone) + gone * 70, math.sin(gone * math.pi) * 60 - 60 * gone,
    1 - 0.85 * gone, math.sin(gone * 15 + 1.5) * 0.9
end

function Balloon:drawLeak(camX, camY)
  local x, y, size, turned = Balloon.leak(self.now() - self.burst)
  if not x then
    self.people, self.burst = nil, nil
    return
  end
  love.graphics.push()
  love.graphics.translate(math.floor(self.airX + x - camX), math.floor(self.airY + y - camY))
  love.graphics.rotate(turned)
  love.graphics.scale(size)
  love.graphics.translate(0, Balloon.height() / 2)
  self:drawPicture()
  love.graphics.pop()
end

function Balloon:blowUp(time)
  local people, done = {}, self.done
  for i, person in ipairs(self.people) do
    local x, y = self:feet(i, time)
    people[i] = { x = (x - CELL / 2) / CELL, y = y / CELL - 1, sprite = person.sprite }
  end
  self.airX, self.airY = self:place(time)
  self.airY = self.airY - Balloon.height() / 2
  self.burst, self.done = self.now(), nil
  done(people)
end

function Balloon:draw(camX, camY)
  if not self.people then return end
  love.graphics.setColor(1, 1, 1, 1)
  if self.burst then return self:drawLeak(camX, camY) end
  local time = self.now() - self.since
  local _, bang = Balloon.times(#self.people)
  if time >= bang then
    self:blowUp(bang)
    return self:drawLeak(camX, camY)
  end
  for i = 1, #self.people do
    if time >= COMES + NEXT * (i - 1) then self:sound(i, "hop") end
  end
  self:drawShadow(time, camX, camY)
  self:drawWhole(time, camX, camY)
end

function Balloon:install()
  OverMap.install(self.engine, function(camX, camY) self:draw(camX, camY) end)
end

return Balloon
