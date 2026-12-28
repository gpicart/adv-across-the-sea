-- A floor that gives way under the player: the ground shakes, the boards
-- break, whoever stands there sinks into the hole, and lands on the floor
-- below as the games do it.  Scripts call these as specials: the step `watch`
-- of src/OwnScripts.lua for the first three, and `drop` for the last.
local folder = (...):gsub("[^.]+$", "")
local BurnedWood = require(folder .. "BurnedWood")
local OverMap = require(folder .. "OverMap")

local HoleDrop = {}
HoleDrop.__index = HoleDrop

HoleDrop.NAMES = { "floorShakes", "boardsBreak", "playerSinks", "playerDrops" }
local GROUP, NUMBER, COLUMN, ROW = 0x8004, 0x8005, 0x8006, 0x8007 -- where `drop` goes
local SHAKE, PACE, SWAY = 50, 3, 2 -- frames, frames to each side, and pixels
local BREAK, SINK = 26, 24 -- frames
local PULL, WEIGHT = 0.14, 0.16 -- how much faster each frame, the player and a splinter
local EDGE = 14 -- the near edge of the hole, from the top of its cell
-- Each one's way at the start, its size, and its color.
local SPLINTERS = { { -0.9, -1.5, 4, 2, 2 }, { -0.5, -2.0, 3, 1, 1 }, { 0.2, -1.8, 2, 2, 3 }, { 0.6, -1.9, 4, 1, 1 },
  { 1.0, -1.4, 3, 2, 2 }, { -0.2, -1.2, 2, 1, 2 }, { 0.8, -1.0, 2, 1, 3 } }

-- `engine`: FieldSheets, FieldView, Flags, MapCatalog, Natives, OwSprites,
-- Player, Runtime, Space, Task and Warp.
function HoleDrop.new(engine) return setmetatable({ engine = engine }, HoleDrop) end

function HoleDrop:shake(frame)
  local side = math.floor(frame / PACE) % 2 * 2 - 1
  self.engine.FieldView.setCameraPanning(0, frame < SHAKE and side * SWAY or 0)
end

-- Runs `each(frame)` for so many frames, while the script waits.
function HoleDrop:during(ctx, scene, frames, each)
  local isOver = false
  self.scene, self.frame = scene, 0
  self.engine.Natives.awaitState(ctx, function() return isOver end)
  self.engine.Task.spawn(function()
    self.frame = self.frame + 1
    if each then each(self.frame) end
    if self.frame < frames then return false end
    self.scene, isOver = nil, true
    return true
  end)
  return false
end

-- To the floor below, by the engine's own fall.
function HoleDrop:drop(ctx)
  local engine = self.engine
  local function get(id) return engine.Flags.getVar(engine.Space.store, ctx, id) end
  local map = assert(engine.MapCatalog.mapIdFor(get(GROUP), get(NUMBER)), "no floor below")
  local isFalling = engine.Warp.startFall(engine.Runtime._mod, engine.Runtime._game, map, get(COLUMN), get(ROW),
    nil, nil, { prologue = false })
  if not isFalling then
    engine.Player.setVisible(true)
    return false
  end
  ctx.warpPending = true
  engine.Task.spawn(function()
    ctx.warpPending = engine.Warp.isBusy()
    return not ctx.warpPending
  end)
  return false
end

function HoleDrop:handlers()
  return {
    floorShakes = function(ctx)
      return self:during(ctx, "shakes", SHAKE, function(frame) self:shake(frame) end)
    end,
    boardsBreak = function(ctx) return self:during(ctx, "breaks", BREAK) end,
    playerSinks = function(ctx)
      self.engine.Player.setVisible(false)
      return self:during(ctx, "sinks", SINK)
    end,
    playerDrops = function(ctx) return self:drop(ctx) end,
  }
end

-- Where a splinter is after so many frames, from the middle of the hole.
function HoleDrop.flight(splinter, frame)
  return splinter[1] * frame, splinter[2] * frame + WEIGHT * frame * frame / 2
end

function HoleDrop:drawSplinters(x, y)
  for _, one in ipairs(SPLINTERS) do
    local across, down = HoleDrop.flight(one, self.frame)
    local color = BurnedWood.OLD[one[5]]
    love.graphics.setColor(color[1] / 255, color[2] / 255, color[3] / 255, 1)
    love.graphics.rectangle("fill", math.floor(x + 8 + across), math.floor(y + 8 + down), one[3], one[4])
  end
end

-- What is past the near edge of the hole is not seen.
function HoleDrop:drawSinking(x, y)
  local sprites, player = self.engine.OwSprites, self.engine.Player
  local picture = sprites.getDraw(sprites.playerGraphicsId(self.engine.Runtime._game))
  if not picture then return end
  local sunk = math.floor(PULL * self.frame * self.frame / 2)
  local seen = math.min(picture.height, picture.height - 16 + EDGE - sunk)
  if seen <= 0 then return end
  local frame, isFlipped = sprites.pose(picture, player.facing, 0, false, {})
  local left, top, width = picture.quads[frame]:getViewport()
  local quad = love.graphics.newQuad(left, top, width, seen, picture.image:getDimensions())
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(picture.image, quad, x + 8, y + 16 - picture.height + sunk, 0, isFlipped and -1 or 1, 1,
    picture.width / 2, 0)
end

function HoleDrop:draw(camX, camY)
  if self.scene ~= "breaks" and self.scene ~= "sinks" then return end
  local x, y = self.engine.Player.px - camX, self.engine.Player.py - camY
  if self.scene == "breaks" then self:drawSplinters(x, y) else self:drawSinking(x, y) end
  love.graphics.setColor(1, 1, 1, 1)
end

function HoleDrop:install()
  OverMap.install(self.engine, function(camX, camY) self:draw(camX, camY) end)
end

return HoleDrop
