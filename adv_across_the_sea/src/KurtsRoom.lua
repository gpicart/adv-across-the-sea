-- The shell of KURT's house (src/KurtsWorkshop.lua): plaster between dark
-- timbers, boards in the workshop, stone by the fire and straw mats where he
-- lives.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local Tones = require(folder .. "KurtsTones")

local KurtsRoom = {}

local WALL = 32 -- how far down the wall comes
KurtsRoom.MATS = { x = 160, y = 48, w = 80, h = 80 }
KurtsRoom.HEARTH = { x = 0, y = 32, w = 54, h = 47 }
KurtsRoom.WINDOW = { x = 109, y = 16, r = 9 } -- the round one, by which the garden is seen

local INK, TIMBER, PLASTER, BOARD = Tones.INK, Tones.TIMBER, Tones.PLASTER, Tones.BOARD
local STONE, TATAMI, CLOTH = Tones.STONE, Tones.TATAMI, Tones.CLOTH
local PLANK = 8

local shades = {}

local function shade(rgb, much)
  local key = much * 1000
  shades[key] = shades[key] or {}
  local tones = shades[key]
  tones[rgb] = tones[rgb] or { math.min(255, rgb[1] * much), math.min(255, rgb[2] * much * 0.98),
    math.min(255, rgb[3] * (much < 1 and much * 1.08 or much * 0.9)) }
  return tones[rgb]
end

-- The boards: a joint here and there, and a vein along some.
local function boardAt(x, y)
  local row, line = math.floor(y / PLANK), y % PLANK
  local along = x + math.floor(Pixels.chance(row, 3, 1) * 64)
  local plank = math.floor(along / 64)
  if line == PLANK - 1 then return BOARD[4] end
  if along % 64 == 0 then return BOARD[4] end
  if line == 0 then return BOARD[1] end
  local tone = Pixels.chance(plank, row, 4) < 0.35 and 1 or 2
  local vein = Pixels.chance(plank, row, 7) * 5
  if line == 2 + math.floor(vein / 2) and (along + row * 13) % 64 > 18 + vein * 3 and (along + row * 13) % 64 < 46 then
    return BOARD[3]
  end
  return BOARD[tone]
end

-- Flat stones without a rule, by which of their middles is the nearest.
local function stoneAt(x, y)
  local column, row = math.floor(x / 13), math.floor(y / 10)
  local best, second, which, height = 1e9, 1e9, 0, 0
  for line = row - 1, row + 1 do
    for cell = column - 1, column + 1 do
      local cx = (cell + 0.2 + Pixels.chance(cell, line, 11) * 0.6) * 13
      local cy = (line + 0.2 + Pixels.chance(line, cell, 12) * 0.6) * 10
      local far = math.sqrt((x - cx) ^ 2 + ((y - cy) * 1.25) ^ 2)
      if far < best then
        best, second, which, height = far, best, Pixels.chance(cell, line, 13), y - cy
      elseif far < second then
        second = far
      end
    end
  end
  if second - best < 1.3 then return STONE[4] end
  if second - best < 2.8 then return height < 0 and STONE[1] or STONE[3] end
  return STONE[which < 0.3 and 3 or 2]
end

local MATS = KurtsRoom.MATS

-- Five mats, each with its two long edges of cloth: x, y, w and h in cells.
local LAID = { { 0, 0, 3, 2 }, { 3, 0, 2, 3 }, { 0, 2, 2, 3 }, { 2, 3, 3, 2 }, { 2, 2, 1, 1 } }

-- A point of a mat: `along` its reeds' ends and `across` them.
local function reedAt(along, across, wide)
  if across < 2 or across > wide - 3 then
    return CLOTH[(across == 0 or across == wide - 1) and 3 or (along + across) % 4 == 0 and 1 or 2]
  end
  if along == 0 then return TATAMI[3] end
  local isKnot = (along + across * 3) % 11 == 0
  return TATAMI[(across % 2 == 0 or isKnot) and 2 or 1]
end

local function matAt(x, y)
  for _, mat in ipairs(LAID) do
    local dx, dy = x - MATS.x - mat[1] * 16, y - MATS.y - mat[2] * 16
    local w, h = mat[3] * 16, mat[4] * 16
    if dx >= 0 and dy >= 0 and dx < w and dy < h then
      if w >= h then return reedAt(dx, dy, h) end
      return reedAt(dy, dx, w)
    end
  end
end

-- The mats lie on a low step of wood.
local function stepAt(x, y)
  local dx, dy = MATS.x - x, y - (MATS.y + MATS.h)
  if y < WALL or dx > 4 or dy > 4 then return nil end
  if dx == 4 or dy == 4 then return TIMBER[4] end
  if dx == 3 or dy == 3 then return TIMBER[3] end
  if dx > 0 or dy >= 0 then return Tones.WOOD[(dx == 1 or dy == 0) and 1 or 2] end
