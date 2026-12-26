-- How the choice of the region where the story begins looks
-- (src/RegionChoice.lua): each one's scenery, and its professor in it.  Who the
-- player is gets asked with the same picture (src/CharacterChoice.lua).
local RegionStrips = require((...):gsub("[^.]+$", "") .. "RegionStrips")

local RegionPicture = {}

local GROUND = 112 -- of the scenery, where they stand
local SHADOW = { wide = 22, high = 4 }

local function drawShadow(strip, open)
  love.graphics.setColor(0, 0, 0, 0.3 * open)
  love.graphics.ellipse("fill", strip.middle, RegionStrips.TOP + GROUND + strip.slide - 1, SHADOW.wide, SHADOW.high)
end

-- `view`: that of src/RegionStrips.lua; its `cards`: { name, picture(), feet },
-- how far down the picture the feet are.  `wider`: see RegionStrips.edges.
function RegionPicture.draw(font, view)
  local cards = view.cards
  local edges = RegionStrips.edges(view.open, 0, view.cursor, view.wider)
  RegionStrips.drawBack(view, cards, edges, function(i, strip, light)
    local picture = cards[i].picture()
    if not picture then return end
    drawShadow(strip, RegionStrips.ease(view.open[i]))
    RegionStrips.clip(picture, math.floor(strip.middle - picture:getWidth() / 2), GROUND - cards[i].feet, strip, light)
  end)
  RegionStrips.drawFrame(font, view, cards, edges)
end

return RegionPicture
