-- The picture in the bag of an item that is this mod's: letters, each a
-- colour, and a dot for nothing.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local ItemPicture = {}

local SIZE = 24

local function paint(rows, colors)
  local data = love.image.newImageData(SIZE, SIZE)
  Pixels.new(SIZE, SIZE, function(x, y, rgb)
    data:setPixel(x, y, rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  end):stamp(rows, colors, 0, 0)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

-- The bag draws what `make` gives for the item `number`.
function ItemPicture.wrapImage(engine, number, make)
  local draw, toNumber, image = engine.BagChrome.drawItemIcon, engine.ItemsData.toNumericId, nil
  function engine.BagChrome.drawItemIcon(id, x, y, rotation, ...)
    if (toNumber(id) or tonumber(id)) ~= number then return draw(id, x, y, rotation, ...) end
    image = image or make()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, x, y, rotation or 0, 1, 1, ...)
  end
end

-- As that, from `rows` of letters.
function ItemPicture.wrap(engine, number, rows, colors)
  ItemPicture.wrapImage(engine, number, function() return paint(rows, colors) end)
end

return ItemPicture
