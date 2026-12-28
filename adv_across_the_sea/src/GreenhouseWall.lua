-- The wall of Goldenrod City's GYM (src/GreenhouseFloor.lua): arched windows
-- with the garden outside, and hearts and climbing roses between them.
local GreenhouseWall = {}

local CELL = 16
local INK, WHITE = { 57, 57, 82 }, { 255, 255, 255 }
local PLASTER = { { 255, 239, 247 }, { 222, 189, 214 } }
local PINK = { { 255, 189, 206 }, { 239, 156, 181 }, { 198, 107, 140 } }
local SKY = { { 173, 222, 255 }, { 123, 189, 239 } }
local HILL = { { 132, 206, 115 }, { 107, 181, 107 } }
local VINE = { { 115, 198, 82 }, { 74, 156, 74 }, { 57, 82, 74 } }

local WINDOW = { w = 40, top = 8, foot = 54, round = 28 } -- it is round over that line

local function windowTone(x, y, left)
  local far = math.sqrt((x - 19.5) ^ 2 + (y - WINDOW.round) ^ 2)
  local isTop = y < WINDOW.round
  if isTop and far > 19.9 then return nil end
  if isTop and far > 18.8 or not isTop and (x == 0 or x == 39) or y == WINDOW.foot then return INK end
  local isFrame = isTop and far > 16.5 or not isTop and (x < 3 or x > 36) or y > 51
  if isFrame or x == 19 or x == 20 or y == 28 or y == 29 then return WHITE end
  if y > 40 + 2.5 * math.sin((x + left) / 7) then return HILL[y > 43 and 1 or 2] end
  return SKY[y < 20 and 1 or 2]
end

local CLOUD = { "..WW...", ".WWWWW.", "WWWWWWW" }

local function window(c, left)
  for y = WINDOW.top, WINDOW.foot do
    for x = 0, WINDOW.w - 1 do c:dot(windowTone(x, y, left), left + x, y) end
  end
  c:stamp(CLOUD, { W = WHITE }, left + 6, 31)
  for i = 0, 5 do c:dot({ 222, 239, 255 }, left + 30 - i, 14 + i) end
end

local HEART = { ".kk.kk.", "krrkrrk", "krwrrrk", "krrrrrk", ".krrrk.", "..krk..", "...k..." }

local function heart(c, left, top)
  local colors = { k = { 173, 66, 99 }, r = { 247, 115, 148 }, w = WHITE }
  for line, row in ipairs(HEART) do
    for i = 1, #row do
      local tone = colors[row:sub(i, i)]
      if tone then c:box(tone, left + i * 2 - 2, top + line * 2 - 2, 2, 2) end
    end
  end
end

local ROSE = { ".ab.", "aaab", "baab", ".bb." }

local function roses(c, middle)
  local function at(y) return math.floor(middle + 2.5 * math.sin(y / 5)) end
  for y = 4, 63 do
    local x = at(y)
    c:box(VINE[2], x, y, 2, 1)
    if y % 7 == 2 then c:boxes({ { VINE[1], -3, 0, 3, 2 }, { VINE[3], -3, 2, 1, 1 } }, x, y) end
    if y % 7 == 5 then c:boxes({ { VINE[1], 2, 0, 3, 2 }, { VINE[3], 4, 2, 1, 1 } }, x, y) end
  end
  for y = 10, 52, 14 do c:stamp(ROSE, { a = { 255, 148, 173 }, b = { 222, 74, 115 } }, at(y) - 1, y) end
end

function GreenhouseWall.draw(c)
  local wide = c.width
  c:boxes({ { PLASTER[1], 0, 0, wide, 63 }, { WHITE, 0, 0, wide, 5 }, { PLASTER[2], 0, 5, wide, 1 },
    { INK, 0, 63, wide, 1 },
    { PINK[2], 0, 64, wide, 14 }, { PINK[1], 0, 65, wide, 2 }, { PINK[3], 0, 74, wide, 4 }, { INK, 0, 78, wide, 1 } })
  for left = CELL, wide - 1, 4 * CELL do window(c, left) end
  for left = 4 * CELL, wide - 1, 8 * CELL do heart(c, left - 3, 28) end
  for left = 8 * CELL, wide - 1, 8 * CELL do roses(c, left + 4) end
end

return GreenhouseWall
