-- The walls of Olivine City's GYM: plates of steel with an open arch, behind
-- which gears turn before the fire, two spouts from which the steel pours,
-- and pipes with their gauges at both sides of the room.
local FoundryWall = {}

FoundryWall.HIGH = 96 -- where the wall ends
FoundryWall.ARCH = { x = 148, y = 16, w = 136, h = 80 } -- open to what is behind
FoundryWall.SPOUTS = { { 120, 78 }, { 312, 78 } } -- the middle of each, where the steel comes out

local INK = { 41, 41, 66 }
local STEEL = { { 239, 247, 255 }, { 189, 198, 222 }, { 148, 156, 189 }, { 107, 115, 156 }, { 74, 82, 123 } }
local COPPER = { { 255, 214, 165 }, { 231, 156, 99 }, { 189, 107, 74 }, { 132, 66, 66 } }
local FIRE = { { 255, 247, 181 }, { 255, 189, 66 }, { 231, 99, 41 } }
local RED, WHITE = { 222, 66, 66 }, { 255, 255, 247 }

local function bolt(c, x, y)
  c:box(STEEL[5], x, y, 3, 3)
  c:box(STEEL[2], x, y, 2, 2)
  c:dot(STEEL[1], x, y)
end

local SHEET = 36

local function sheets(c, wide)
  for x = 0, wide - 1, SHEET do
    for y = 0, FoundryWall.HIGH - 1, 48 do
      c:box(STEEL[3], x, y, SHEET, 48)
      c:box(STEEL[2], x, y, SHEET, 1)
      c:box(STEEL[2], x, y, 1, 48)
      c:box(STEEL[5], x + SHEET - 1, y, 1, 48)
      c:box(STEEL[5], x, y + 47, SHEET, 1)
      for i = 0, 5 do c:box(STEEL[2], x + 24 - i, y + 12 + i, 4, 1) end
      for _, at in ipairs({ { 3, 3 }, { 30, 3 }, { 3, 42 }, { 30, 42 } }) do bolt(c, x + at[1], y + at[2]) end
    end
  end
  c:box(STEEL[5], 0, FoundryWall.HIGH - 8, wide, 7)
  c:box(STEEL[1], 0, FoundryWall.HIGH - 9, wide, 1)
  c:box(INK, 0, FoundryWall.HIGH - 1, wide, 1)
end

-- Whether a point is in the arch, made larger by `more`.
local function inArch(x, y, more)
  local arch = FoundryWall.ARCH
  local half = arch.w / 2 + more
  local dx, dy = x + 0.5 - (arch.x + arch.w / 2), y - (arch.y + 40)
  if math.abs(dx) > half then return false end
  return dy >= 0 or (dx / half) ^ 2 + (dy / (40 + more)) ^ 2 <= 1
end

-- Its frame of thick steel; what is in it stays empty.
local function drawArch(c)
  for y = 0, FoundryWall.HIGH - 1 do
    for x = FoundryWall.ARCH.x - 10, FoundryWall.ARCH.x + FoundryWall.ARCH.w + 9 do
      if not inArch(x, y, 0) and inArch(x, y, 9) then
        local tone = not inArch(x, y, 8) and INK or not inArch(x, y, 6) and STEEL[1] or not inArch(x, y, 3) and STEEL[2]
          or not inArch(x, y, 1) and STEEL[4] or INK
        c:dot(tone, x, y)
      end
    end
  end
end

local function spout(c, x, y)
  c:box(INK, x - 17, y - 34, 34, 32)
  c:box(STEEL[2], x - 16, y - 33, 32, 30)
  c:box(STEEL[1], x - 16, y - 33, 32, 2)
  c:box(STEEL[4], x - 16, y - 7, 32, 4)
  c:box(INK, x - 12, y - 28, 24, 20)
  c:box(FIRE[3], x - 11, y - 27, 22, 18)
  c:box(FIRE[2], x - 11, y - 20, 22, 11)
  c:box(FIRE[1], x - 11, y - 13, 22, 4)
  for bar = x - 8, x + 6, 5 do
    c:box(INK, bar, y - 27, 2, 18)
    c:box(STEEL[4], bar, y - 27, 1, 18)
  end
  for _, side in ipairs({ -15, 13 }) do bolt(c, x + side, y - 30) bolt(c, x + side, y - 7) end
  for line = 0, 15 do
    local half = 13 - math.floor(line / 3)
    c:box(INK, x - half - 1, y - 4 + line, half * 2 + 2, 1)
    c:box(STEEL[line < 2 and 1 or 3], x - half, y - 4 + line, half * 2, 1)
    c:box(STEEL[1], x - half, y - 4 + line, 2, 1)
    c:box(STEEL[5], x + half - 3, y - 4 + line, 3, 1)
    if line > 1 then c:box(FIRE[line < 4 and 3 or 2], x - 4, y - 4 + line, 8, 1) end
  end
end

-- A pipe that goes down, with a ring now and then.
local function pipe(c, x, w, from, to, tones)
  for column = 0, w - 1 do
    local share = column / w
    local tone = share < 0.12 and 3 or share < 0.3 and 1 or share < 0.6 and 2 or share < 0.85 and 3 or 4
    c:box(tones[tone], x + column, from, 1, to - from)
  end
  c:box(INK, x - 1, from, 1, to - from)
  c:box(INK, x + w, from, 1, to - from)
  for y = from + 26, to - 8, 62 do
    c:box(INK, x - 3, y, w + 6, 9)
    c:box(tones[2], x - 2, y + 1, w + 4, 7)
    c:box(tones[1], x - 2, y + 1, w + 4, 2)
    c:box(tones[4], x - 2, y + 6, w + 4, 2)
  end
end

local GAUGE = {
  "...#####...",
  "..#lllll#..",
  ".#lWWrWWs#.",
  "#lWWWrWWWs#",
  "#lWkWrWkWs#",
  "#lWWWrWWWs#",
  "#lWWkkkWWs#",
  "#lWWWkWWWs#",
  ".#lWWWWWs#.",
  "..#sssss#..",
  "...#####...",
}

local function sides(c, wide, high)
  local top = FoundryWall.HIGH
  for _, x in ipairs({ 0, wide - 32 }) do
    c:box(STEEL[5], x, top, 32, high - top)
    pipe(c, x + 3, 13, top, high, COPPER)
    pipe(c, x + 20, 8, top, high, STEEL)
    for y = top + 46, high - 20, 62 do
      c:stamp(GAUGE, { ["#"] = INK, l = STEEL[1], s = STEEL[4], W = WHITE, r = RED, k = INK }, x + 4, y)
    end
  end
  c:box(INK, 32, top, 1, high - top)
  c:box(INK, wide - 33, top, 1, high - top)
end

function FoundryWall.draw(c, wide, high)
  sides(c, wide, high)
  -- The arch is left empty: the sheets are drawn on all but it.
  local whole = setmetatable({ put = function(x, y, rgb)
    if y >= FoundryWall.HIGH or not inArch(x, y, 0) then c.put(x, y, rgb) end
  end }, { __index = c })
  sheets(whole, wide)
  drawArch(c)
  for _, one in ipairs(FoundryWall.SPOUTS) do spout(c, one[1], one[2]) end
end

return FoundryWall
