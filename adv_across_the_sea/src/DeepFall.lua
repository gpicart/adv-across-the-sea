-- Who steps off what is walked in a room without a ground (src/HoleFloor.lua):
-- falls into the dark, turning around and smaller and smaller, and is then
-- back where one comes in.
local DeepFall = {}
DeepFall.__index = DeepFall

local PULL = 0.2 -- how much faster each frame
local TURN = 5 -- frames for each side
local SIDES = { "down", "left", "up", "right" }
local FEET = 14 -- from the top of a cell

-- The row of a place's `scenes` for its falls, back to x, y of its map.
function DeepFall.scene(floor, map, x, y)
  return { cells = floor:falls(), var = "GYM_FLOOR", is = 0, steps = {
    { "sound", "SE_FALL" },
    { "walk", "player", "wait", "wait", "wait" },
    { "go", map, x, y },
  } }
end

-- `engine`: Map, OwSprites, Player and Task; `floor` is that of `map`.
function DeepFall.new(engine, map, floor)
  return setmetatable({ engine = engine, map = map, floor = floor }, DeepFall)
end

function DeepFall:isOver()
  local player = self.engine.Player
  return self.engine.Map.current == self.map and not player.moving
    and self.floor:isHole(player.cellX, player.cellY)
end

-- Begins a fall when the player is where there is nothing.
function DeepFall:look()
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
function DeepFall:depth()
  return self.frames and PULL * self.frames * self.frames / 2
end

-- Draws the player at `size` with the feet where `view` sees them, and
-- `shade(size)` of the light.
function DeepFall:draw(view, size, shade)
  local sprites, player = self.engine.OwSprites, self.engine.Player
  local picture = sprites.getDraw(sprites.playerGraphicsId(view.game))
  if not picture then return end
  local side = SIDES[math.floor(self.frames / TURN) % #SIDES + 1]
  local frame, isFlipped = sprites.pose(picture, side, 0, false, {})
  local x, y = view:seen(size, player.px + 8, player.py + FEET)
  love.graphics.setColor(shade(size))
  love.graphics.draw(picture.image, picture.quads[frame], x, y, 0, isFlipped and -size or size, size,
    picture.width / 2, picture.height - 2)
end

return DeepFall
