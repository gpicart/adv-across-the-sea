-- Somebody where they live, for the PHONE's window: a piece of their own map
-- with them on it.  It is for the people who have no picture of battle.
local PhoneScene = {}
PhoneScene.__index = PhoneScene

local CELL = 16

-- `engine`: Tiles and OwSprites; `maps`: the game's maps by id.
function PhoneScene.new(engine, maps)
  return setmetatable({ engine = engine, maps = maps }, PhoneScene)
end

-- The piece of a map `width` by `height` round a cell, in pixels, without
-- going past the map's edges; a smaller map is in the middle.
function PhoneScene.camera(map, x, y, width, height)
  local function along(cell, size, cells)
    local spare = cells * CELL - size
    if spare < 0 then return math.floor(spare / 2) end
    return math.max(0, math.min(cell * CELL + CELL / 2 - math.floor(size / 2), spare))
  end
  return along(x, width, map.width), along(y - 0.5, height, map.height)
end

function PhoneScene:drawLayer(set, layout, image, quadOf, view)
  if not image then return end
  local tiles = self.engine.Tiles
  for y = math.floor(view.y / CELL), math.floor((view.y + view.height - 1) / CELL) do
    for x = math.floor(view.x / CELL), math.floor((view.x + view.width - 1) / CELL) do
      local slot = tiles.slotFor(set, layout:midAt(x, y))
      local quad = slot and quadOf(set, slot)
      if quad then love.graphics.draw(image, quad, x * CELL - view.x, y * CELL - view.y) end
    end
  end
end

-- `place`: { map, x, y, facing }; `sprite`: whoever is there, by number.
function PhoneScene:paint(place, sprite, width, height)
  local map, tiles = self.maps()[place.map], self.engine.Tiles
  local set = map and tiles.get(map.pair)
  if not (set and map.midLayout) then return end
  local view = { width = width, height = height }
  view.x, view.y = PhoneScene.camera(map, place.x, place.y, width, height)
  local canvas = love.graphics.newCanvas(width, height)
  canvas:setFilter("nearest", "nearest")
  love.graphics.push("all")
  love.graphics.reset()
  love.graphics.setCanvas(canvas)
  self:drawLayer(set, map.midLayout, set.image, tiles.quad, view)
  self.engine.OwSprites.draw(sprite, place.x * CELL, place.y * CELL, view.x, view.y, place.facing or "down", 0, false)
  self:drawLayer(set, map.midLayout, set.overImage, tiles.overQuad, view)
  love.graphics.pop()
  return canvas
end

return PhoneScene