end

local function inside(area, x, y)
  return x >= area.x and y >= area.y and x < area.x + area.w and y < area.y + area.h
end

local function groundAt(x, y)
  if x > MATS.x - 5 and y < MATS.y and y >= WALL then return Tones.WOOD[(y - WALL) % 6 == 5 and 3 or 2] end
  if inside(MATS, x, y) then return matAt(x, y) end
  local step = stepAt(x, y)
  if step then return step end
  local hearth = KurtsRoom.HEARTH
  if inside(hearth, x, y) then
    local isRim = x >= hearth.x + hearth.w - 2 or y >= hearth.y + hearth.h - 2
    return isRim and TIMBER[3] or stoneAt(x, y)
  end
  return boardAt(x, y)
end

-- What the round window throws on the boards: its sun, with its bars.
local function isSunny(x, y)
  local dx, dy = (x - 134 - (y - 60) * 0.55) / 13, (y - 62) / 8
  if dx * dx + dy * dy > 1 then return false end
  return math.abs(dx) > 0.09 and math.abs(dy) > 0.12
end

-- `shadows`: { x, y, w, h } of what stands on the floor.
function KurtsRoom.floor(c, high, shadows)
  local function isShaded(x, y)
    if y < WALL + 4 or x < 3 then return true end
    for _, one in ipairs(shadows) do
      if x >= one[1] and y >= one[2] and x < one[1] + one[3] and y < one[2] + one[4] then return true end
    end
    return false
  end
  for y = WALL, high - 1 do
    for x = 0, c.width - 1 do
      local tone = groundAt(x, y)
      if isShaded(x, y) then tone = shade(tone, 0.8) elseif isSunny(x, y) then tone = shade(tone, 1.13) end
      c:dot(tone, x, y)
    end
  end
end

local function post(c, x)
  c:box(INK, x, 6, 7, WALL - 6)
  c:box(TIMBER[2], x + 1, 6, 5, WALL - 6)
  c:box(TIMBER[1], x + 1, 6, 1, WALL - 6)
  c:box(TIMBER[3], x + 4, 6, 2, WALL - 6)
  for i = 0, 2 do c:box(TIMBER[3], x + 2 + i % 2, 10 + i * 7, 1, 4) end
end

local function beam(c)
  c:box(TIMBER[4], 0, 0, c.width, 8)
  c:box(TIMBER[1], 0, 1, c.width, 1)
  c:box(TIMBER[2], 0, 2, c.width, 3)
  c:box(TIMBER[3], 0, 5, c.width, 2)
  for x = 9, c.width, 38 do
    c:box(TIMBER[3], x, 3, 12, 1)
    c:box(TIMBER[3], x + 16, 4, 7, 1)
  end
end

local function wainscot(c)
  c:box(INK, 0, 22, c.width, 10)
  for x = 0, c.width - 1 do
    local line = x % 10
    local tone = line == 0 and TIMBER[4] or line == 1 and TIMBER[1] or TIMBER[line == 9 and 3 or 2]
    c:box(tone, x, 24, 1, 7)
  end
  c:box(TIMBER[1], 0, 23, c.width, 1)
end

local function window(c, hole)
  local at = KurtsRoom.WINDOW
  for y = -at.r - 2, at.r + 2 do
    for x = -at.r - 2, at.r + 2 do
      local far = math.sqrt(x * x + y * y)
      local isBar = x == 0 or y == 0 or x == -5 or x == 5
      if far <= at.r - 0.4 then c:dot(isBar and TIMBER[3] or hole, at.x + x, at.y + y)
      elseif far <= at.r + 0.6 then c:dot(TIMBER[4], at.x + x, at.y + y)
      elseif far <= at.r + 2.2 then c:dot(TIMBER[(x + y < 0) and 1 or 2], at.x + x, at.y + y) end
    end
  end
end

-- `hole`: the colour by which what is behind the wall is seen.
function KurtsRoom.wall(c, hole)
  for y = 7, WALL - 1 do
    for x = 0, c.width - 1 do
      local tone = y < 10 and 3 or (Pixels.chance(math.floor(x / 3), y, 5) < 0.06) and 1 or 2
      if y >= 10 and x > 60 and x < 150 and Pixels.tone({ 1, 2 }, math.abs(x - 109) / 46, x, y) == 1 then tone = 1 end
      c:dot(PLASTER[tone], x, y)
    end
  end
  wainscot(c)
  for _, x in ipairs({ 47, 124, 173, 233 }) do post(c, x) end
  beam(c)
  window(c, hole)
end

return KurtsRoom
