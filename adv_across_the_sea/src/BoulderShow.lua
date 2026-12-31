-- CHUCK shows how strong he is: he pulls at the boulder by his side until it
-- comes loose, and hurls it across the room, where it breaks to pieces.
-- Scripts call its two halves as specials, by the step `watch` of
-- src/OwnScripts.lua, with him and the boulder; what he shouts goes between.
local folder = (...):gsub("[^.]+$", "")
local OverMap = require(folder .. "OverMap")
local SceneFrames = require(folder .. "SceneFrames")

local BoulderShow = {}
BoulderShow.__index = BoulderShow

BoulderShow.NAMES = { "boulderPulled", "boulderThrown" }
local WHO, BOULDER = 0x8004, 0x8005 -- where the step says who they are
local CELL, HALF = 16, 8
local PULL = 40 -- frames of the first half
local AIM, FLIGHT, BREAK = 12, 20, 84 -- and of the second
BoulderShow.PULLED, BoulderShow.THROWN = PULL, AIM + FLIGHT + BREAK
BoulderShow.CRASH = AIM + FLIGHT
local GRIP = 10 -- frames before the boulder begins to give
local STRIDE = 7 -- which of his nine pictures has him with his feet apart, from the side
local LEAN, LUNGE = 1, 5 -- how far he leans to it, and goes after it as he throws, in pixels
local ARC = 9 -- how high it goes
local FAR = 30 -- from where it was to where it falls
local BACK = 4 -- how far he draws back with it before the throw
local QUARTER, TURN = math.pi / 2, 4 -- it turns by quarters, so many frames each
local SHAKE, PACE, SWAY = 34, 2, 4 -- frames, frames to each side, and pixels at first
local PIECE, WEIGHT, SPRING = 4, 0.17, 0.38 -- a piece's side, its fall each frame, and what a bounce leaves
local FADE = 22 -- frames at the end when what is left of it flickers
local PUFF = 26 -- frames that the dust lasts
local PUFFS = { { -1.0, 0.1, 5 }, { -0.7, 0.5, 6 }, { -0.2, 0.8, 7 }, { 0.3, 0.7, 6 }, { 0.8, 0.45, 6 },
  { 1.0, 0.1, 5 }, { 0, 0.15, 7 } } -- the way of each and its size
local DUST = { { 0.62, 0.58, 0.50 }, { 0.86, 0.82, 0.72 } } -- its shade and its light
local SHADOW = { 0.12, 0.10, 0.20, 0.35 }

-- `engine`: Audio, FieldSheets, FieldView, Flags, Natives, Objects, OwSprites,
-- Player, Space and Task; `sounds`: { pull, throw, breaks }.
function BoulderShow.new(engine, sounds)
  return setmetatable({ engine = engine, sounds = sounds }, BoulderShow)
end

local function tremble(frame) return math.floor(frame / 2) % 2 * 2 - 1 end

-- Where the middle of the boulder is in each frame of the first half, from
-- the middle of his cell; `side`: where it lay.
function BoulderShow.pull(frame, side)
  return side + (frame > GRIP and tremble(frame) or 0), 0
end

-- And in the second, until it breaks; then how many quarters it has turned.
function BoulderShow.throw(frame, side)
  if frame <= AIM then return side - BACK * math.sin(frame / AIM * QUARTER), 0, 0 end
  local part = math.min(1, (frame - AIM) / FLIGHT)
  return side - BACK + (FAR + BACK) * part, -math.sin(part * math.pi) * ARC, math.floor((frame - AIM) / TURN)
end

-- How far he is from his place as he throws: back with it, after it, and home.
function BoulderShow.body(frame)
  if frame <= AIM then return LEAN - BACK * math.sin(frame / AIM * QUARTER) end
  local after = frame - AIM
  if after <= FLIGHT then return math.min(LUNGE, LEAN - BACK + after * 1.6) end
  return math.max(0, LUNGE - (after - FLIGHT) / 2)
end

-- A piece of the boulder, by its place in the picture, so many frames after
-- it broke: how far it is from the middle, and how high.
function BoulderShow.flight(column, row, frame)
  local across = (column - 1.5) * 0.22 + ((column * 5 + row * 3) % 7 - 3) * 0.07
  local up = 2.5 - row * 0.45 + (column * 3 + row) % 4 * 0.16
  local x, high = (column - 1.5) * PIECE, (3 - row) * PIECE
  for _ = 1, frame do
    x, high, up = x + across, high + up, up - WEIGHT
    if high <= 0 then
      high, up, across = 0, -up * SPRING, across * 0.5
      if up < 0.35 then up, across = 0, 0 end
    end
  end
  return x, high
end

function BoulderShow:named(ctx, id)
  local engine = self.engine
  return assert(engine.Objects.find(engine.Flags.getVar(engine.Space.store, ctx, id)), "nobody is there")
end

function BoulderShow:sound(name) self.engine.Audio.playSe(self.sounds[name]) end

function BoulderShow:begin(ctx, scene)
  self.who, self.boulder = self:named(ctx, WHO), self:named(ctx, BOULDER)
  self.scene, self.frame, self.boulder.invisible = scene, 0, true
