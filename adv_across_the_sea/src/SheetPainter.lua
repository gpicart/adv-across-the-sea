-- Makes a sheet of a person walking out of pieces of other sheets, the ones
-- of the player's own imports.  A sheet is { width, height, pixels }: its
-- frames one under the other, four bytes a pixel.
--
-- A frame is a list of pieces, each drawn over the ones before it:
--
--   from, frame   the sheet and which of its frames
--   area          { x, y, width, height } taken from it; all of it if missing
--   move          { x, y } it is moved by
--   middle        true to put a narrow frame in the middle of a wide one
--   lean          { pivot, rise }: columns go up the further they are from the
--                 column `pivot`, up to `rise` pixels at the other end
--   colors        a function that changes a pixel's r, g, b
--   clear         { x, y, width, height } of what is drawn so far, taken out
--                 instead of drawing
local SheetPainter = {}

local EMPTY = "\0\0\0\0"
local LEAN_SPAN = 20 -- pixels between the two wheels

local function pixel(sheet, frame, x, y)
  if x < 0 or y < 0 or x >= sheet.width or y >= sheet.height then return EMPTY end
  local at = ((frame * sheet.height + y) * sheet.width + x) * 4
  local bytes = sheet.pixels:sub(at + 1, at + 4)
  return #bytes == 4 and bytes or EMPTY
end

local function recolored(bytes, colors)
  local r, g, b, a = bytes:byte(1, 4)
  r, g, b = colors(r, g, b)
  return string.char(r, g, b, a)
end

local function clear(canvas, width, area)
  for y = area[2], area[2] + area[4] - 1 do
    for x = area[1], area[1] + area[3] - 1 do canvas[y * width + x] = nil end
  end
end

-- How many pixels up the column `x` goes.
local function raised(lean, x)
  if not lean then return 0 end
  return math.floor(math.abs(x - lean[1]) / LEAN_SPAN * lean[2] + 0.5)
end

local function draw(canvas, width, height, piece, sheet)
  local area, move = piece.area or { 0, 0, sheet.width, sheet.height }, piece.move or { 0, 0 }
  local middle = piece.middle and (width - sheet.width) / 2 or 0
  for y = area[2], area[2] + area[4] - 1 do
    for x = area[1], area[1] + area[3] - 1 do
      local bytes = pixel(sheet, piece.frame, x, y)
      local toX, toY = x + move[1] + middle, y + move[2] - raised(piece.lean, x)
      if bytes:byte(4) > 0 and toX >= 0 and toX < width and toY >= 0 and toY < height then
        canvas[toY * width + toX] = piece.colors and recolored(bytes, piece.colors) or bytes
      end
    end
  end
end

-- The pixels of a sheet with those frames; `sheetOf(name)` finds a sheet.
function SheetPainter.paint(frames, width, height, sheetOf)
  local out = {}
  for _, pieces in ipairs(frames) do
    local canvas = {}
    for _, piece in ipairs(pieces) do
      if piece.clear then clear(canvas, width, piece.clear)
      else draw(canvas, width, height, piece, sheetOf(piece.from)) end
    end
    for at = 0, width * height - 1 do out[#out + 1] = canvas[at] or EMPTY end
  end
  return table.concat(out)
end

return SheetPainter
