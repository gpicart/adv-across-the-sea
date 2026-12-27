-- What we draw for Violet City's GYM at the level one walks: a tower with
-- nothing in its middle but walks of wood.  Below them there is no block at
-- all: src/SkyShaft.lua draws there how far down it goes.
--
--   .  boards   x  boards nobody walks   o  nothing below   W  the tower
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local SkyGym = {}

local CELL = 16
-- What a pixel with nothing is painted with, a black no other thing has: the
-- engine keeps no see-through ones, so src/SkyShaft.lua takes it away.
SkyGym.HOLE = 1024
SkyGym.ROWS = {
  "WWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooo.........ooooooW",
  "Woooooooooo.ooooooooooW",
  "Woooooooooo.ooooooooooW",
  "Wooooooo.......oooooooW",
  "Wooooooo.oooooooooooooW",
  "Wooooooo.oooooooooooooW",
  "Wooooooo.......oooooooW",
  "Wooooooooooooo.oooooooW",
  "Wooooooooooooo.oooooooW",
  "Wooooooo.......oooooooW",
  "Woooooooooo.ooooooooooW",
  "Woooooooooo.ooooooooooW",
  "Woooooooo.....ooooooooW",
  "Woooooooo.....ooooooooW",
  "Woooooooo.....ooooooooW",
  "WoooooooooooooooooooooW",
  "WoooooooooooooooooooooW",
  "WoooooooooooooooooooooW",
  "WWWWWWWWWWWWWWWWWWWWWWW",
}

local INK = { 57, 41, 49 }
local BOARD = { { 222, 173, 115 }, { 198, 140, 90 }, { 173, 115, 74 }, { 132, 82, 57 }, { 90, 57, 49 } }
local PALE = { { 247, 231, 181 }, { 239, 214, 156 }, { 222, 189, 123 }, { 189, 148, 90 }, { 123, 90, 66 } }
local RED = { { 247, 148, 90 }, { 231, 107, 57 }, { 198, 74, 41 }, { 148, 49, 41 }, { 99, 33, 41 } }
local IRON = { { 140, 148, 165 }, { 90, 90, 107 }, { 66, 66, 82 }, { 41, 41, 57 } }
local LIME = { { 255, 255, 255 }, { 239, 239, 247 }, { 214, 214, 231 }, { 173, 173, 206 } }
local SKY = { { 107, 181, 247 }, { 140, 206, 255 }, { 189, 231, 255 }, { 231, 247, 255 } }
local GREEN = { { 206, 247, 189 }, { 181, 231, 165 }, { 148, 206, 148 } }
local BLUE = { { 123, 198, 206 }, { 82, 148, 189 }, { 57, 99, 148 } }
local GOLD = { { 255, 239, 156 }, { 239, 198, 90 }, { 181, 132, 57 } }
local THICK = 13 -- how many lines of the edge of a walk are seen

function SkyGym.letter(x, y)
  local row = SkyGym.ROWS[y + 1]
  return row and x >= 0 and row:sub(x + 1, x + 1) or ""
end

function SkyGym.isWalk(x, y)
  local letter = SkyGym.letter(x, y)
  return letter == "." or letter == "x"
end

local function isLift(y) return y >= 19 and y <= 21 end

-- A cell of boards that lie across, with their grain.
local function boards(c, x, y)
  local tones, left, top = isLift(y) and PALE or BOARD, x * CELL, y * CELL
  c:box(tones[2], left, top, CELL, CELL)
  for line = 0, 1 do
    local from = top + line * 8
    c:box(tones[1], left, from, CELL, 1)
    c:box(tones[4], left, from + 7, CELL, 1)
    for i = 0, 2 do
      local spot = math.floor(Pixels.chance(x * 3 + i, y * 2 + line, 5) * 13)
      c:box(tones[3], left + spot, from + 2 + i * 2 - (i > 1 and 1 or 0), math.min(3 + spot % 4, CELL - spot), 1)
    end
    if (x + y * 2 + line) % 3 == 0 then
      c:box(tones[4], left + 5 + line * 6, from + 1, 1, 6)
      c:dot(INK, left + 3 + line * 6, from + 3)
      c:dot(INK, left + 7 + line * 6, from + 3)
    end
  end
