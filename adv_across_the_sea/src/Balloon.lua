-- The way out under the sky: a balloon comes down beside the player, the three
-- jump into its basket and up they go, until BlastOff.lua's bang.  They fall
-- out of it, and the balloon goes off on its own, losing its air, to where
-- the stars shine.  It also brings them: down, out they jump, and it leaves.
local folder = (...):gsub("[^.]+$", "")
local Art = require(folder .. "BalloonArt")
local BlastOff = require(folder .. "BlastOff")
local OverMap = require(folder .. "OverMap")
local Pixels = require(folder .. "Pixels")

local Balloon = {}
Balloon.__index = Balloon

local CELL = 16
local COMES, HOP, NEXT, STAYS, RISES, LEAKS = 1.3, 0.4, 0.22, 0.25, 1.5, 1.1 -- seconds
local WIDTH = #Art.basket[1]
local ASIDE, HOVER = 76, 4 -- pixels from the player, all of it on the screen, and off the ground
local ABOVE, HIGH, JUMP = 170, 46, 20 -- from where it comes, up to where it goes, and how high they jump
local PLACES, FEET = { -9, 0, 9 }, { 2, 6, 2 } -- where each stands in the basket: MEOWTH on tiptoe
local FRONT = { 1, 3, 2 } -- the one in the middle is short, and goes in front
local DARK = 0.3

-- `engine`: FieldSheets, FieldView, OwSprites, Audio, Player; `now()` the time in
-- seconds; `songs`: the sounds, { comes, hop }.
function Balloon.new(engine, songs, now)
  return setmetatable({ engine = engine, songs = songs, now = now }, Balloon)
end

function Balloon.height() return #Art.back + #Art.basket end

-- When the last one is in, and when it blows up.
function Balloon.times(count)
  local aboard = COMES + NEXT * (count - 1) + HOP
  return aboard, aboard + STAYS + RISES
end

-- The middle of the basket's floor while it waits, on the side of the three
-- that is away from the player; -1 is on the left and 1 on the right.
function Balloon.sideFor(middle, player) return player.cellX > middle.x and -1 or 1 end

function Balloon.restFor(middle, player)
  local side = Balloon.sideFor(middle, player) * ASIDE
  return player.cellX * CELL + CELL / 2 + side, (math.max(middle.y, player.cellY) + 1) * CELL - HOVER
end

function Balloon:comeFor(people, done)
  self.people, self.done, self.since, self.played = people, done, self.now(), {}
  self.burst, self.brings = nil, nil
  self.restX, self.restY = Balloon.restFor(people[2] or people[1], self.engine.Player)
end

-- With them in it, to where each has to stand; `done()` once they do, while
-- the balloon goes up and away.  `frame` of each is the picture they jump with.
function Balloon:bring(people, done)
  self:comeFor(people, done)
  self.brings = true
  self:sound("comes", "comes")
end

-- `people`: { x, y, sprite }, by their cells, from left to right;
-- `done(people, far)` at the bang, with where each is in the air and the
-- { x, y } of the map where the balloon goes.
function Balloon:start(people, done)
  self:comeFor(people, done)
  local middle, player = people[2] or people[1], self.engine.Player
  self.far = OverMap.corner(self.engine, Balloon.sideFor(middle, player), BlastOff.MARGIN)
  self:sound("comes", "comes")
end

function Balloon:sound(moment, name)
  if self.played[moment] then return end
  self.played[moment] = true
  self.engine.Audio.playSe(self.songs[name])
end

-- The wind that brought it never ends by itself: it blows until the last of
-- them is where it was going, in the basket or on the ground.
function Balloon:calm()
  if self.played.calm then return end
  self.played.calm = true
  self.engine.Audio.stopSe(self.songs.comes)
end

local function part(time, from, length) return math.max(0, math.min(1, (time - from) / length)) end

-- How far above its rest it is, `time` seconds after the start.  `high`: up
-- to where it goes.
function Balloon.lift(time, count, high)
  local left = 1 - part(time, 0, COMES)
  local up = part(time, Balloon.times(count) + STAYS, RISES)
  return ABOVE * left * left + (high or HIGH) * up * up
end

