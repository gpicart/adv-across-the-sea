-- Johto's buildings, each a picture to stand on a map (src/MapThings.lua).
-- HeartGold and SoulSilver were the model for how they look; every line here
-- is drawn anew.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local JohtoHouses = {}

local GREEN = { { 104, 200, 168 }, { 88, 184, 152 }, { 72, 168, 136 }, { 56, 152, 120 }, { 40, 128, 104 },
  { 24, 104, 80 } }
local BLUE = { { 88, 184, 208 }, { 72, 168, 192 }, { 56, 152, 176 }, { 40, 136, 160 }, { 24, 112, 136 },
  { 16, 96, 120 } }
local LOGS = { { 208, 168, 112 }, { 184, 144, 96 }, { 144, 104, 64 } }
local OAK = { { 200, 160, 88 }, { 160, 120, 64 }, { 120, 80, 40 } }
local BOARDS = { { 192, 200, 176 }, { 168, 176, 152 }, { 136, 144, 120 } }
local CREAM = { { 216, 208, 160 }, { 192, 184, 136 } }
local FRAME = { { 200, 208, 192 }, { 176, 184, 168 } }
local TEAL = { { 48, 120, 144 }, { 32, 96, 120 }, { 16, 72, 88 } }
local RED = { { 200, 80, 24 }, { 184, 64, 8 }, { 136, 32, 0 } }
local BRICK, PLINTH, STONE = { 160, 96, 64 }, { 0, 128, 160 }, { 160, 160, 176 }
local STEPS = { { 208, 184, 136 }, { 176, 144, 96 }, { 136, 112, 72 } }

-- Flat at the ridge and then down to the sides.
local function hipped(flat, high)
  return function(away) return away <= flat and 0 or (away - flat) / (1 - flat) * high end
end

-- A point, with the sides a little hollow.
local function pointed(high)
  return function(away) return high * away ^ 0.82 end
end

-- A home of four cells, its door on the second one.
function JohtoHouses.cabin()
  local roof = { w = 72, deep = 34, seam = 6, rough = 1, edge = hipped(0.36, 15) }
  return Picture.draw(78, 78, function(c)
    Parts.shadow(c, Picture.SHADE, 8, 60, 69, 17)
    Parts.wall(c, LOGS, 6, 0, { w = 60, inset = 6, foot = 67, roof = roof })
    c:box(LOGS[3], 10, 50, 52, 2)
    c:box(LOGS[1], 10, 49, 52, 1)
    Parts.post(c, LOGS, 7, 51, 6, 19, PLINTH)
    Parts.post(c, LOGS, 59, 51, 6, 19, PLINTH)
    c:box(PLINTH, 14, 65, 44, 2)
    Parts.door(c, TEAL, 20, 52, 16, 15)
    Parts.window(c, FRAME, 40, 52, 16, 11, 1)
    c:box(FRAME[1], 30, 39, 12, 5)
    c:box(Parts.INK, 33, 40, 6, 2)
    Parts.roof(c, GREEN, 0, 0, roof)
  end)
end

-- The porch of the player's home: a second roof in front of the first.
local function porch(c, x, y, w, high)
  local middle = (w - 1) / 2
  for column = 0, w - 1 do
    local away = math.abs(column - middle) / middle
    local top = math.floor(high * away + 0.5)
    for line = 0, 18 do
      local tone = math.min(5, 2 + math.floor(away * 4)) + (column % 7 == 0 and 1 or 0)
      local color = line > 13 and STONE or line > 11 and CREAM[1] or BLUE[tone]
      if column == 0 or column == w - 1 then color = Parts.INK end
      c:dot(color, x + column, y + top + line - 14)
    end
  end
end

-- The wall inside the porch's point, from under its roof down to `foot`.
local function front(c, x, y, w, high, foot)
  local middle = (w - 1) / 2
  for column = 0, w - 1 do
    local top = math.floor(high * math.abs(column - middle) / middle + 0.5)
    for line = y + top, foot do
      local board = (foot - line) % 6
      c:dot(OAK[board == 0 and 3 or board == 5 and 1 or 2], x + column, line)
    end
  end
end

