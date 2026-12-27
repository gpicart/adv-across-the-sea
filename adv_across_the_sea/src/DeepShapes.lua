-- What the rooms without a ground (src/DeepMaps.lua) are made of below: walls
-- and posts that are piles of slices, each a little smaller than the one
-- above it.
local folder = (...):gsub("[^.]+$", "")
local DeepView = require(folder .. "DeepView")
local Pixels = require(folder .. "Pixels")

local DeepShapes = {}

local THICK = 3 -- lines of a wall in each slice, so that no gap is seen

-- Slices of a post by half their width, up to `widest`.  `lights`: from which
-- share of the width on it has how much light, { { share, light }, ... }.
function DeepShapes.discs(widest, lights)
  local function lightAt(share)
    for _, one in ipairs(lights) do
      if share < one[1] then return one[2] * 255 end
    end
    return lights[#lights][2] * 255
  end
  local out = {}
  for half = 1, widest do
    out[half] = Pixels.image(half * 2 + 1, half * 2 + 1, function(c)
      for y = -half, half do
        for x = -half, half do
          local tone = lightAt((x + half) / (half * 2))
          if x * x + y * y <= (half + 0.3) ^ 2 then c:dot({ tone, tone, tone }, x + half, y + half) end
        end
      end
    end)
  end
  return out
end

local Walls = {}
Walls.__index = Walls

-- The four walls around `room` (x, y, w, h).  `tone(along, down)` is their
-- color at a point, `high` pixels down at most: they start again after it.
function DeepShapes.walls(room, high, tone)
  local long = math.max(room.w, room.h)
  local flat = Pixels.image(long, high, function(c)
    for y = 0, high - 1 do for x = 0, long - 1 do c:dot(tone(x, y), x, y) end end
  end)
  local tall = Pixels.image(high, long, function(c)
    for y = 0, high - 1 do for x = 0, long - 1 do c:dot(tone(x, y), y, x) end end
  end)
  return setmetatable({ room = room, high = high, flat = flat, tall = tall,
    quad = love.graphics.newQuad(0, 0, 1, 1, long, high) }, Walls)
end

-- Where the room's corners are seen: left, top, right and bottom.
function Walls:corners(view, size)
  local room = self.room
  local left, top = view:seen(size, room.x, room.y)
  local right, bottom = view:seen(size, room.x + room.w, room.y + room.h)
  return left, top, right, bottom
end

-- One slice, `down` pixels from their top, in the color that is set.
function Walls:draw(view, size, down)
  local g, room, quad, line = love.graphics, self.room, self.quad, math.floor(down) % self.high
  local left, top, right, bottom = self:corners(view, size)
  quad:setViewport(0, line, room.w, 1, self.flat:getDimensions())
  g.draw(self.flat, quad, left, top - THICK, 0, (right - left) / room.w, THICK)
  g.draw(self.flat, quad, left, bottom, 0, (right - left) / room.w, THICK)
  quad:setViewport(line, 0, 1, room.h, self.tall:getDimensions())
  g.draw(self.tall, quad, left - THICK, top, 0, THICK, (bottom - top) / room.h)
  g.draw(self.tall, quad, right, top, 0, THICK, (bottom - top) / room.h)
end

-- One slice of a post { x, y, half its width }, in the color that is set.
function DeepShapes.post(view, discs, post, size, more)
  local half = math.min(#discs, math.max(1, DeepView.round(post[3] * size)) + (more or 0))
  local x, y = view:seen(size, post[1], post[2])
  if x < -half or y < -half or x > view.w + half or y > view.h + half then return end
  love.graphics.draw(discs[half], x - half, y - half)
end

return DeepShapes
