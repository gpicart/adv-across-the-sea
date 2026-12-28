-- What makes a place of the halls and the offices of the RADIO TOWER: the city
-- at the windows, lower at each floor, plants, posters of the shows, and the
-- machine at the entrance.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local StudioDecor = {}

local CELL = 16
local INK, WHITE, CREAM, STEEL, BLUE = T.INK, T.WHITE, T.CREAM, T.STEEL, T.BLUE
local GLASS, GOLD, ROSE, NIGHT, LAMPS = T.GLASS, T.GOLD, T.ROSE, T.NIGHT, T.LAMPS
local SKY = { { 126, 178, 231 }, { 156, 202, 243 }, { 193, 225, 250 }, { 228, 243, 252 } }
local CITY = { { 160, 180, 214 }, { 126, 148, 191 }, { 236, 209, 148 } }

local function cloud(c, x, y, w)
  c:box(WHITE, x + 2, y, w - 5, 1)
  c:box(WHITE, x + 1, y + 1, w - 2, 1)
  c:box(SKY[4], x, y + 2, w, 1)
end

-- The houses in front of the window: `low`, how far down they are.
local function city(c, x, y, w, bottom, low, seed)
  local at = x
  while at < x + w do
    local wide = 4 + math.floor(c.chance(at, seed, 1) * 5)
    local top = y + low + math.floor(c.chance(at, seed, 2) * 6)
    local near = c.chance(at, seed, 3) > 0.45
    local right = math.min(wide, x + w - at)
    c:box(CITY[near and 2 or 1], at, top, right, bottom - top)
    for line = top + 2, bottom - 1, 3 do
      for column = at + 1, at + right - 2, 2 do
        if c.chance(column, line, seed) > 0.4 then c:dot(near and CITY[3] or SKY[4], column, line) end
      end
    end
    at = at + wide
  end
end

-- A window `wide` cells wide on a floor.
local function window(wide, number)
  local w = wide * CELL
  return Picture.draw(w, CELL * 2, function(c)
    c:box(INK, 1, 6, w - 2, 17)
    c:box(CREAM[1], 2, 7, w - 4, 15)
    for line = 8, 20 do c:box(SKY[math.min(4, 1 + math.floor((line - 8) / 3.4))], 3, line, w - 6, 1) end
    cloud(c, 5 + number * 3 % 9, 9 + number % 2, 9)
    if wide > 2 then cloud(c, 28 + number * 2 % 5, 10 - number % 2, 11) end
    city(c, 3, 8, w - 6, 21, 1 + number * 1.6, number * 7)
    for x = CELL, w - 2, CELL do c:box(CREAM[1], x - 1, 8, 2, 13) c:box(CREAM[3], x + 1, 8, 1, 13) end
    c:box(CREAM[3], 3, 8, w - 6, 1)
    c:box(INK, 0, 21, w, 4)
    c:box(CREAM[1], 1, 22, w - 2, 1)
    c:box(CREAM[3], 1, 23, w - 2, 1)
  end)
end

-- The same canvas, with all of it `by` pixels to a side.
local function beside(c, by)
  return { box = function(_, tone, x, y, w, h) c:box(tone, x + by, y, w, h) end,
    dot = function(_, tone, x, y) c:dot(tone, x + by, y) end }
end

local function poster(c, tones)
  c:box(T.shade(tones[3], 0.8), 3, 8, 12, 15)
  c:box(INK, 2, 7, 12, 15)
  c:box(tones[2], 3, 8, 10, 13)
  c:box(tones[1], 3, 8, 10, 1)
end

-- What the posters of the shows have.
local SHOWS = {
  microphone = { T.TEAL, function(c)
    c:box(CREAM[1], 6, 10, 4, 5) c:box(STEEL[3], 6, 12, 4, 1) c:box(INK, 7, 15, 2, 2)
    c:box(CREAM[1], 5, 17, 6, 1) c:box(GOLD[1], 4, 19, 8, 1)
  end },
  note = { ROSE, function(c)
    c:box(CREAM[1], 7, 10, 1, 6) c:box(CREAM[1], 7, 10, 4, 2) c:box(CREAM[1], 11, 11, 1, 4)
    c:box(CREAM[1], 5, 15, 3, 2) c:box(CREAM[1], 9, 14, 3, 2) c:box(GOLD[1], 4, 19, 8, 1)
  end },
  ball = { BLUE, function(c)
    T.disc(c, { LAMPS[1], ROSE[3] }, 8, 13, 3, 3, INK)
    c:box(WHITE, 6, 14, 5, 2) c:box(INK, 5, 13, 7, 1) c:box(WHITE, 8, 13, 1, 1)
    c:box(CREAM[1], 4, 18, 8, 1) c:box(GOLD[1], 5, 20, 6, 1)
  end },
  star = { { GOLD[1], GOLD[2], GOLD[3] }, function(c)
    c:box(WHITE, 7, 9, 2, 2) c:box(WHITE, 6, 11, 4, 1) c:box(WHITE, 4, 12, 8, 1) c:box(WHITE, 5, 13, 6, 1)
    c:box(WHITE, 5, 14, 6, 1) c:box(WHITE, 5, 15, 2, 1) c:box(WHITE, 9, 15, 2, 1) c:box(WHITE, 4, 16, 2, 1)
    c:box(WHITE, 10, 16, 2, 1)
    c:box(T.WINE[3], 4, 19, 8, 1)
  end },
}

