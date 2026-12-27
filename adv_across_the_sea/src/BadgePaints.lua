-- The colours of the BADGES of Kanto and Hoenn for the passport
-- (src/PassPages.lua).  The games have theirs in grey: the shapes and their
-- shades are read from the player's own, and here is only which colours go
-- where.  Johto's are drawn whole in src/JohtoBadges.lua.
local BadgePaints = { SIZE = 16 }

local LINE = "302838"

-- A paint: what each grey of the games turns into, from the darkest.
local STONE = { "686878", "9898a8", "c8c8d4", "f8f8f8" }
local WATER = { "1860c8", "38a0f0", "70d8f8", "e8ffff" }
local GOLD = { "a06810", "e0a018", "f8d838", "fff8b0" }
local ORANGE = { "b03810", "e85810", "f88028", "ffd0a0" }
local RED = { "a01838", "d02840", "f04850", "ffb8b0" }
local MAGENTA = { "c040a8", "e060c8", "f890e8", "ffe0f8" }
local LEAF = { "188040", "38a850", "78d070", "d0f8b0" }
local LIME = { "609828", "90c838", "c0e860", "f4fcc8" }
local TEAL = { "288088", "50b8b0", "88e0d0", "e8fff8" }
local PINK = { "b83078", "d85898", "f890c0", "ffe0f0" }
local BRONZE = { "783848", "b86070", "e0b850", "f8e8a0" }
local BAR = { "783848", "786028", "e0b850", "f8e8a0" } -- the one across the STONE BADGE
local RUBY = { "a01838", "c02048", "e03068", "ffc0d0" }
local STEEL = { "585070", "f8e048", "f8e048", "fff8b0" } -- the DYNAMO BADGE's middle, lit in yellow

-- One of the RAINBOW BADGE's petals.
local function petal(dark, light, bright) return { dark, light, light, bright } end

-- A paint for the whole badge (`base`) and others for parts of it, each { x,
-- y, width, height, paint }, counted from 0: the last one there is the one.
-- With `fill`, what is clear there gets that colour.
BadgePaints.LISTS = {
  kanto = {
    { name = "BOULDER", base = STONE },
    { name = "CASCADE", base = WATER },
    { name = "THUNDER", base = GOLD, { 5, 4, 6, 7, ORANGE } },
    { name = "RAINBOW", base = STONE,
      { 2, 2, 5, 5, petal("c030b0", "f060d8", "ffc0f0") }, { 9, 2, 5, 5, petal("d86010", "f89030", "ffd8a8") },
      { 2, 9, 5, 5, petal("20a0b0", "48d8d8", "c8fff8") }, { 9, 9, 5, 5, petal("70b020", "a0e038", "e0f8a8") },
      { 6, 0, 4, 5, petal("b81838", "f03850", "ffb0b0") }, { 6, 11, 4, 5, petal("208828", "40c040", "b0f0a0") },
      { 0, 6, 4, 4, petal("2058d0", "4890f8", "b8d8ff") }, { 12, 6, 4, 4, petal("d8a010", "f8d830", "fff8b0") },
      { 5, 5, 6, 6, STONE } },
    { name = "SOUL", base = MAGENTA },
    { name = "MARSH", base = { "c85810", "f09020", "f8b830", "fff0a0" },
      { 5, 5, 6, 6, { "c85810", "f0b028", "f8e850", "fffcc0" } } },
    { name = "VOLCANO", base = RED, { 5, 7, 5, 5, { "f898b0", RED[2], RED[3], RED[4] } } },
    { name = "EARTH", base = LIME, { 0, 0, 9, 8, LEAF } },
  },
  hoenn = {
    { name = "STONE", base = BRONZE,
      { 11, 6, 5, 6, { BRONZE[1], "b08030", BRONZE[3], BRONZE[4] } },
      { 10, 1, 4, 5, { BRONZE[1], BRONZE[2], "e08890", "f8c8c0" } },
      { 9, 5, 1, 2, BAR }, { 8, 6, 1, 2, BAR }, { 7, 7, 1, 2, BAR }, { 6, 8, 1, 2, BAR } },
    { name = "KNUCKLE", base = { "1850a0", "2878d0", "48b0f0", "c8f0ff" },
      { 6, 9, 2, 1, ORANGE }, { 5, 10, 4, 3, ORANGE },
      { 6, 10, 1, 1, { ORANGE[1], ORANGE[2], "ffe0b0", ORANGE[4] } } },
    { name = "DYNAMO", base = GOLD, { 0, 0, 16, 7, TEAL },
      { 5, 6, 6, 4, STEEL }, { 6, 5, 4, 1, STEEL }, { 6, 10, 4, 1, STEEL },
      { 6, 6, 4, 2, { STEEL[1], "90e8d0", TEAL[3], TEAL[4] } } },
    { name = "HEAT", base = { "a02818", "d84020", "f06030", "ffc098" },
      { 8, 0, 8, 5, { "c06010", "f0a020", "f8c840", "fff4b0" } },
      { 5, 12, 2, 1, RUBY }, { 4, 13, 3, 2, RUBY }, { 5, 12, 1, 1, { RUBY[1], RUBY[2], "ffa8c0", RUBY[4] } } },
    { name = "BALANCE", base = { "585068", "786898", "9898b0", "d8d0e8" },
      { 3, 3, 2, 2, STONE }, { 11, 11, 2, 2, STONE } },
    { name = "FEATHER", base = { "7888c8", "90b8e8", "c8e8f8", "ffffff" },
      { 1, 1, 7, 8, { "7888c8", "a898e0", "dce0fc", "ffffff" } } },
    { name = "MIND", base = PINK, { 0, 9, 16, 7, { "c88010", "e8a820", "f8d848", "fff8b0" } },
      { 6, 5, 4, 4, PINK, fill = "d82078" }, { 7, 5, 1, 2, PINK, fill = "ff98c8" } },
    { name = "RAIN", base = WATER, { 4, 0, 8, 5, { "50a898", "80d0c0", "b8f4e0", "ffffff" } },
      { 4, 5, 8, 3, { "c878b0", "e098c8", "f8d0e8", "ffffff" } },
      { 0, 8, 8, 8, { "1048a0", "1858b8", "3088e0", "b8e8ff" } },
      { 8, 8, 8, 4, { "c878b0", "e098c8", "f8c8e8", "ffffff" } },
      { 8, 12, 8, 4, { "3890c8", "60b8e0", "a8e0f8", "ffffff" } } },
  },
}

