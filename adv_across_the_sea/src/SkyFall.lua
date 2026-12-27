-- Who steps off the walks of Violet City's GYM (src/SkyGym.lua): falls into
-- the dark, turning around and smaller and smaller, and the lift brings the
-- player back up.
local folder = (...):gsub("[^.]+$", "")
local SkyGym = require(folder .. "SkyGym")

local SkyFall = {}
SkyFall.__index = SkyFall

local LIFT = { 11, 20 }
local PULL = 0.2 -- how much faster each frame
local TURN = 5 -- frames for each side
local SIDES = { "down", "left", "up", "right" }
local FEET = 14 -- from the top of a cell

SkyFall.STEPS = {
  { "sound", "SE_FALL" },
  { "walk", "player", "wait", "wait", "wait" },
  { "go", "JO_VIOLET_GYM", LIFT[1], LIFT[2] },
}

-- `engine`: Map, OwSprites, Player and Task; `map` is the GYM's.
function SkyFall.new(engine, map)
  local isHole = {}
  for _, cell in ipairs(SkyGym.falls()) do isHole[cell[1] .. "," .. cell[2]] = true end
  return setmetatable({ engine = engine, map = map, isHole = isHole }, SkyFall)
end

function SkyFall:isOver()
  local player = self.engine.Player
  return self.engine.Map.current == self.map and not player.moving
    and self.isHole[player.cellX .. "," .. player.cellY] == true
end

-- Begins a fall when the player is where there is nothing.
function SkyFall:look()
  if self.frames or not self:isOver() then return end
  self.frames = 0
  self.engine.Player.setVisible(false)
  self.engine.Task.spawn(function()
    self.frames = self.frames + 1
    if self:isOver() then return false end
    self.frames = nil
    self.engine.Player.setVisible(true)
    return true
  end)
end

-- How far down the player is, in pixels, or nil.
function SkyFall:depth()
  return self.frames and PULL * self.frames * self.frames / 2
end

-- Draws the player at `size` with the feet where `seen` says, and `shade`
-- what is left of the light there.
function SkyFall:draw(game, size, seen, shade)
  local sprites, player = self.engine.OwSprites, self.engine.Player
  local picture = sprites.getDraw(sprites.playerGraphicsId(game))
  if not picture then return end
  local side = SIDES[math.floor(self.frames / TURN) % #SIDES + 1]
  local frame, isFlipped = sprites.pose(picture, side, 0, false, {})
  local x, y = seen(size, player.px + 8, player.py + FEET)
  love.graphics.setColor(shade(size))
  love.graphics.draw(picture.image, picture.quads[frame], x, y, 0, isFlipped and -size or size, size,
    picture.width / 2, picture.height - 2)
end

return SkyFall