-- What there is on a floor, with its number.
local function board()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(BLUE[3], 2, 9, 14, 13)
    T.round(c, { STEEL[2], NIGHT[1], NIGHT[2] }, 1, 7, 14, 14)
    c:box(GOLD[2], 3, 9, 10, 2)
    for i = 0, 2 do
      c:box(LAMPS[i + 2], 3, 13 + i * 2, 2, 1)
      c:box(STEEL[1], 6, 13 + i * 2, 7 - i % 2 * 2, 1)
    end
  end)
end

local function clock()
  return Picture.draw(CELL, CELL * 2, function(c)
    T.disc(c, { BLUE[3] }, 9, 15, 6, 6)
    T.disc(c, { WHITE, WHITE, CREAM[1], CREAM[2] }, 8, 14, 6, 6, INK)
    c:box(INK, 8, 10, 1, 5) c:box(ROSE[3], 8, 14, 4, 1)
    for _, dot in ipairs({ { 8, 9 }, { 13, 14 }, { 8, 19 }, { 3, 14 } }) do c:dot(STEEL[4], dot[1], dot[2]) end
  end)
end

-- The PC that anybody can use.
local function terminal()
  return Picture.draw(CELL, CELL * 3, function(c)
    T.shadow(c, 0, 6, 16, 34)
    T.round(c, STEEL, 0, 3, 16, 37)
    c:box(T.BLUE[5], 1, 4, 14, 7)
    T.write(c, "PC", WHITE, 5, 5)
    c:box(INK, 1, 11, 14, 12)
    c:box(NIGHT[1], 2, 12, 12, 10)
    c:box(GLASS[4], 3, 13, 10, 8) c:box(GLASS[3], 3, 13, 10, 2)
    c:box(WHITE, 4, 16, 6, 1) c:box(GLASS[1], 4, 18, 8, 1)
    c:box(INK, 0, 25, 16, 6)
    c:box(STEEL[1], 1, 26, 14, 4)
    for i = 0, 5 do c:box(STEEL[4], 2 + i * 2, 27 + i % 2, 1, 1) end
    c:box(STEEL[4], 2, 32, 12, 6) c:box(STEEL[5], 3, 34, 10, 1) c:box(LAMPS[3], 12, 36, 1, 1)
  end)
end

-- What one can win, behind a glass with lights.
local function prizes()
  return Picture.draw(CELL * 2, CELL * 3, function(c)
    T.shadow(c, 0, 8, 32, 38)
    T.round(c, T.MAPLE, 0, 6, 32, 41)
    c:box(ROSE[2], 1, 8, 30, 7) c:box(ROSE[1], 1, 8, 30, 1) c:box(ROSE[3], 1, 14, 30, 1)
    T.write(c, "PRIZES", WHITE, 5, 9)
    c:box(INK, 2, 16, 28, 22)
    for shelf = 0, 1 do
      local y = 17 + shelf * 10
      c:box(GLASS[2], 3, y, 26, 9) c:box(GLASS[1], 3, y, 26, 2) c:box(T.MAPLE[1], 3, y + 8, 26, 1)
    end
    for i, tone in ipairs({ LAMPS[1], T.BLUE[4], GOLD[2] }) do
      local x = i * 9 - 4
      T.disc(c, { tone, T.shade(tone, 0.8) }, x + 2, 21, 2, 2, INK)
      c:box(WHITE, x + 1, 22, 3, 1)
      c:box(INK, x - 1, 28, 7, 7) c:box(({ T.TEAL, ROSE, GOLD })[i][2], x, 29, 5, 5) c:box(WHITE, x + 2, 29, 1, 5)
    end
    for i = 0, 12 do c:dot(WHITE, 4 + i, 36 - i) end
    c:box(T.MAPLE[4], 2, 40, 28, 5) c:box(T.MAPLE[3], 2, 40, 28, 1) c:box(GOLD[2], 14, 42, 4, 1)
  end)
end

-- The mat of the door, `wide` cells.
local function doormat()
  return Picture.draw(CELL * 3, CELL + 6, function(c)
    c:box(INK, 2, 0, 44, 22)
    c:box(T.WINE[1], 3, 1, 42, 20) c:box(GOLD[2], 5, 3, 38, 16) c:box(T.WINE[2], 6, 4, 36, 14)
    for x = 8, 38, 6 do c:box(T.WINE[3], x, 10, 3, 1) c:box(T.WINE[3], x + 1, 9, 1, 3) end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function StudioDecor.add(pieces)
  for number = 1, 5 do
    for wide = 2, 4 do
      pieces["window" .. wide .. "on" .. number] = { draw = function() return window(wide, number) end, high = 2,
        flat = true }
    end
  end
  for name, show in pairs(SHOWS) do
    for side, x in pairs({ Poster = 0, PosterLeft = -2 }) do
      pieces[name .. side] = { draw = function()
        return Picture.draw(CELL, CELL * 2, function(c)
          local moved = beside(c, x)
          poster(moved, show[1])
          show[2](moved)
        end)
      end, high = 2, flat = true }
    end
  end
  pieces.floorBoard = { draw = board, high = 2, flat = true }
  pieces.wallClock = { draw = clock, high = 2, flat = true }
  pieces.terminal = { draw = terminal, high = 3, solid = { ".", "p", "." }, flat = true }
  pieces.prizeStand = { draw = prizes, high = 3, solid = { "", "##", "##" } }
  pieces.towerMat = { draw = doormat, high = 2, flat = true }
  return pieces
end

return StudioDecor