end

-- The line around the boards, and their edge towards us.
local function rim(c, x, y)
  local tones, left, top = isLift(y) and PALE or BOARD, x * CELL, y * CELL
  if not SkyGym.isWalk(x - 1, y) then
    c:box(INK, left, top, 1, CELL)
    c:box(tones[1], left + 1, top, 1, CELL)
  end
  if not SkyGym.isWalk(x + 1, y) then
    c:box(tones[4], left + CELL - 2, top, 1, CELL)
    c:box(INK, left + CELL - 1, top, 1, CELL)
  end
  if not SkyGym.isWalk(x, y - 1) then c:box(INK, left, top, CELL, 1) end
end

local function edge(c, x, y)
  local tones, left, top = isLift(y) and PALE or BOARD, x * CELL, (y + 1) * CELL
  local first, last = not SkyGym.isWalk(x - 1, y), not SkyGym.isWalk(x + 1, y)
  c:box(INK, left, top - 1, CELL, 1)
  c:box(tones[3], left, top, CELL, 2)
  c:box(tones[4], left, top + 2, CELL, 5)
  c:box(tones[5], left, top + 7, CELL, 1)
  c:box(tones[5], left, top + 8, CELL, THICK - 9)
  for spot = 2, CELL - 1, 8 do -- the beams it lies on
    c:box(tones[4], left + spot, top + 8, 4, 3)
    c:box(INK, left + spot + 4, top + 8, 1, 3)
  end
  c:box(INK, left, top + THICK - 1, CELL, 1)
  if first then c:box(INK, left, top, 1, THICK) end
  if last then c:box(INK, left + CELL - 1, top, 1, THICK) end
end

local function walks(c)
  for y = 0, #SkyGym.ROWS - 1 do
    for x = 0, #SkyGym.ROWS[1] - 1 do
      if SkyGym.isWalk(x, y) then
        boards(c, x, y)
        rim(c, x, y)
        if not SkyGym.isWalk(x, y + 1) then edge(c, x, y) end
      end
    end
  end
end

-- FALKNER's mat.
local function mat(c)
  local x, y, w, h = 8 * CELL, 4 * CELL, 7 * CELL, 3 * CELL
  c:box(BOARD[4], x + 1, y + h, w, 1)
  c:box(INK, x, y, w, h)
  c:box(BLUE[1], x + 1, y + 1, w - 2, h - 2)
  c:box(GREEN[1], x + 1, y + 1, w - 2, 1)
  local right, bottom = x + w - 13, y + h - 9
  for _, corner in ipairs({ { x + 1, y + 1 }, { right, y + 1 }, { x + 1, bottom }, { right, bottom } }) do
    c:box(BLUE[2], corner[1], corner[2], 12, 8)
  end
  c:box(GREEN[3], x + 9, y + 6, w - 18, h - 12)
  c:box(GREEN[1], x + 10, y + 7, w - 20, h - 14)
  for line = y + 10, y + h - 9, 4 do c:box(GREEN[2], x + 10, line, w - 20, 1) end
end

-- The plate of the lift.
local function plate(c)
  local x, y = 11 * CELL + 8, 20 * CELL + 8
  local rings = { { 15, INK }, { 14, PALE[4] }, { 12, PALE[1] }, { 9, RED[3] }, { 8, RED[1] }, { 5, INK },
    { 4, PALE[1] } }
  for line = -15, 15 do
    for column = -15, 15 do
      local far, tone = math.sqrt(column * column + line * line * 1.7), nil
      for _, ring in ipairs(rings) do
        if far <= ring[1] + 0.3 then tone = ring[2] end
      end
      if tone then c:dot(tone, x + column, y + line) end
    end
  end
