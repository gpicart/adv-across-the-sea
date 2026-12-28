-- CELEBI at the shrine of ILEX FOREST, over the map: the light goes, small
-- lights come out of the trees, and it flies down round a beam to stand in the
-- air before the doors.  And the lights that are there before it comes.
local OverMap = require((...):gsub("[^.]+$", "") .. "OverMap")

local CelebiVisit = {}
CelebiVisit.__index = CelebiVisit

local DOOR = { x = 208, y = 372 } -- where it stands in the air, in pixels of the map
local BALL = { x = 208, y = 388 } -- the hollow
local COMES, DARKENS, FLIES, LANDS, GOES = 5, 1.2, 1.7, 4.2, 2.6 -- seconds
local TURNS, WIDE, HIGH = 2.5, 58, 150 -- of its way down
local LIGHTS, FIREFLIES, TRAIL = 34, 12, 9
local GOLDEN = 2.399963 -- an angle that never repeats itself
local TINTS = { { 0.78, 1, 0.6 }, { 1, 0.97, 0.7 }, { 0.56, 0.95, 0.8 } }
local DUSK = { 0.02, 0.09, 0.13, 0.5 }

-- `engine`: FieldSheets, FieldView, Player, OwSprites, Map, Audio; `own`:
-- map, sprite (CELEBI's number on the map), sounds { comes, lands },
-- isRestless(), isInShrine(), now() in seconds.
function CelebiVisit.new(engine, own)
  return setmetatable({ engine = engine, own = own }, CelebiVisit)
end

function CelebiVisit:play(name, done)
  self.scene, self.since, self.done, self.hasLanded = name, self.own.now(), done, false
  self.engine.Audio.playSe(self.own.sounds.comes)
end

function CelebiVisit:stop() self.scene = nil end

local function clamp(value) return math.max(0, math.min(1, value)) end
local function ease(part) return part * part * (3 - 2 * part) end

-- Where it is with `part` of its way down done.
function CelebiVisit.way(part)
  local left, angle = 1 - ease(part), part * TURNS * 2 * math.pi
  return DOOR.x + math.sin(angle) * WIDE * left,
    DOOR.y - HIGH * left * left + math.cos(angle) * WIDE * 0.35 * left
end

-- How dark it is, from 0 to 1, and how much of its way is done, after `time`.
function CelebiVisit.moment(name, time)
  if name == "comes" then return clamp(time / DARKENS), clamp((time - FLIES) / (LANDS - FLIES)) end
  return clamp((GOES - time) / DARKENS), 1 - clamp(time / (GOES - 0.6))
end

-- A light of the forest: a point that shines as a cross when it is bright.
local function spark(x, y, bright, tint)
  x, y = math.floor(x), math.floor(y)
  love.graphics.setColor(tint[1], tint[2], tint[3], clamp(bright) * 0.95)
  love.graphics.rectangle("fill", x, y, 1, 1)
  if bright > 0.45 then
    love.graphics.setColor(tint[1], tint[2], tint[3], clamp(bright - 0.25) * 0.6)
    love.graphics.rectangle("fill", x - 1, y, 3, 1)
    love.graphics.rectangle("fill", x, y - 1, 1, 3)
  end
  if bright > 0.85 then
    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.rectangle("fill", x, y, 1, 1)
    love.graphics.setColor(tint[1], tint[2], tint[3], 0.35)
    love.graphics.rectangle("fill", x - 2, y, 5, 1)
    love.graphics.rectangle("fill", x, y - 2, 1, 5)
  end
end

local function twinkle(time, index) return 0.55 + 0.45 * math.sin(time * 3.1 + index * GOLDEN * 2) end

-- Out of the trees and round the shrine; `near`: how close they have come.
local function lights(time, dark, near)
  for i = 1, LIGHTS do
    local angle = i * GOLDEN + time * (0.5 + i % 4 * 0.12)
    local far = 24 + i % 7 * 7 + (1 - near) * 70
    local rise = (time * (7 + i % 5) + i * 13) % 84
    spark(DOOR.x + math.cos(angle) * far, DOOR.y + 34 - rise + math.sin(angle) * far * 0.3,
      dark * twinkle(time, i) * math.sin(rise / 84 * math.pi), TINTS[i % #TINTS + 1])
  end
end

local function fireflies(time)
  for i = 1, FIREFLIES do
    local angle = i * GOLDEN
    spark(DOOR.x + math.cos(angle) * (22 + i * 4) + math.sin(time * 0.7 + i) * 7,
      DOOR.y + 8 + math.sin(angle) * 30 + math.sin(time * 0.9 + i * 2) * 5, twinkle(time * 0.6, i),
      TINTS[i % #TINTS + 1])
  end
end

local function beam(strength)
  local top = DOOR.y - 170
  love.graphics.setBlendMode("add")
  for half = 30, 6, -3 do
    love.graphics.setColor(0.5, 0.62, 0.36, strength * 0.075)
    love.graphics.polygon("fill", DOOR.x - half * 0.5, top, DOOR.x + half * 0.5, top, DOOR.x + half, DOOR.y + 22,
      DOOR.x - half, DOOR.y + 22)
  end
  love.graphics.setBlendMode("alpha")
end

-- The light that it carries.
local function glow(x, y, strength)
  love.graphics.setBlendMode("add")
  for radius = 24, 6, -3 do
    love.graphics.setColor(0.5, 0.72, 0.34, strength * 0.09)
    love.graphics.circle("fill", x, y, radius)
  end
  love.graphics.setBlendMode("alpha")
end

-- All round where it lands, `age` seconds after.
local function burst(age)
  if age < 0 or age > 0.8 then return end
  for i = 1, 16 do
    local angle, far = i * math.pi / 8, 8 + age * 62
    spark(DOOR.x + math.cos(angle) * far, DOOR.y - 6 + math.sin(angle) * far * 0.8, 1 - age / 0.8, TINTS[i % 3 + 1])
  end
end

function CelebiVisit:drawCelebi(part, time)
  local draw = self.engine.OwSprites.getDraw(self.own.sprite)
  if not draw or part <= 0 then return end
  for i = TRAIL, 1, -1 do
    local x, y = CelebiVisit.way(math.max(0, part - i * 0.022))
    if part < 1 then spark(x + i % 3 - 1, y - 6 + i, 1 - i / (TRAIL + 1), TINTS[i % 3 + 1]) end
  end
  local x, y = CelebiVisit.way(part)
  y = y + math.sin(time * 3.4) * 2
  glow(math.floor(x), math.floor(y) - 6, clamp(part * 5) * (0.85 + 0.15 * math.sin(time * 5)))
  love.graphics.setColor(1, 1, 1, clamp(part * 5))
  love.graphics.draw(draw.image, draw.quads[0], math.floor(x - draw.width / 2), math.floor(y - draw.height + 8))
end

-- Over all that is seen, and lighter the nearer to the shrine.
function CelebiVisit:drawDusk(dark)
  local view, player = self.engine.FieldView, self.engine.Player
  local wide, high = (view._viewW or 240) + 64, (view._viewH or 160) + 64
  love.graphics.setColor(DUSK[1], DUSK[2], DUSK[3], DUSK[4] * dark)
  love.graphics.rectangle("fill", player.px + 8 - wide / 2, player.py + 8 - high / 2, wide, high)
end

function CelebiVisit:drawScene(time)
  local dark, part = CelebiVisit.moment(self.scene, time)
  self:drawDusk(dark)
  beam(dark * (0.8 + 0.2 * math.sin(time * 2)))
  lights(time, dark, self.scene == "comes" and clamp(time / LANDS) or dark)
  self:drawCelebi(part, time)
  if self.scene == "comes" then burst(time - LANDS) end
end

function CelebiVisit:advance(time)
  if self.scene == "comes" and time >= LANDS and not self.hasLanded then
    self.hasLanded = true
    self.engine.Audio.playSe(self.own.sounds.lands)
  end
  if self.done and time >= (self.scene == "comes" and COMES or GOES) then
    local done = self.done
    self.done = nil
    if self.scene == "goes" then self:stop() end
    done()
  end
end

-- The BALL in its hollow, five pixels wide.
local function ball()
  love.graphics.setColor(0.16, 0.13, 0.22, 1)
  love.graphics.rectangle("fill", BALL.x - 2, BALL.y - 3, 5, 7)
  love.graphics.rectangle("fill", BALL.x - 3, BALL.y - 2, 7, 5)
  love.graphics.setColor(0.97, 0.81, 0.29, 1)
  love.graphics.rectangle("fill", BALL.x - 2, BALL.y - 2, 5, 2)
  love.graphics.setColor(0.8, 0.83, 0.9, 1)
  love.graphics.rectangle("fill", BALL.x - 2, BALL.y + 1, 5, 2)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.rectangle("fill", BALL.x, BALL.y, 1, 1)
end

function CelebiVisit:draw(camX, camY)
  if self.engine.Map.current ~= self.own.map then
    self.scene = nil
    return
  end
  love.graphics.push()
  love.graphics.translate(-math.floor(camX), -math.floor(camY))
  if self.own.isInShrine() then ball() end
  local now = self.own.now()
  if self.scene then
    self:drawScene(now - self.since)
    self:advance(now - self.since)
  elseif self.own.isRestless() then
    fireflies(now)
  end
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.pop()
end

function CelebiVisit:install()
  OverMap.install(self.engine, function(camX, camY) self:draw(camX, camY) end)
end

return CelebiVisit
