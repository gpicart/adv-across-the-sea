-- The letters of the first screen: three rows of pictures that
-- tools/boarding/draw.py makes, read as LOVE's image fonts.
local BoardingWords = {}

-- The same list, in the same order, as tools/boarding/draw.py's GLYPHS.
local GLYPHS = " ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,!?'-:%é"
local FILES = { big = "serif_big.png", serif = "serif.png", small = "small.png" }

-- `folder` is where the pictures are.  { big, serif, small }.
function BoardingWords.load(folder)
  local fonts = {}
  for name, file in pairs(FILES) do
    fonts[name] = love.graphics.newImageFont(folder .. "/" .. file, GLYPHS)
    fonts[name]:setFilter("nearest", "nearest")
  end
  return fonts
end

-- `words` in a colour; `centre` puts its middle at x instead of its left.
function BoardingWords.write(font, words, x, y, colour, centre)
  if centre then x = x - math.floor(font:getWidth(words) / 2) end
  love.graphics.setFont(font)
  love.graphics.setColor(colour)
  love.graphics.print(words, x, y)
end

return BoardingWords
