-- The canvas on which the GYMs of Johto are drawn, as the games of the Game
-- Boy Advance do: few flat colours, a tile that repeats for each kind of
-- ground, no light of its own.  It is one of src/Pixels.lua that knows the
-- letters of its room (src/HoleFloor.lua) and what it has painted.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local GymRoom = setmetatable({}, { __index = Pixels })
GymRoom.__index = GymRoom

local CELL = 16
GymRoom.SHADE = { 0.8, 0.8, 0.86 }
GymRoom.DEEP_SHADE = { 0.72, 0.72, 0.76 }
GymRoom.GOLD = { { 255, 231, 132 }, { 239, 189, 82 }, { 173, 115, 57 } }
GymRoom.BLACK = { 0, 0, 0 }

function GymRoom.new(floor)
  local room = Pixels.new(floor.wide, floor.high)
  room.floor, room.pixels = floor, {}
  room.put = function(x, y, rgb) room.pixels[y * floor.wide + x] = Picture.color(rgb) end
  return setmetatable(room, GymRoom)
end

-- One of the `letters` of a string, not the outside.
function GymRoom:is(letters, x, y)
  local letter = self.floor:letter(x, y)
  return letter ~= "" and letters:find(letter, 1, true) ~= nil
end

-- Calls `each(x, y, left, top)` for the cells with one of `letters`.
function GymRoom:cells(letters, each)
  self.floor:cells(function(x, y, letter)
    if letters:find(letter, 1, true) then each(x, y, x * CELL, y * CELL) end
  end)
end

-- Fills those cells with what `colorAt(x, y)` says for each pixel.
function GymRoom:tiles(letters, colorAt)
  self:cells(letters, function(_, _, left, top)
    for y = top, top + CELL - 1 do
      for x = left, left + CELL - 1 do self:dot(colorAt(x, y), x, y) end
    end
  end)
end

-- Several boxes, { colour, x, y, w, h } each, from `left`, `top`.
function GymRoom:boxes(list, left, top)
  for _, box in ipairs(list) do
    self:box(box[1], (left or 0) + box[2], (top or 0) + box[3], box[4], box[5])
  end
end

function GymRoom:frame(rgb, x, y, w, h)
  self:box(rgb, x, y, w, 1)
  self:box(rgb, x, y + h - 1, w, 1)
  self:box(rgb, x, y, 1, h)
  self:box(rgb, x + w - 1, y, 1, h)
end

function GymRoom:oval(rgb, x, y, wide, high)
  for line = math.floor(y - high) - 1, math.floor(y + high) + 1 do
    for column = math.floor(x - wide) - 1, math.floor(x + wide) + 1 do
      local dx, dy = (column + 0.5 - x) / wide, (line + 0.5 - y) / high
      if dx * dx + dy * dy <= 1 then self:dot(rgb, column, line) end
    end
  end
end

-- Round things one in the other, the largest first: { colour, share of the
-- whole }.
function GymRoom:rings(x, y, wide, high, list)
  for _, ring in ipairs(list) do self:oval(ring[1], x, y, wide * ring[2], high * ring[2]) end
end

function GymRoom:line(rgb, x, y, toX, toY)
  local steps = math.floor(math.max(math.abs(toX - x), math.abs(toY - y), 1))
  for i = 0, steps do self:dot(rgb, x + (toX - x) * i / steps + 0.5, y + (toY - y) * i / steps + 0.5) end
end

-- A packed colour (src/Picture.lua) with `much` left of each of its tones.
function GymRoom.darker(color, much)
  local out = 0
  for i, share in ipairs(much) do
    local tone = math.floor(color / 32 ^ (i - 1)) % 32
    out = out + math.floor(math.floor(math.floor(tone * 255 / 31) * share) / 8) * 32 ^ (i - 1)
  end
  return out
end

-- What is there already, darker: `much` is left of each of its three tones.
function GymRoom:shade(x, y, w, h, much)
  much = much or GymRoom.SHADE
  for line = math.max(0, y), math.min(self.height, y + h) - 1 do
    for column = math.max(0, x), math.min(self.width, x + w) - 1 do
      local at = line * self.width + column
      self.pixels[at] = GymRoom.darker(self.pixels[at] or 0, much)
    end
  end
end

-- A stamp seen from the other side when `isTurned`.
function GymRoom:placed(rows, colors, x, y, isTurned)
  local out = {}
  for i, row in ipairs(rows) do out[i] = isTurned and row:reverse() or row end
  self:stamp(out, colors, x, y)
end

-- The line around what is walked (`letters`), the light on its upper left,
-- and `front(left, top, isFirst, isLast)` where it ends towards us.
function GymRoom:rims(letters, ink, light, front)
  self:cells(letters, function(x, y, left, top)
    local isFirst, isLast = not self:is(letters, x - 1, y), not self:is(letters, x + 1, y)
    if not self:is(letters, x, y - 1) then
      self:box(ink, left, top, CELL, 1)
      self:box(light, left, top + 1, CELL, 1)
    end
    if isFirst then
      self:box(ink, left, top, 1, CELL)
      self:box(light, left + 1, top + 1, 1, CELL - 1)
    end
    if isLast then self:box(ink, left + CELL - 1, top, 1, CELL) end
    if not self:is(letters, x, y + 1) then front(left, top + CELL, isFirst, isLast) end
  end)
end

-- A front of `bands`, { colour, line, how many, and from where and how wide if
-- not all of the cell }, `high` lines in all and closed in `ink` at its ends,
-- with `below` lines of its shadow.
function GymRoom:front(bands, ink, high, below, much)
  return function(left, top, isFirst, isLast)
    for _, band in ipairs(bands) do
      self:box(band[1], left + (band[4] or 0), top + band[2], band[5] or CELL, band[3])
    end
    if isFirst then self:box(ink, left, top, 1, high) end
    if isLast then self:box(ink, left + CELL - 1, top, 1, high) end
    self:shade(left, top + high, CELL, below, much)
  end
end

-- One of `count` for a cell, always the same.
function GymRoom.pick(x, y, count) return math.floor(Pixels.chance(x, y, 1) * count) end

local BUTTERFLY = { "ab.ba", "aakaa", ".bkb." }

-- `list`: { x, y, light, dark }.
function GymRoom:butterflies(list, ink)
  for _, one in ipairs(list) do self:stamp(BUTTERFLY, { a = one[3], b = one[4], k = ink }, one[1], one[2]) end
end

-- As src/Furniture.lua wants a room drawn whole by `draw(room)`.
function GymRoom.piece(floor, draw)
  return { high = #floor.rows, flat = true, worn = true, solid = floor:solids(), draw = function()
    local room = GymRoom.new(floor)
    draw(room)
    return { width = floor.wide, height = floor.high, pixels = room.pixels }
  end }
end

return GymRoom
