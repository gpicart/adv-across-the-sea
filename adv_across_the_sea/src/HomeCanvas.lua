-- What the drawings of a house of the player's share: the canvas of
-- src/Pixels.lua that takes a list of boxes, and their colours, from the light
-- to the shade.
local folder = (...):gsub("[^.]+$", "")
local HomeHours = require(folder .. "HomeHours")
local Picture = require(folder .. "Picture")

local HomeCanvas = {
  WALL = 32, -- where the floor begins
  INK = { 82, 57, 66 }, WHITE = { 255, 255, 247 }, LINEN = { 214, 222, 239 }, RED = { 206, 82, 74 },
  BOARD = { { 247, 214, 156 }, { 239, 198, 132 }, { 214, 165, 107 }, { 181, 132, 90 } },
  OAK = { { 231, 173, 115 }, { 198, 132, 82 }, { 148, 90, 66 } },
  GOLD = { { 255, 231, 132 }, { 239, 189, 82 } },
  QUILT = { { 173, 231, 165 }, { 115, 198, 132 }, { 74, 156, 115 } },
}

-- Several boxes, { colour, x, y, w, h } each, from `left`, `top`.
local function boxes(canvas, list, left, top)
  for _, box in ipairs(list) do
    canvas:box(box[1], (left or 0) + box[2], (top or 0) + box[3], box[4], box[5])
  end
end

local BEAM_TOP = HomeCanvas.WALL + 12

-- What the sun or the moon paints on the boards under a window; `beam`: that
-- of src/HomeHours.lua.
function HomeCanvas.beam(c, x, tones, beam)
  for line = 0, 20 do
    local y = BEAM_TOP + line
    for column = 0, 27 do
      if column ~= 13 and column ~= 14 and line ~= 10 then
        c:dot(y % 8 == 7 and (beam[2] or tones[2]) or beam[1], x + column + math.floor(line / 2), y)
      end
    end
  end
end

-- Dots at { x, y } from `x`, as stars and the windows of a town.
function HomeCanvas.dots(c, ink, places, x)
  for _, at in ipairs(places) do c:dot(ink, x + at[1], at[2]) end
end

local MOON = { ".aa.", "aaaa", "aaaa", ".aa." }

function HomeCanvas.moon(c, x, y) c:stamp(MOON, { a = HomeHours.MOON }, x, y) end

-- The two panes of a window at `x`, between its curtains: at night they stay
-- as they are (src/HomeLight.lua).
function HomeCanvas.panes(c, x, y, high)
  c:light("light", x + 6, y, 10, high)
  c:light("light", x + 18, y, 10, high)
end

-- `draw(canvas)` leaves on it what the picture has.
function HomeCanvas.picture(width, height, draw)
  return Picture.draw(width, height, function(canvas)
    canvas.boxes = boxes
    draw(canvas)
  end)
end

return HomeCanvas
