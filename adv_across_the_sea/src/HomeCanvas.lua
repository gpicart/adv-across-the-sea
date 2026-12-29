-- What the drawings of a house of the player's share: the canvas of
-- src/Pixels.lua that takes a list of boxes, and their colours, from the light
-- to the shade.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local HomeCanvas = {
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

-- `draw(canvas)` leaves on it what the picture has.
function HomeCanvas.picture(width, height, draw)
  return Picture.draw(width, height, function(canvas)
    canvas.boxes = boxes
    draw(canvas)
  end)
end

return HomeCanvas