local SHADES = { 0.25, 0.6, 0.77, 0.92 } -- from which grey on, and below the first is the line

local function shadeOf(grey)
  local shade = 0
  for i, from in ipairs(SHADES) do
    if grey >= from then shade = i end
  end
  return shade
end

local function isIn(part, x, y)
  return x >= part[1] and x < part[1] + part[3] and y >= part[2] and y < part[2] + part[4]
end

-- The colour of a badge at a pixel where the game's has `grey` (0 to 1; nil
-- where it is clear), or nil to leave it so.
function BadgePaints.at(badge, x, y, grey)
  local paint, fill = badge.base, nil
  for _, part in ipairs(badge) do
    if isIn(part, x, y) then paint, fill = part[5], part.fill end
  end
  if not grey then return fill end
  local shade = shadeOf(grey)
  return shade == 0 and LINE or paint[shade]
end

local function rgb(hex)
  local value = tonumber(hex, 16)
  return math.floor(value / 65536) / 255, math.floor(value / 256) % 256 / 255, value % 256 / 255
end

local function pixelsOf(image)
  local canvas = love.graphics.newCanvas(image:getDimensions())
  love.graphics.push("all")
  love.graphics.reset()
  love.graphics.setCanvas(canvas)
  love.graphics.setBlendMode("replace", "premultiplied")
  love.graphics.draw(image)
  love.graphics.pop()
  return canvas:newImageData()
end

-- A game's own sheet, one badge beside the other, in the colours of `region`.
function BadgePaints.paint(region, image)
  local list, size, data = BadgePaints.LISTS[region], BadgePaints.SIZE, pixelsOf(image)
  data:mapPixel(function(x, y, grey, _, _, alpha)
    local badge = list[math.floor(x / size) + 1]
    local hex = badge and BadgePaints.at(badge, x % size, y, alpha > 0 and grey or nil)
    if not hex then return 0, 0, 0, 0 end
    local r, g, b = rgb(hex)
    return r, g, b, 1
  end)
  local painted = love.graphics.newImage(data)
  painted:setFilter("nearest", "nearest")
  return painted
end

return BadgePaints