end

local function column(c, x, w)
  c:box(INK, x, 0, w, 48)
  for line = 0, w - 3 do
    local tone = line < 2 and RED[2] or line < 5 and RED[1] or line < w * 0.55 and RED[2]
      or line < w - 5 and RED[3] or RED[4]
    c:box(tone, x + 1 + line, 0, 1, 48)
  end
  for _, band in ipairs({ { 0, 5 }, { 30, 18 } }) do
    c:box(INK, x - 1, band[1], w + 2, band[2])
    c:box(IRON[3], x, band[1] + 1, w, band[2] - 2)
    c:box(IRON[2], x + 2, band[1] + 1, 4, band[2] - 2)
    c:box(IRON[1], x + 3, band[1] + 1, 1, band[2] - 2)
    c:box(IRON[4], x + w - 4, band[1] + 1, 4, band[2] - 2)
  end
  c:box(IRON[2], x, 38, w, 2)
  c:box(INK, x, 40, w, 1)
end

local CLOUD = { "...WWW......", ".WWWWWW.WW..", "WWWWWWWWWWW.", ".wwwwwwwwwww" }

-- Open to the sky, with the clouds at its height.
local function window(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(RED[3], x + 1, y + 1, w - 2, h - 2)
  c:box(RED[1], x + 1, y + 1, w - 2, 1)
  c:box(INK, x + 3, y + 3, w - 6, h - 6)
  for line = 0, h - 9 do
    for i = 0, w - 9 do c:dot(Pixels.tone(SKY, line / (h - 8), x + i, line, 0.6), x + 4 + i, y + 4 + line) end
  end
  local own = { dot = function(_, rgb, px, py)
    if px >= x + 4 and px < x + w - 4 and py < y + h - 4 then c:dot(rgb, px, py) end
  end }
  Pixels.stamp(own, CLOUD, { W = LIME[1], w = SKY[4] }, x + 5, y + h - 11)
  Pixels.stamp(own, CLOUD, { W = LIME[1], w = SKY[4] }, x + w - 13, y + 7)
  for bar = 1, 2 do c:box(INK, x + math.floor(bar * w / 3), y + 3, 1, h - 6) end
end

-- A pair of wings, half of it.
local WING = { "........kkkk", "...kkkkkgggk", ".kkgggggGGgk", "kggGGGGGGkgk", ".kkkGGGGkGgk", "..kggkkkGGgk",
  "...kkGGGGkgk", "....kkkkGGgk", "......kggkgk", ".......kkkgk", ".........kgk", "..........kk" }

local function emblem(c, x, y)
  for line = -17, 17 do
    for i = -17, 17 do
      local far = math.sqrt(i * i + line * line)
      local tone = far <= 13.5 and LIME[1] or far <= 14.5 and BLUE[3] or far <= 16.2 and BLUE[1] or INK
      if far <= 17.2 then c:dot(tone, x + i, y + line) end
    end
  end
  local colors = { k = BLUE[3], g = BLUE[2], G = BLUE[1] }
  for line, row in ipairs(WING) do
    for i = 1, #row do
      local tone = colors[row:sub(i, i)]
      c:dot(tone, x - 13 + i, y - 7 + line)
      c:dot(tone, x + 12 - i, y - 7 + line)
    end
  end
end

local function wall(c, wide)
  c:box(LIME[2], 0, 0, wide, 48)
  for line = 0, 6 do c:box(line < 3 and LIME[4] or LIME[3], 0, 6 + line, wide, 1) end
  for _, beam in ipairs({ { 0, 6 }, { 38, 10 } }) do
    c:box(INK, 0, beam[1], wide, beam[2])
    c:box(RED[3], 0, beam[1] + 1, wide, beam[2] - 2)
    c:box(RED[1], 0, beam[1] + 1, wide, 1)
    c:box(RED[4], 0, beam[1] + beam[2] - 3, wide, 1)
  end
  c:box(LIME[4], 0, 36, wide, 2)
  for _, x in ipairs({ 52, 272 }) do window(c, x, 10, 44, 25) end
  emblem(c, 184, 21)
  for _, x in ipairs({ 0, 114, 232, 346 }) do column(c, x, 22) end
end

-- The top of the tower's own walls, at the sides and before us.
local function sides(c, wide, high)
  for _, box in ipairs({ { 0, 48, 16, high - 48 }, { wide - 16, 48, 16, high - 48 }, { 0, high - 16, wide, 16 } }) do
    local x, y, w, h = unpack(box)
    c:box(RED[4], x, y, w, h)
    c:box(RED[5], x, y, w, 1)
    if w > h then
      c:box(INK, 14, y, w - 28, 1)
      c:box(RED[1], 15, y + 1, w - 30, 2)
      c:box(RED[3], 15, y + 3, w - 30, 6)
    else
      local inner = x == 0 and 15 or 0
      local from = x == 0 and 5 or 3
      c:box(RED[3], x + from, y, 8, h - 8)
      c:box(RED[1], x + (x == 0 and 13 or 1), y, 2, h - 14)
      c:box(INK, x + inner, y, 1, h - 15)
    end
  end
end

-- The heads of the great posts at the sides.
SkyGym.POSTS = { { 24, 120 }, { 344, 120 }, { 24, 216 }, { 344, 216 }, { 24, 312 }, { 344, 312 } }

local function head(c, x, y)
  for line = -11, 11 do
    for i = -11, 11 do
      local far = math.sqrt(i * i + line * line)
      local lit = far <= 7 and (i + line < -4 and GOLD[1] or i + line > 5 and GOLD[3] or GOLD[2])
      local tone = lit or far <= 8 and INK or (i + line < -6 and IRON[1] or i + line > 6 and IRON[4] or IRON[3])
      if far <= 11.4 then c:dot(far > 10.2 and INK or tone, x + i, y + line) end
    end
  end
end

local function draw()
  local wide, high = #SkyGym.ROWS[1] * CELL, #SkyGym.ROWS * CELL
  local picture = Picture.draw(wide, high, function(c)
    wall(c, wide)
    sides(c, wide, high)
    walks(c)
    mat(c)
    plate(c)
    for _, post in ipairs(SkyGym.POSTS) do head(c, post[1], post[2]) end
  end)
  for spot = 0, wide * high - 1 do picture.pixels[spot] = picture.pixels[spot] or SkyGym.HOLE end
  return picture
end

local DOOR = "11,22" -- what is past the door is the way out
local NEAR = { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }

local function isOpen(x, y)
  if SkyGym.letter(x, y) ~= "o" or x .. "," .. y == DOOR then return false end
  for _, way in ipairs(NEAR) do
    if SkyGym.letter(x + way[1], y + way[2]) == "." then return true end
  end
  return false
end

-- Every cell with nothing that is one step from a walk: there the player falls.
function SkyGym.falls()
  local out = {}
  for y = 0, #SkyGym.ROWS - 1 do
    for x = 0, #SkyGym.ROWS[1] - 1 do
      if isOpen(x, y) then out[#out + 1] = { x, y } end
    end
  end
  return out
end

-- One can step where one falls (src/SkyFall.lua).
local function solids()
  local out = {}
  for i, row in ipairs(SkyGym.ROWS) do out[i] = (row:gsub("[oWx]", "#")) end
  for _, cell in ipairs(SkyGym.falls()) do
    local row = out[cell[2] + 1]
    out[cell[2] + 1] = row:sub(1, cell[1]) .. "." .. row:sub(cell[1] + 2)
  end
  return out
end

-- `pieces`: those of src/Furniture.lua.
function SkyGym.add(pieces)
  pieces.skyWalks = { draw = draw, high = #SkyGym.ROWS, flat = true, worn = true,
    solid = solids() }
  return pieces
end

return SkyGym
