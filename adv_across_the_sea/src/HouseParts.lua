-- The pieces Johto's houses are drawn with, on a canvas of src/Pixels.lua:
-- steep roofs seen from the front, walls of boards, doors, windows, and what
-- stands beside them.  Tones go from the light to the shade.
local HouseParts = {}

local INK = { 32, 32, 40 }
local GLASS = { { 112, 152, 208 }, { 88, 120, 184 } }
local STEEL = { { 240, 240, 232 }, { 208, 216, 200 }, { 160, 168, 160 }, { 120, 128, 128 } }
local BRASS = { { 232, 216, 104 }, { 168, 144, 48 } }
local RED = { { 248, 128, 72 }, { 232, 88, 48 }, { 168, 40, 16 }, { 128, 24, 8 } }

HouseParts.INK, HouseParts.STEEL, HouseParts.BRASS, HouseParts.RED = INK, STEEL, BRASS, RED

local function round(value) return math.floor(value + 0.5) end

-- A roof whose ridge comes towards us.  `edge(share)` is how far down its
-- outline is, by how far from the middle (0) to the side (1); the same line
-- `deep` pixels lower is where it ends.  `seam`: pixels between two boards.
function HouseParts.roof(c, tones, x, y, roof)
  local w, middle = roof.w, (roof.w - 1) / 2
  for column = 0, w - 1 do
    local away = math.abs(column - middle) / middle
    local top = round(roof.edge(away))
    for line = 0, roof.deep do
      local jag = (math.floor((top + line) / 5) * 7 + math.floor(column / roof.seam) * 3) % 3 - 1
      local at = (away * middle + jag * (roof.rough or 0)) / middle
      local tone = math.max(1, math.min(#tones - 1, math.floor(at * (#tones - 1.2)) + 1))
      if column < middle and tone < #tones - 1 and roof.shaded then tone = tone + 1 end
      if round(away * middle + jag * (roof.rough or 0)) % roof.seam == 0 and at > 0.3 then
        tone = math.min(#tones, tone + 1)
      end
      local rim = line == 0 or column == 0 or column == w - 1
      local eaves = line > roof.deep - 3
      c:dot(rim and INK or eaves and (roof.trim or tones[#tones]) or tones[tone], x + column, y + top + line)
    end
  end
end

-- A wall of boards that goes up to the roof's edge.
function HouseParts.wall(c, tones, x, y, wall)
  local middle = (wall.roof.w - 1) / 2
  for column = 0, wall.w - 1 do
    local away = math.abs(column + wall.inset - middle) / middle
    local top = round(wall.roof.edge(away)) + wall.roof.deep
    for line = top, wall.foot do
      local board = (wall.foot - line) % 5
      local shade = line - top < 4 and 3 or board == 0 and 3 or board == 4 and 1 or 2
      local rim = column == 0 or column == wall.w - 1 or line == wall.foot
      c:dot(rim and INK or tones[shade], x + column, y + line)
    end
  end
end

function HouseParts.post(c, tones, x, y, w, h, foot)
  c:box(INK, x - 1, y, w + 2, h + 1)
  c:box(tones[2], x, y, w, h)
  c:box(tones[1], x, y, 2, h)
  c:box(tones[3], x + w - 1, y, 1, h)
  c:box(foot, x, y + h - 4, w, 4)
end

function HouseParts.window(c, frame, x, y, w, h, panes)
  c:box(frame[2], x, y, w, h)
  c:box(frame[1], x, y, w, 1)
  local wide = math.floor((w - 3 - (panes - 1) * 2) / panes)
  for pane = 0, panes - 1 do
    local left = x + 2 + pane * (wide + 2)
    c:box(GLASS[2], left, y + 2, wide, h - 4)
    for line = 0, h - 5 do
      c:box(GLASS[1], left + math.max(0, h - 5 - line - 1), y + 2 + line, math.max(0, math.min(wide, wide - 3) -
        math.max(0, h - 5 - line - 1) + 1), 1)
    end
  end
end

-- `glass`: with a small window in it.
function HouseParts.door(c, tones, x, y, w, h, glass)
  c:box(INK, x - 1, y, w + 2, h)
  c:box(tones[2], x, y, w, h)
  c:box(tones[3], x, y, w, math.floor(h / 3))
  for column = x + 4, x + w - 3, 5 do c:box(tones[3], column, y, 1, h) end
  c:box(tones[1], x, y + h - 2, w, 1)
  if glass then
    c:box(tones[1], x + w - 9, y + 2, 8, h - 5)
    c:box({ 88, 168, 216 }, x + w - 8, y + 3, 6, h - 7)
    c:box({ 184, 224, 240 }, x + w - 7, y + 4, 2, 2)
  end
  c:box(BRASS[2], x + 2, y + h - 7, 4, 3)
  c:box(BRASS[1], x + 2, y + h - 7, 3, 2)
end

-- A striped cloth over a door or a window.
function HouseParts.awning(c, tones, x, y, w, h)
  for line = 0, h - 1 do
    local tone = line < 2 and 3 or line >= h - 2 and #tones or 1
    c:box(tones[tone], x - (line >= h - 2 and 1 or 0), y + line, w + (line >= h - 2 and 2 or 0), 1)
  end
  for column = x + 3, x + w - 2, 6 do c:box(tones[2], column, y + 2, 1, h - 4) end
end

-- What a thing throws on the ground, down and to the right.
function HouseParts.shadow(c, shade, x, y, w, h)
  for line = 0, h - 1 do
    local cut = line >= h - 2 and h - line or 0
    c:box(shade, x + (cut > 0 and 3 - cut or 0), y + line, w - (cut > 0 and 2 * (3 - cut) or 0), 1)
  end
end

return HouseParts