-- The player's, of five cells: two roofs, a balcony and a red door on the
-- second cell.
function JohtoHouses.playersHome()
  local roof = { w = 92, deep = 58, seam = 8, rough = 1.5, edge = pointed(27), shaded = true }
  return Picture.draw(98, 114, function(c)
    Parts.shadow(c, Picture.SHADE, 8, 92, 89, 21)
    Parts.roof(c, BLUE, 0, 0, roof)
    front(c, 6, 52, 80, 36, 101)
    c:box(Parts.INK, 7, 88, 1, 15)
    c:box(Parts.INK, 84, 88, 1, 15)
    c:box(STONE, 8, 99, 76, 3)
    c:box(Parts.INK, 8, 102, 76, 1)
    Parts.window(c, CREAM, 31, 66, 30, 10, 2)
    c:box(OAK[1], 22, 77, 48, 3)
    for column = 25, 66, 7 do c:box(OAK[3], column, 80, 3, 4) end
    c:box(OAK[1], 16, 84, 60, 2)
    c:box(OAK[3], 16, 86, 60, 2)
    Parts.door(c, RED, 22, 86, 17, 16)
    Parts.window(c, CREAM, 46, 88, 24, 11, 2)
    Parts.post(c, OAK, 11, 88, 6, 17, BRICK)
    Parts.post(c, OAK, 75, 88, 6, 17, BRICK)
    porch(c, 0, 50, 92, 40)
  end)
end

local function chimney(c, x, y)
  c:box(Parts.INK, x - 1, y - 1, 15, 20)
  c:box(STEPS[1], x, y, 13, 10)
  c:box({ 24, 24, 56 }, x + 2, y + 2, 9, 6)
  c:box(STEPS[3], x, y + 10, 13, 5)
  c:box({ 128, 64, 40 }, x, y + 15, 13, 3)
end

-- The stairs up to where Elm lives, with a rail.
local function stairs(c, x, y, w, h)
  c:box(Parts.INK, x, y, w, h)
  c:box(GREEN[4], x, y + 1, w - 1, 4)
  c:box(GREEN[4], x + w - 5, y + 1, 4, h - 2)
  c:box(GREEN[6], x + w - 5, y + 5, 1, h - 6)
  for line = y + 5, y + h - 2 do
    local tone = (line - y) % 5
    c:box(STEPS[tone == 0 and 1 or tone == 4 and 3 or 2], x, line, w - 5, 1)
  end
end

local function tanks(c, x, y, h)
  c:box(Parts.INK, x, y, 9, h)
  c:box({ 0, 96, 168 }, x + 1, y + 1, 6, h - 2)
  c:box({ 32, 160, 216 }, x + 2, y + 1, 2, h - 2)
  for line = y + 8, y + h - 4, 10 do c:box({ 208, 128, 16 }, x + 1, line, 6, 2) end
end

-- What is on the ground floor of the laboratory.
local function shopfront(c)
  c:box(BOARDS[3], 14, 78, 60, 2)
  c:box({ 216, 216, 208 }, 12, 76, 64, 2)
  c:box(BRICK, 12, 95, 64, 2)
  Parts.door(c, RED, 17, 82, 17, 15, true)
  Parts.awning(c, GREEN, 15, 79, 22, 8)
  Parts.window(c, FRAME, 44, 84, 24, 12, 1)
  Parts.awning(c, GREEN, 43, 80, 26, 5)
  c:box(GREEN[5], 43, 95, 26, 2)
end

-- Elm's laboratory, of seven cells, its door on the second one: he works
-- below and lives upstairs.
function JohtoHouses.lab()
  local roof = { w = 88, deep = 48, seam = 9, edge = hipped(0.42, 13) }
  return Picture.draw(118, 109, function(c)
    Parts.shadow(c, Picture.SHADE, 6, 88, 105, 20)
    stairs(c, 82, 34, 25, 64)
    Parts.wall(c, BOARDS, 6, 0, { w = 77, inset = 6, foot = 97, roof = roof })
    Parts.window(c, FRAME, 18, 58, 22, 13, 3)
    Parts.window(c, FRAME, 49, 58, 22, 13, 3)
    shopfront(c)
    Parts.post(c, BOARDS, 7, 60, 6, 40, BRICK)
    Parts.post(c, BOARDS, 76, 60, 6, 40, BRICK)
    Parts.roof(c, GREEN, 0, 0, roof)
    chimney(c, 6, 2)
    chimney(c, 6, 24)
    tanks(c, 108, 52, 44)
  end)
end

return JohtoHouses
