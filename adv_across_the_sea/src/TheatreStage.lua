-- The stage of Ecruteak's DANCE THEATER, thirteen cells wide: boards that
-- shine, three steps up to them, and behind a pine tree painted on gold
-- between two curtains.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local TheatreStage = {}

local INK = { 74, 49, 49 }
local BOARD = { { 247, 214, 156 }, { 230, 189, 123 }, { 206, 156, 99 }, { 165, 115, 74 }, { 123, 82, 57 } }
local GOLD = { { 255, 239, 165 }, { 247, 214, 115 }, { 222, 173, 74 } }
local RED = { { 239, 115, 90 }, { 206, 66, 66 }, { 156, 41, 57 }, { 107, 24, 49 } }
local PINE = { { 140, 198, 107 }, { 82, 156, 90 }, { 41, 107, 82 }, { 24, 74, 66 } }
local BARK = { { 173, 123, 82 }, { 123, 82, 57 }, { 82, 49, 49 } }
local WIDE = 208
local CLOUDS = { { 62, 9, 17, 5 }, { 86, 6, 20, 6 }, { 112, 4, 21, 6 }, { 138, 8, 18, 5 }, { 74, 15, 12, 3 },
  { 128, 15, 13, 3 } }

local function round(value) return math.floor(value + 0.5) end

-- A tuft of the pine: flat below, and lit from above.
local function tuft(c, x, y, wide, high)
  for line = -high, 0 do
    local half = round(wide * math.sqrt(1 - (line / high) ^ 2 * 0.96))
    for column = -half, half do
      local tone = line == 0 and PINE[4] or line > -high * 0.4 and PINE[3] or PINE[2]
      if line <= -high * 0.6 and column < half * 0.4 and (column + line) % 3 > 0 then tone = PINE[1] end
      if math.abs(column) == half then tone = PINE[4] end
      c:dot(tone, x + column, y + line)
    end
  end
end

-- Its trunk goes up in a curve.
local function trunk(c)
  for line = 0, 24 do
    local x = 104 + round(math.sin(line / 6) * 5) - (line < 8 and 8 - line or 0)
    c:box(BARK[3], x - 4, line + 7, 9, 1)
    c:box(BARK[2], x - 3, line + 7, 6, 1)
    c:box(BARK[1], x - 3, line + 7, 2, 1)
  end
  for step = 0, 26 do
    c:box(BARK[3], 76 + step, 14 - round(step / 9), 1, 3)
    c:box(BARK[3], 108 + step, 10 + round(step / 9), 1, 3)
  end
end

local function curtain(c, x, w, right)
  for column = 0, w - 1 do
    local fold = column % 9
    local tone = fold == 0 and RED[4] or fold < 3 and RED[1] or fold < 6 and RED[2] or RED[3]
    local long = 25 + round((right and column or w - 1 - column) / w * 7)
    c:box(tone, x + column, 0, 1, long)
    c:box(GOLD[3], x + column, long - 2, 1, 2)
  end
end

function TheatreStage.backdrop()
  return Picture.draw(WIDE, 32, function(c)
    c:box(INK, 0, 0, WIDE, 32)
    c:box(GOLD[2], 1, 1, WIDE - 2, 29)
    for panel = 0, 7 do
      c:box(GOLD[1], 2 + panel * 26, 2, 12, 26)
      c:box(GOLD[3], 26 + panel * 26, 1, 1, 29)
    end
    trunk(c)
    for _, at in ipairs(CLOUDS) do tuft(c, at[1], at[2] + at[4], at[3], at[4]) end
    curtain(c, 1, 34)
    curtain(c, WIDE - 35, 34, true)
    c:box(RED[3], 0, 0, WIDE, 3)
    for x = 3, WIDE - 4, 12 do c:box(GOLD[1], x, 1, 5, 1) end
  end)
end

local DEEP, EDGE = 80, 12 -- of the boards, and of the front seen below them
local STEPS = { left = 80, wide = 48 }

local function boardTone(x, y)
  local row = math.floor(y / 8)
  local seam = (x + row * 37) % 52
  if y % 8 == 7 then return BOARD[3] elseif seam == 0 then return BOARD[4] end
  if y < 5 then return BOARD[3] end -- the shade of the backdrop
  return Pixels.chance(math.floor(x / 6), y, 3) > 0.9 and BOARD[1] or (y % 8 == 0 and BOARD[1] or BOARD[2])
end

-- Six cells down: five of boards, and its front.
function TheatreStage.stage()
  return Picture.draw(WIDE, 96, function(c)
    for y = 0, DEEP - 1 do
      for x = 0, WIDE - 1 do c:dot(boardTone(x, y), x, y) end
    end
    c:box(BOARD[1], 0, DEEP - 2, WIDE, 2)
    c:box(INK, 0, DEEP, WIDE, EDGE)
    c:box(BOARD[4], 1, DEEP + 1, WIDE - 2, EDGE - 2)
    for x = 0, WIDE - 1, 16 do c:box(BOARD[5], x, DEEP + 1, 2, EDGE - 2) end
    c:box(BOARD[3], 1, DEEP + 1, WIDE - 2, 1)
    c:box({ 156, 132, 99 }, 2, DEEP + EDGE, WIDE - 2, 3)
    for step = 0, 2 do
      c:box(BOARD[step + 1], STEPS.left, DEEP - 2 + step * 6, STEPS.wide, 4)
      c:box(BOARD[5], STEPS.left, DEEP + 2 + step * 6, STEPS.wide, 2)
    end
    c:box(INK, STEPS.left - 1, DEEP - 2, 1, 18)
    c:box(INK, STEPS.left + STEPS.wide, DEEP - 2, 1, 18)
  end)
end

-- A flat cushion to sit on and watch.
function TheatreStage.seat()
  return Picture.draw(16, 16, function(c)
    c:box(INK, 1, 2, 14, 12)
    c:box(RED[2], 2, 3, 12, 9)
    c:box(RED[1], 2, 3, 11, 2)
    c:box(RED[3], 2, 11, 12, 2)
    c:box(GOLD[2], 7, 6, 2, 2)
  end)
end

return TheatreStage
