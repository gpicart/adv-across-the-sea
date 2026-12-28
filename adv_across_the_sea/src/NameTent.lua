-- The tent of the man of the names, in Goldenrod City: a broad roof of purple
-- cloth with a smaller one on top, a trim of gold, and its two curtains open.
-- Its way in is on the third of its five cells.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local INK, GRAY = Parts.INK, Parts.GRAY
local PURPLE = { { 222, 165, 239 }, { 181, 107, 214 }, { 140, 74, 181 }, { 99, 49, 132 } }
local GOLD = { { 255, 239, 148 }, { 247, 206, 74 }, { 214, 156, 41 }, { 156, 107, 41 } }
local CREAM = { { 255, 247, 206 }, { 247, 222, 156 }, { 222, 189, 115 }, { 173, 140, 82 } }
local DARK = { 57, 41, 82 }
local MIDDLE = 40

-- A roof of cloth with a front and two sides: { y, h, top, foot, face }, half
-- its width above and below, and how much of that is its front.
local function cloth(c, roof)
  for line = 0, roof.h - 1 do
    local share = line / (roof.h - 1)
    local half = math.floor(roof.top + (roof.foot - roof.top) * share ^ 1.25 + 0.5)
    local face = half * roof.face
    for column = -half, half do
      local side = column < -face and -1 or column > face and 1 or 0
      local tone = PURPLE[side < 0 and 2 or side > 0 and 4 or 3]
      if side == 0 and column < -face + 3 then tone = PURPLE[1] end
      if side == 0 and math.floor((column / face + 1) * 3) ~= math.floor(((column - 1) / face + 1) * 3) then
        tone = PURPLE[4]
      end
      if math.abs(column) == half or line == 0 then tone = INK end
      c:dot(tone, MIDDLE + column, roof.y + line)
    end
  end
end

-- The rounds of gold that hang from a roof, `each` pixels wide.
local function trim(c, y, half, each, long)
  for column = -half, half do
    local at = (column + half) % each
    local round = math.floor(math.sin((at + 0.5) / each * math.pi) * long + 0.5)
    local edge = at == 0 or column == half
    c:box(INK, MIDDLE + column, y, 1, round + 4)
    c:box(edge and GOLD[4] or GOLD[2], MIDDLE + column, y + 1, 1, round + 2)
    if not edge then
      c:box(GOLD[1], MIDDLE + column, y + 1, 1, 1)
      c:box(GOLD[3], MIDDLE + column, y + round + 2, 1, 1)
    end
  end
end

local function star(c, x, y)
  c:box(GOLD[1], x, y - 1, 1, 3)
  c:box(GOLD[1], x - 1, y, 3, 1)
end

-- The cloth of the front, drawn to its two sides from the way in.
local function curtains(c)
  c:box(INK, 6, 58, 69, 36)
  c:box(CREAM[2], 7, 58, 67, 35)
  c:box(CREAM[1], 7, 58, 4, 35)
  c:box(CREAM[3], 67, 58, 7, 35)
  for x = 15, 66, 7 do c:box(CREAM[3], x, 60, 1, 28) end
  c:box(PURPLE[3], 7, 87, 67, 6)
  c:box(PURPLE[2], 7, 87, 67, 1)
  for line = 0, 31 do
    local half = 3 + math.floor(9 * (line / 31) ^ 0.6 + 0.5)
    c:box(INK, MIDDLE - half - 3, 62 + line, half * 2 + 7, 1)
    c:box(GOLD[3], MIDDLE - half - 2, 62 + line, half * 2 + 5, 1)
    c:box(DARK, MIDDLE - half, 62 + line, half * 2 + 1, 1)
  end
  c:box(PURPLE[4], MIDDLE - 9, 88, 19, 5)
  c:light("light", MIDDLE - 9, 70, 19, 22)
  for _, x in ipairs({ 13, 57 }) do
    c:box(INK, x, 68, 11, 9)
    c:box(PURPLE[1], x + 1, 69, 9, 7)
    c:box(PURPLE[2], x + 1, 73, 9, 3)
  end
end

return { draw = function()
  return Picture.draw(80, 96, function(c)
    curtains(c)
    cloth(c, { y = 24, h = 32, top = 20, foot = 38, face = 0.72 })
    for _, at in ipairs({ { 28, 44 }, { 40, 40 }, { 52, 44 }, { 11, 48 }, { 69, 48 } }) do star(c, at[1], at[2]) end
    trim(c, 54, 39, 13, 5)
    cloth(c, { y = 10, h = 17, top = 3, foot = 18, face = 0.7 })
    trim(c, 25, 19, 13, 2)
    c:box(INK, 37, 3, 7, 9)
    c:box(INK, 36, 4, 9, 7)
    c:box(GOLD[3], 37, 4, 7, 7)
    c:box(GOLD[2], 37, 4, 5, 6)
    c:box(GOLD[1], 38, 5, 3, 4)
    c:box(INK, 39, 0, 3, 4)
    c:box(GOLD[1], 40, 1, 1, 3)
    c:box(GRAY, 75, 64, 2, 31)
    c:box(GRAY, 8, 94, 68, 1)
  end)
end }
