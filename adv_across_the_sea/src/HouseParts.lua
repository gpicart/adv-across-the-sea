-- The pieces Johto's houses are drawn with, on a canvas of src/Pixels.lua:
-- tiled roofs with the corners turned up, white walls between posts, windows
-- of paper and doors with a cloth over them.  Tones go from the light to the
-- shade.
local HouseParts = {}

local INK = { 58, 49, 66 }
local WOOD = { { 206, 156, 107 }, { 165, 115, 74 }, { 123, 82, 57 }, { 82, 57, 49 } }
local PLASTER = { { 255, 247, 231 }, { 239, 226, 203 }, { 206, 189, 165 } }
local STONE = { { 214, 214, 214 }, { 173, 173, 181 }, { 123, 123, 140 } }
local GOLD = { { 255, 231, 132 }, { 222, 173, 66 }, { 156, 107, 41 } }
local LAMP = { { 239, 115, 82 }, { 206, 66, 57 }, { 140, 41, 49 } }
local PAPER, LIT, SCREEN = { 255, 251, 239 }, { 255, 239, 181 }, { 247, 222, 165 }

HouseParts.INK, HouseParts.WOOD, HouseParts.STONE, HouseParts.GOLD = INK, WOOD, STONE, GOLD
HouseParts.LAMP, HouseParts.PLASTER = LAMP, PLASTER
HouseParts.TEAL = { { 165, 231, 222 }, { 90, 189, 189 }, { 49, 140, 156 }, { 33, 90, 115 } }
HouseParts.INDIGO = { { 123, 148, 214 }, { 66, 82, 156 }, { 41, 49, 99 } }
HouseParts.CRIMSON = { { 239, 132, 115 }, { 189, 57, 66 }, { 123, 33, 49 } }

local function round(value) return math.floor(value + 0.5) end

-- One pixel of the tiles: `edge` from the nearest side, `rise` from the eaves,
-- `down` from 0 at the top to 1.
local function tile(tones, column, y, edge, rise, down)
  if edge.at == 0 or rise == 0 then return INK end
  local middle = column == 1 or column == 2
  if rise == 1 then return middle and tones[1] or tones[4] end
  if rise == 2 then return middle and tones[4] or tones[3] end
  if edge.at <= 2 then return edge.left and tones[edge.at] or edge.at == 1 and tones[4] or tones[2] end
  if y % 4 == 0 then return ({ [0] = tones[3], tones[3], tones[2], tones[4] })[column] end
  return ({ [0] = tones[3], tones[2], down < 0.55 and tones[1] or tones[2], tones[3] })[column]
end

local function ridge(c, tones, x, y, w, high)
  c:box(INK, x, y, w, high + 1)
  c:box(tones[1], x + 1, y + 1, w - 2, 1)
  c:box(tones[3], x + 1, y + 2, w - 2, high - 2)
  for column = x + 3, x + w - 4, 4 do c:dot(tones[4], column, y + 2) end
  for _, side in ipairs({ x - 1, x + w - 2 }) do
    c:box(INK, side, y, 3, high + 2)
    for line, tone in ipairs({ 1, 2, 2, 3 }) do c:dot(tones[tone], side + 1, y + line - 1) end
  end
end

-- `h` high to the eaves; `top` is how much narrower it is at the ridge.
function HouseParts.roof(c, tones, x, y, w, h, top)
  local high, lift = 4, 2
  for column = 0, w - 1 do
    local side = math.min(column, w - 1 - column)
    local eaves = round(h + lift - 1 - lift * math.max(0, 1 - side / 9) ^ 1.6)
    for line = high - 1, eaves do
      local down = math.min(1, (line - high + 1) / (h - high))
      local cut = round(top * (1 - down) ^ 1.9)
      if side >= cut then
        local edge = { at = side - cut, left = column < w / 2 }
        c:dot(tile(tones, (column - w / 2) % 4, line, edge, eaves - line, down), x + column, y + line)
      end
    end
  end
  ridge(c, tones, x + top - 2, y, w - 2 * top + 4, high)
end

