-- What the drawings of a house of the player's share: the canvas of
-- src/Pixels.lua that takes a list of boxes, and their colours, from the light
-- to the shade.
local folder = (...):gsub("[^.]+$", "")
local HomeHours = require(folder .. "HomeHours")
local Picture = require(folder .. "Picture")

local HomeCanvas = {
  WALL = 32, -- how high the wall of a room is
  INK = { 82, 57, 66 }, WHITE = { 255, 255, 247 }, LINEN = { 214, 222, 239 }, RED = { 206, 82, 74 },
  BOARD = { { 247, 214, 156 }, { 239, 198, 132 }, { 214, 165, 107 }, { 181, 132, 90 } },
  OAK = { { 231, 173, 115 }, { 198, 132, 82 }, { 148, 90, 66 } },
  GOLD = { { 255, 231, 132 }, { 239, 189, 82 } },
  -- Those of the house by the sea.
  PAINT = { { 255, 255, 247 }, { 222, 231, 239 }, { 165, 189, 214 } },
  SEA = { { 165, 214, 247 }, { 82, 156, 222 }, { 49, 107, 173 }, { 33, 66, 123 } },
  QUILT = { { 173, 231, 165 }, { 115, 198, 132 }, { 74, 156, 115 } },
}

-- Several boxes, { colour, x, y, w, h } each, from `left`, `top`.
local function boxes(canvas, list, left, top)
  for _, box in ipairs(list) do
    canvas:box(box[1], (left or 0) + box[2], (top or 0) + box[3], box[4], box[5])
  end
end

local BEAM_TOP = HomeCanvas.WALL + 12

-- The floor of a room, down to the dark before it: boards of 8 lines; each
-- row's ends are elsewhere, and some are lighter.
function HomeCanvas.floor(c, tones)
  for y = HomeCanvas.WALL, c.height - 17 do
    local row, line = math.floor(y / 8), y % 8
    local shift = row * 29 % 64
    for x = 0, c.width - 1 do
      local along = (x + shift) % 64
      local board = math.floor((x + shift) / 64) + row * 3
      local tone = board % 4 == 0 and 1 or 2
      if line == 7 or along == 0 then tone = 3 end
      if line == 0 and along > 1 then tone = 1 end
      if line == 4 and board % 3 == 1 and along > 14 and along < 24 + board % 3 * 8 then tone = 3 end
      c:dot(tones[tone], x, y)
    end
  end
  c:box(tones[4], 0, HomeCanvas.WALL, c.width, 2)
  c:box(tones[3], 0, HomeCanvas.WALL + 2, c.width, 2)
end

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
