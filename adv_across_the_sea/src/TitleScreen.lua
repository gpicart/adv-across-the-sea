-- The title screen with the name of this adventure.  Emerald's own goes on
-- running under it, so its song, its buttons (START, and the ones that delete
-- the save or set the clock) and its way back to the opening film are the
-- engine's; only what is drawn changes.
local FOLDER = (...):gsub("[^.]+$", "")
local Picture = require(FOLDER .. "Picture")
local TitleTimes = require(FOLDER .. "TitleTimes")

local TitleScreen = {}

local FADE_STEPS = 16 -- of a fade, on a Game Boy Advance
local WHITE = 0x7FFF

-- How far Emerald's title is into a fade, from 0 to 1, and to what colour.
-- Before its first one the screen is white.
function TitleScreen.fade(title)
  local palette = title.m.ppu.palette
  if title.phase == "init" and not palette:fadeActive() then return 1, WHITE end
  return palette.y / FADE_STEPS, palette.blendColor
end

-- The frame since which START is listened to, nil before.
local function readySince(title)
  if title.phase == "phase3" and not title.seaReady then title.seaReady = title.frames or 0 end
  return title.seaReady
end

-- `Title` is the engine's title_rse, and `newPainter` makes a
-- src/TitlePainter.lua the first time the title is seen.
function TitleScreen.install(Title, newPainter)
  local original, painter = Title.new, nil
  function Title.new(...)
    local title = original(...)
    painter = painter or newPainter()
    function title:draw()
      painter:draw(TitleTimes.at(self.frames or 0, readySince(self)))
      local amount, color = TitleScreen.fade(self)
      local r, g, b = Picture.rgb(color)
      painter.veil(amount, r / 255, g / 255, b / 255)
    end
    return title
  end
end

return TitleScreen
