-- What tells the player which book of the Pokedex is open and which others
-- there are: tabs over the list, like a binder's, and a strip under the map
-- of the AREA page.  A region's book also has a cover of its own colour.
local RegionDexTabs = {}

-- The list's panel starts under the tabs.
local LEFT, RIGHT, TOP, BOTTOM = 133, 237, 1, 14
local STRIP = { x = 0, y = 145, width = 96, height = 15 }

local INK = { 0.16, 0.16, 0.2 }
local PAPER, PAPER_SHADE = { 0.97, 0.94, 0.22 }, { 0.75, 0.71, 0.1 }
local SHUT, SHUT_INK = { 0.24, 0.27, 0.42 }, { 0.72, 0.76, 0.9 }
local SEA, SEA_LIGHT = { 0.17, 0.24, 0.45 }, { 0.38, 0.55, 0.78 }
local WHITE, CLEAR = { 1, 1, 1 }, { 0, 0, 0, 0 }

local function box(color, x, y, width, height)
  love.graphics.setColor(color)
  love.graphics.rectangle("fill", x, y, width, height)
  love.graphics.setColor(1, 1, 1, 1)
end

local function write(font, text, x, y, ink, shadow)
  font.draw(text, x, y, { font = "small", colors = { fg = ink, shadow = shadow or CLEAR, bg = CLEAR } })
end

local function drawTab(font, name, x, width, isOpen)
  local top = isOpen and TOP or TOP + 1
  box(INK, x, top + 1, width, BOTTOM - top)
  box(INK, x + 1, top, width - 2, 1)
  box(isOpen and PAPER or SHUT, x + 1, top + 1, width - 2, BOTTOM - top)
  local at = x + math.floor((width - font.measure(name, { font = "small" })) / 2)
  write(font, name, at, top, isOpen and INK or SHUT_INK, isOpen and PAPER_SHADE)
end

-- With four books, only the open one has room for its whole name.
local FEW, WHOLE, SHORT, LETTERS = 3, 38, 22, 3

-- `names` of the books in order, the open one by its place.
function RegionDexTabs.drawList(font, names, open)
  if #names > FEW then
    local x = LEFT + 1
    for at, name in ipairs(names) do
      local width = at == open and WHOLE or SHORT
      drawTab(font, at == open and name or name:sub(1, LETTERS), x, width - 1, at == open)
      x = x + width
    end
    return
  end
  local width = math.min(48, math.floor((RIGHT - LEFT) / #names))
  for at, name in ipairs(names) do
    drawTab(font, name, LEFT + 3 + (at - 1) * width, width - 2, at == open)
  end
end

-- Emerald writes HOENN beside its count with a picture: another region's
-- name goes in its place.
local HOENN_TILE = 160

function RegionDexTabs.rename(font, sprites, name)
  for _, sprite in ipairs(sprites) do
    if sprite.kind == "seen" and sprite.tile == HOENN_TILE then
      sprite.invisible = true
      write(font, name, sprite.x - sprite.w / 2, sprite.y - sprite.h / 2 + 1, WHITE, INK)
    end
  end
end

-- The name of the map, between the buttons that turn it when there are more.
function RegionDexTabs.drawArea(font, name, turns)
  local x, y, width, height = STRIP.x, STRIP.y, STRIP.width, STRIP.height
  box(SEA, x, y, width, height)
  box(SEA_LIGHT, x, y, width, 1)
  local at = x + math.floor((width - font.measure(name, { font = "small" })) / 2)
  write(font, name, at, y + 1, WHITE, INK)
  if not turns then return end
  write(font, "{L_BUTTON}", x + 2, y + 1, WHITE, INK)
  write(font, "{R_BUTTON}", x + width - 2 - font.measure("{R_BUTTON}", { font = "small" }), y + 1, WHITE, INK)
end

-- Emerald's cover is green: with its red and green changed over, what is
-- green turns red, or `gold` with both as high, and the rest stays.  Colours
-- are the console's: five bits each of red, green and blue.
local GOLD, BLUE = 0.88, 0.5 -- how much of its green and blue it keeps
function RegionDexTabs.cover(palette, name)
  local out = {}
  for index, color in pairs(palette) do
    local red, green, blue = color % 32, math.floor(color / 32) % 32, math.floor(color / 1024) % 32
    local isGreen = green > red and green > blue
    if isGreen and name == "gold" then
      out[index] = green + math.max(red, math.floor(green * GOLD)) * 32 + math.floor(math.min(red, blue) * BLUE) * 1024
    else
      out[index] = isGreen and color + (green - red) * (1 - 32) or color
    end
  end
  return out
end

return RegionDexTabs
