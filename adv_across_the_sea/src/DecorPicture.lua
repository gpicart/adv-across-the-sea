-- The picture of a decoration, for the shops that sell them: its icon, where
-- the game has one, or the thing itself as it stands in a SECRET BASE.
local DecorPicture = {}
DecorPicture.__index = DecorPicture

local ICONS, SIZE = "data/generated/gba/decorations/icons.rgba", 24
local BYTES = SIZE * SIZE * 4
local CELL = 16

-- `engine`: Dataset, Decorations, OwSprites and Tiles.
function DecorPicture.new(engine) return setmetatable({ engine = engine }, DecorPicture) end

-- One icon after another, and which of them have nothing on.
function DecorPicture:load()
  local bytes = self.engine.Dataset.cache():read(ICONS) or ""
  self.count, self.isBlank = math.floor(#bytes / BYTES), {}
  if self.count == 0 then return end
  for number = 0, self.count - 1 do
    self.isBlank[number] = not bytes:sub(number * BYTES + 1, (number + 1) * BYTES):find("[^%z]")
  end
  self.sheet = love.graphics.newImage(love.image.newImageData(SIZE, SIZE * self.count, "rgba8",
    bytes:sub(1, self.count * BYTES)))
  self.sheet:setFilter("nearest", "nearest")
end

-- A doll or a cushion is one of the people of the map.
function DecorPicture:drawSprite(thing, x, y)
  local sprite = self.engine.OwSprites.getDraw(thing.tiles[1])
  local quad = sprite and sprite.quads and sprite.quads[0]
  if not quad then return end
  love.graphics.draw(sprite.image, quad, x - sprite.width / 2, y - sprite.height / 2 - (sprite.lift or 0))
end

-- Anything else is a piece of the room.
function DecorPicture:drawBlocks(id, thing, x, y)
  local decor, tiles = self.engine.Decorations, self.engine.Tiles
  local room = tiles.get(decor.ICON_PAIR)
  if not room then return end
  local wide, high = decor.dims(id)
  for place = 0, wide * high - 1 do
    local tile = thing.tiles[place + 1] or 0
    local slot = tiles.slotFor(room, tile + decor.PRIMARY)
    local image = decor.layerType(tile) == 1 and room.midImage or room.overImage
    local quad = image and slot and tiles.quad(room, slot)
    if quad then
      love.graphics.draw(image, quad, x + (place % wide - wide / 2) * CELL,
        y + (math.floor(place / wide) - high / 2) * CELL)
    end
  end
end

-- Around `x` and `y`, its middle.
function DecorPicture:draw(id, x, y)
  if not self.count then self:load() end
  love.graphics.setColor(1, 1, 1, 1)
  if id < self.count and not self.isBlank[id] then
    local quad = love.graphics.newQuad(0, id * SIZE, SIZE, SIZE, self.sheet:getDimensions())
    return love.graphics.draw(self.sheet, quad, x - SIZE / 2, y - SIZE / 2)
  end
  local decor = self.engine.Decorations
  local thing = decor.info(id)
  if not thing then return end
  if thing.permission == decor.PERM.SPRITE then return self:drawSprite(thing, x, y) end
  self:drawBlocks(id, thing, x, y)
end

return DecorPicture