-- The small roof over a front door.
function HouseParts.gable(c, tones, x, y, w, h)
  local middle = (w - 1) / 2
  for line = 0, h - 1 do
    local half = (line / (h - 1)) ^ 1.25 * (w / 2 - 1) + 1
    for column = 0, w - 1 do
      local inside = half - math.abs(column - middle)
      if inside >= 0 then
        local color = inside < 1 and INK or inside < 2 and tones[1] or inside < 3.4 and tones[3]
          or inside < 4.4 and INK or PLASTER[2]
        c:dot(color, x + column, y + line)
      end
    end
  end
  local post = x + math.floor(middle)
  c:box(WOOD[3], post, y + 6, 2, h - 6)
  c:box(WOOD[3], post - 3, y + h - 4, 8, 1)
  c:box(GOLD[2], post - 1, y + 3, 4, 3)
  c:box(GOLD[1], post, y + 3, 1, 2)
end

-- `posts`: where the wooden posts are, from the wall's left.
function HouseParts.wall(c, x, y, w, h, posts)
  c:box(INK, x, y, w, h)
  c:box(PLASTER[1], x + 1, y, w - 2, h - 1)
  c:box(WOOD[4], x + 1, y, w - 2, 2)
  c:box(PLASTER[3], x + 1, y + 2, w - 2, 2)
  c:box(WOOD[2], x + 1, y + h - 9, w - 2, 6)
  c:box(WOOD[1], x + 1, y + h - 9, w - 2, 1)
  for column = x + 4, x + w - 3, 4 do c:box(WOOD[3], column, y + h - 8, 1, 5) end
  c:box(STONE[1], x + 1, y + h - 3, w - 2, 1)
  c:box(STONE[2], x + 1, y + h - 2, w - 2, 1)
  for column = x + 6, x + w - 3, 7 do c:dot(STONE[3], column, y + h - 2) end
  for _, post in ipairs(posts) do
    c:box(WOOD[3], x + post, y + 2, 3, h - 5)
    c:box(WOOD[2], x + post, y + 2, 1, h - 5)
    c:box(PLASTER[2], x + post + 3, y + 4, 1, h - 13)
  end
end

-- A window of paper; `lit` when somebody is in.
function HouseParts.window(c, x, y, w, h, lit)
  c:box(WOOD[4], x, y, w, h)
  c:box(lit and LIT or PAPER, x + 1, y + 1, w - 2, h - 2)
  for column = x + 3, x + w - 3, 3 do c:box(WOOD[1], column, y + 1, 1, h - 2) end
  c:box(WOOD[1], x + 1, y + math.floor(h / 2), w - 2, 1)
  c:box(PLASTER[3], x, y + h, w, 1)
end

-- Two panes that slide, under a cloth of `tones`.
function HouseParts.door(c, tones, x, y, h)
  c:box(INK, x, y, 16, h)
  c:box(WOOD[3], x + 1, y + 1, 14, h - 1)
  for _, pane in ipairs({ x + 2, x + 8 }) do
    c:box(SCREEN, pane, y + 2, 6, h - 3)
    for column = pane + 2, pane + 4, 2 do c:box(WOOD[2], column, y + 2, 1, h - 7) end
    c:box(WOOD[2], pane, y + math.floor(h / 2) + 1, 6, 1)
    c:box(WOOD[2], pane, y + h - 5, 6, 4)
  end
  c:box(tones[2], x + 1, y + 1, 14, 5)
  c:box(tones[1], x + 1, y + 1, 14, 1)
  c:box(tones[3], x + 1, y + 6, 14, 1)
  for _, fold in ipairs({ 4, 8, 11 }) do c:box(tones[3], x + fold, y + 3, 1, 4) end
  c:box(PLASTER[1], x + 6, y + 3, 1, 2)
  c:box(PLASTER[1], x + 9, y + 3, 2, 2)
end

function HouseParts.lantern(c, x, y)
  c:box(INK, x, y, 5, 8)
  c:box(LAMP[2], x + 1, y + 1, 3, 6)
  c:box(LAMP[1], x + 1, y + 2, 1, 4)
  c:box(LAMP[3], x + 3, y + 2, 1, 4)
  c:box(GOLD[2], x + 1, y + 1, 3, 1)
  c:box(GOLD[2], x + 1, y + 6, 3, 1)
end

-- Glass, with the sky in it.
function HouseParts.glass(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box({ 140, 206, 239 }, x + 1, y + 1, w - 2, h - 2)
  c:box({ 82, 148, 206 }, x + 1, y + 1, w - 2, 1)
  for i = 0, math.min(w, h) - 6 do
    c:box({ 222, 247, 255 }, x + 2 + i, y + h - 3 - i, 2, 1)
  end
end

return HouseParts
