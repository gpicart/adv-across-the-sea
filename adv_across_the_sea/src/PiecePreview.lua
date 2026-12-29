-- A decoration in the player's hand, over the room of theirs it goes in.
-- Emerald's screen draws it with the blocks of the map, and ours has those of
-- the pieces only once they are down: while it draws, the map's blocks are
-- those of the piece, with nothing behind.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local PiecePreview = {}
PiecePreview.__index = PiecePreview

local CELL = 16

-- `engine`: Decorations, DecorScreen and Tiles; `pieces`: src/PieceSheet.lua;
-- `pairHere()`: the name of the map's blocks, in a house.
function PiecePreview.new(engine, pieces, pairHere)
  return setmetatable({ engine = engine, pieces = pieces, pairHere = pairHere }, PiecePreview)
end

local function paint(data, layer, left)
  for at, color in pairs(layer) do
    local red, green, blue = Picture.rgb(color)
    data:setPixel(left + at % CELL, math.floor(at / CELL), red / 255, green / 255, blue / 255, 1)
  end
end

-- As the engine keeps a set of blocks (tileset_native.lua).
function PiecePreview:blocks(decor)
  if self.decor == decor then return self.kept end
  local rules = self.engine.Decorations
  local tiles = rules.info(decor).tiles
  local data, slots = love.image.newImageData(#tiles * CELL, CELL), {}
  for i, tile in ipairs(tiles) do
    local under, over = self.pieces:layers(tile)
    paint(data, under, (i - 1) * CELL)
    paint(data, over, (i - 1) * CELL)
    slots[tile + rules.PRIMARY] = i - 1
  end
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  self.decor, self.kept = decor, { image = image, midToSlot = slots, cols = #tiles, rows = 1, quads = {} }
  return self.kept
end

function PiecePreview:install()
  local screen, tiles, rules = self.engine.DecorScreen, self.engine.Tiles, self.engine.Decorations
  local draw = screen.draw
  function screen.draw(...)
    local here, decor = self.pairHere(), screen.mode and screen.mode.decor
    if not here or not decor or rules.isSprite(decor) then return draw(...) end
    local get = tiles.get
    function tiles.get(name) return name == here and self:blocks(decor) or get(name) end
    draw(...)
    tiles.get = get
  end
end

return PiecePreview