end

-- Where he stands in his cell, and with which picture; nothing: as always.
function BoulderShow:pose(across, frame)
  self.who.raiseX, self.who.customFrame = across and math.floor(across + 0.5), frame
end

function BoulderShow:pulled(ctx)
  self:begin(ctx, "pull")
  self:sound("pull")
  self:pose(LEAN, STRIDE)
  return SceneFrames.play(self.engine, ctx, BoulderShow.PULLED, function(frame) self.frame = frame end,
    function() self:hold() end)
end

-- It goes on trembling while he shouts.
function BoulderShow:hold()
  self.engine.Task.spawn(function()
    if self.scene == "pull" then self.frame = self.frame + 1 end
    return self.scene ~= "pull"
  end)
end

function BoulderShow:shake(frame)
  local left = 1 - frame / SHAKE
  local side = math.floor(frame / PACE) % 2 * 2 - 1
  self.engine.FieldView.setCameraPanning(0, left > 0 and math.ceil(SWAY * left) * side or 0)
end

function BoulderShow:thrown(ctx)
  self:begin(ctx, "throw")
  return SceneFrames.play(self.engine, ctx, BoulderShow.THROWN, function(frame)
    self.frame = frame
    local across = BoulderShow.body(frame)
    self:pose(across, across ~= 0 and STRIDE or nil)
    if frame == AIM then self:sound("throw") end
    if frame == BoulderShow.CRASH then self:sound("breaks") end
    if frame >= BoulderShow.CRASH then self:shake(frame - BoulderShow.CRASH) end
  end, function() self:finish() end)
end

function BoulderShow:finish()
  self:pose()
  self.scene = nil
end

function BoulderShow:handlers()
  return {
    boulderPulled = function(ctx) return self:pulled(ctx) end,
    boulderThrown = function(ctx) return self:thrown(ctx) end,
  }
end

local function drawShadow(x, y, high)
  local wide = math.max(4, 7 - math.floor(high / 12))
  love.graphics.setColor(SHADOW)
  love.graphics.rectangle("fill", x - wide, y + 5, wide * 2, 3)
  love.graphics.rectangle("fill", x - wide + 2, y + 4, wide * 2 - 4, 5)
  love.graphics.setColor(1, 1, 1, 1)
end

-- `x`, `y`: the middle of the cell on the ground that is under it.
local function drawWhole(picture, x, y, high, turned)
  love.graphics.draw(picture.image, picture.quads[0], x, y - high, turned * QUARTER, 1, 1, picture.width / 2,
    picture.height - HALF)
end

local function drawDust(x, y, frame)
  if frame > PUFF then return end
  local part = frame / PUFF
  for tone, color in ipairs(DUST) do
    love.graphics.setColor(color)
    for _, puff in ipairs(PUFFS) do
      local size = puff[3] * (1 - part * part) - (tone - 1) * 1.5
      if size > 0.5 then
        local reach = 6 + 18 * math.sqrt(part)
        love.graphics.circle("fill", math.floor(x + puff[1] * reach) - tone + 1,
          math.floor(y + 4 - puff[2] * reach) - tone + 1, size)
      end
    end
  end
  love.graphics.setColor(1, 1, 1, 1)
end

local function drawPieces(picture, x, y, frame)
  local left = BREAK - frame
  if left < FADE and left % 4 < 2 then return end
  local fromX, fromY = picture.quads[0]:getViewport()
  fromX, fromY = fromX + picture.width / 2 - HALF, fromY + picture.height - CELL
  for at = 0, 15 do
    local column, row = at % 4, math.floor(at / 4)
    local across, high = BoulderShow.flight(column, row, frame)
    local quad = love.graphics.newQuad(fromX + column * PIECE, fromY + row * PIECE, PIECE, PIECE,
      picture.image:getDimensions())
    love.graphics.draw(picture.image, quad, math.floor(x + across), math.floor(y + (at * 7) % 13 - high),
      high > 0 and math.floor(frame / 3 + at) % 4 * QUARTER or 0, 1, 1, PIECE / 2, PIECE / 2)
  end
end

function BoulderShow:draw(camX, camY)
  local picture = self.scene and self.engine.OwSprites.getDraw(self.boulder.graphicsId)
  if not picture then return end
  local x, y = self.who.cellX * CELL + HALF - camX, self.who.cellY * CELL + HALF - camY
  local side, after = (self.boulder.cellX - self.who.cellX) * CELL, self.frame - BoulderShow.CRASH
  love.graphics.setColor(1, 1, 1, 1)
  if self.scene == "throw" and after >= 0 then
    drawPieces(picture, x + side + FAR, y, after)
    drawDust(x + side + FAR, y, after)
    return
  end
  local across, down, turned = BoulderShow[self.scene](self.frame, side)
  if down < 0 then drawShadow(math.floor(x + across), y, -down) end
  drawWhole(picture, math.floor(x + across), y, math.floor(-down), turned or 0)
end

function BoulderShow:install()
  OverMap.install(self.engine, function(camX, camY) self:draw(camX, camY) end)
end

return BoulderShow