function Balloon:liftAt(time) return Balloon.lift(time, #self.people, self.brings and ABOVE) end

function Balloon:place(time)
  local sway = math.floor(math.sin(time * 2.6) * 2 + 0.5)
  return self.restX + sway, math.floor(self.restY - self:liftAt(time))
end

-- Where the feet of one are: on the ground, in the air or in the basket.
function Balloon:feet(index, time)
  local person, x, y = self.people[index], self:place(time)
  local hop = part(time, COMES + NEXT * (index - 1), HOP)
  if self.brings then hop = 1 - hop end
  local fromX, fromY = person.x * CELL + CELL / 2, (person.y + 1) * CELL
  local toX, toY = x + PLACES[index], y - FEET[index]
  return fromX + (toX - fromX) * hop, fromY + (toY - fromY) * hop - math.sin(hop * math.pi) * JUMP, hop
end

local function paint(rows)
  return Pixels.image(WIDTH, #rows, function(pixels) pixels:stamp(rows, Art.colors, 0, 0) end)
end

function Balloon:pictures()
  self.images = self.images or { back = paint(Art.back), basket = paint(Art.basket) }
  return self.images
end

function Balloon:drawPerson(index, time, camX, camY)
  local sprite = self.engine.OwSprites.getDraw(self.people[index].sprite)
  if not sprite then return end
  local x, y = self:feet(index, time)
  love.graphics.draw(sprite.image, sprite.quads[self.people[index].frame or 0], math.floor(x - sprite.width / 2 - camX),
    math.floor(y - sprite.height - camY))
end

function Balloon:drawShadow(time, camX, camY)
  local near = 1 - math.min(1, self:liftAt(time) / ABOVE)
  love.graphics.setColor(0, 0, 0, DARK * near)
  love.graphics.ellipse("fill", self.restX - camX, self.restY + HOVER - 1 - camY, 6 + 9 * near, 2 + 2 * near)
  love.graphics.setColor(1, 1, 1, 1)
end

-- Its picture by the middle of the floor; `people()` draws whoever is inside,
-- behind the front of the basket.
function Balloon:drawPicture(people)
  local images, left = self:pictures(), -WIDTH / 2
  love.graphics.draw(images.back, left, -Balloon.height())
  if people then people() end
  love.graphics.draw(images.basket, left, -#Art.basket)
end

function Balloon:drawWhole(time, camX, camY)
  local x, y = self:place(time)
  local left, top = math.floor(x - camX), math.floor(y - camY)
  local function draw(isInside)
    for _, index in ipairs(self.brings and not self.done and {} or FRONT) do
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

-- How much of the way it has gone `time` seconds after the bang, how far off
-- that way, how big and how turned; nil once it is gone.
function Balloon.leak(time)
  local gone = time / LEAKS
  if gone >= 1 then return nil end
  return gone, math.sin(gone * 15) * 26 * (1 - gone), math.sin(gone * math.pi) * 36, 1 - 0.88 * gone,
    math.sin(gone * 15 + 1.5) * 0.9
end

function Balloon:drawLeak(camX, camY)
  local gone, offX, offY, size, turned = Balloon.leak(self.now() - self.burst)
  if not gone then
    self.people, self.burst = nil, nil
    return
  end
  love.graphics.push()
  love.graphics.translate(math.floor(self.airX + (self.far.x - self.airX) * gone + offX - camX),
    math.floor(self.airY + (self.far.y - self.airY) * gone + offY - camY))
  love.graphics.rotate(turned)
  love.graphics.scale(size)
  love.graphics.translate(0, Balloon.height() / 2)
  self:drawPicture()
  love.graphics.pop()
end

-- They are where they had to be: from now on the map draws them.
function Balloon:putDown()
  local done = self.done
  self.done = nil
  if done then done() end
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
  done(people, self.far)
end

function Balloon:draw(camX, camY)
  if not self.people then return end
  love.graphics.setColor(1, 1, 1, 1)
  if self.burst then return self:drawLeak(camX, camY) end
  local time = self.now() - self.since
  local aboard, bang = Balloon.times(#self.people)
  for i = 1, #self.people do
    if time >= COMES + NEXT * (i - 1) then self:sound(i, "hop") end
  end
  if time >= aboard then self:calm() end
  if self.brings and time >= aboard then self:putDown() end
  if self.brings and time >= bang then
    self.people = nil
    return
  end
  if time >= bang then
    self:blowUp(bang)
    return self:drawLeak(camX, camY)
  end
  self:drawShadow(time, camX, camY)
  self:drawWhole(time, camX, camY)
end

function Balloon:install()
  OverMap.install(self.engine, function(camX, camY) self:draw(camX, camY) end)
end

return Balloon
