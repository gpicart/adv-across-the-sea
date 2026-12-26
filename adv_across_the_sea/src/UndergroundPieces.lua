-- What there is under Goldenrod City: its long tables and plants, the
-- shutters of the switch room and the switches themselves.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local UndergroundPieces = {}

local CELL = 16
local SILPH, CRATES = "building__silph_co", { { 0x099, 0x099 } }
local INK, WHITE, DARK = { 57, 57, 82 }, { 255, 255, 255 }, { 33, 33, 57 }
local STEEL = { { 222, 222, 231 }, { 181, 181, 198 }, { 140, 140, 165 }, { 99, 99, 132 }, { 74, 74, 99 } }
local YELLOW, RED = { { 255, 231, 115 }, { 222, 173, 41 } }, { { 255, 123, 107 }, { 222, 66, 74 }, { 148, 33, 57 } }
local GREEN = { { 189, 239, 132 }, { 107, 198, 90 }, { 57, 148, 82 }, { 33, 99, 66 } }
local CLOTH = { { 173, 222, 165 }, { 115, 189, 132 }, { 74, 140, 107 }, { 49, 99, 90 } }
local CLAY = { { 239, 165, 115 }, { 206, 115, 82 }, { 148, 74, 66 } }
local PETALS = { { 255, 140, 165 }, { 255, 222, 99 }, { 255, 255, 255 } }

local function slats(c, x, y, w, h)
  for line = 0, h - 1 do
    local tone = line % 5 == 0 and STEEL[1] or line % 5 == 3 and STEEL[4] or line % 5 == 4 and INK or STEEL[2]
    c:box(tone, x, y + line, w, 1)
  end
end

-- Lines of warning, aslant.
local function stripes(c, x, y, w, h)
  for line = 0, h - 1 do
    for column = 0, w - 1 do
      c:dot((column + line) % 8 < 4 and YELLOW[1] or DARK, x + column, y + line)
    end
  end
end

-- A shutter in a wall, two cells by two, seen from the front.
local function frontShutter()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    c:box(INK, 0, 0, 32, 32)
    c:box(STEEL[3], 1, 1, 30, 5)
    c:box(STEEL[1], 1, 1, 30, 1)
    slats(c, 2, 6, 28, 20)
    c:box(STEEL[4], 1, 6, 1, 25)
    c:box(STEEL[4], 30, 6, 1, 25)
    stripes(c, 2, 26, 28, 4)
    c:box(INK, 2, 25, 28, 1)
    c:box(INK, 1, 30, 30, 1)
  end)
end

-- One across a corridor, seen from its side, over the two cells it closes.
local function acrossShutter()
  return Picture.draw(CELL, CELL * 3, function(c)
    c:box(INK, 2, 8, 12, 39)
    c:box(STEEL[2], 3, 9, 10, 22)
    c:box(STEEL[1], 3, 9, 3, 22)
    c:box(STEEL[4], 11, 9, 2, 22)
    c:box(INK, 3, 31, 10, 1)
    slats(c, 3, 32, 10, 11)
    stripes(c, 3, 43, 10, 3)
  end)
end

-- A lever on the wall, and which one it is; the red one has none.
local function lever(tone)
  return function()
    return Picture.draw(CELL, CELL, function(c)
      c:box(INK, 2, 1, 12, 13)
      c:box(STEEL[2], 3, 2, 10, 11)
      c:box(STEEL[1], 3, 2, 10, 1)
      c:box(STEEL[4], 6, 4, 4, 8)
      c:box(INK, 7, 5, 2, 6)
      c:box(tone[1], 6, 4, 4, 3)
      c:box(tone[2], 6, 6, 4, 1)
    end)
  end
end

local function leaves(c, x, y, w, h, seed)
  for line = 0, h - 1 do
    for column = 0, w - 1 do
      local at = (column * 5 + line * 7 + seed) % 11
      c:dot(GREEN[at < 2 and 1 or at < 7 and 2 or at < 10 and 3 or 4], x + column, y + line)
    end
  end
end

-- A box of plants, a cell wide and `high` cells long; with flowers or not.
local function box(high, flowers)
  return function()
    local h = high * CELL
    return Picture.draw(CELL, h + 4, function(c)
      c:box(INK, 1, 1, 14, h + 2)
      leaves(c, 2, 2, 12, h - 7, high)
      c:box(INK, 2, h - 5, 12, 1)
      c:box(CLAY[1], 2, h - 4, 12, 2)
      c:box(CLAY[2], 2, h - 2, 12, 3)
      c:box(CLAY[3], 2, h + 1, 12, 1)
      for i = 0, flowers and high * 3 - 1 or -1 do
        local x, y = 3 + i * 5 % 9, 3 + i * 4 % (h - 10)
        c:box(PETALS[i % 3 + 1], x, y, 3, 3)
        c:dot(YELLOW[2], x + 1, y + 1)
      end
    end)
  end
end

-- A long table where one sits on both sides, `high` cells of it.
local function longTable(high)
  return function()
    local h = high * CELL
    return Picture.draw(CELL, h + 2, function(c)
      c:box(INK, 0, 0, 16, h + 1)
      c:box(CLOTH[2], 1, 1, 14, h - 7)
      c:box(CLOTH[1], 1, 1, 14, 1)
      c:box(CLOTH[1], 1, 1, 1, h - 7)
      c:box(CLOTH[3], 14, 2, 1, h - 8)
      for y = 6, h - 14, 12 do c:box(CLOTH[1], 4, y, 7, 1) end
      c:box(CLOTH[4], 1, h - 6, 14, 5)
      for x = 2, 13, 3 do c:box(CLOTH[3], x, h - 6, 2, 5) end
    end)
  end
end

local function seat()
  return Picture.draw(CELL, CELL, function(c)
    c:box(STEEL[5], 3, 13, 11, 2)
    c:box(INK, 2, 3, 12, 11)
    c:box(RED[2], 3, 4, 10, 7)
    c:box(RED[1], 3, 4, 10, 2)
    c:box(RED[3], 3, 11, 10, 2)
    c:box(WHITE, 4, 5, 3, 1)
  end)
end

-- Steps in the floor, up or down: a cell.
local function steps(isUp)
  return function()
    return Picture.draw(CELL, CELL, function(c)
      c:box(INK, 0, 0, 16, 16)
      c:box(STEEL[3], 1, 1, 14, 14)
      c:box(DARK, 2, 2, 12, 13)
      for i = 0, 3 do
        local inset = isUp and 0 or i
        c:box(STEEL[isUp and 4 - i or i + 1], 2 + inset, 2 + i * 3, 12 - inset * 2, 3)
        c:box(INK, 2 + inset, 4 + i * 3, 12 - inset * 2, 1)
      end
    end)
  end
end

-- An iron door in the wall, with a lock.
local function ironDoor()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 0, 3, 16, 29)
    c:box(STEEL[3], 1, 4, 14, 28)
    c:box(STEEL[1], 1, 4, 14, 1)
    c:box(STEEL[2], 2, 6, 12, 25)
    c:box(STEEL[4], 3, 8, 10, 9)
    c:box(STEEL[3], 4, 9, 8, 7)
    c:box(STEEL[4], 3, 25, 10, 5)
    c:box(YELLOW[2], 11, 19, 2, 4)
    c:box(DARK, 11, 21, 2, 1)
  end)
end

-- The same way once it is open, or one that never had a door.
local function darkWay()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 0, 3, 16, 29)
    c:box(STEEL[2], 1, 4, 14, 28)
    c:box(DARK, 2, 6, 12, 26)
    c:box(STEEL[5], 2, 27, 12, 5)
    c:box(STEEL[4], 2, 30, 12, 2)
  end)
end

-- What says that nobody may pass.
local function board()
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 0, 2, 16, 10)
    c:box(WHITE, 1, 3, 14, 8)
    c:box(RED[2], 1, 3, 14, 2)
    c:box(STEEL[3], 3, 6, 10, 1)
    c:box(STEEL[3], 3, 8, 8, 1)
  end)
end

-- The two leaves of a lift, with the lamps of its floors.
local function liftDoor()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    c:box(INK, 0, 1, 32, 31)
    c:box(STEEL[3], 1, 2, 30, 29)
    c:box(STEEL[1], 1, 2, 30, 1)
    c:box(INK, 9, 3, 14, 5)
    for i = 0, 3 do c:box(i == 0 and YELLOW[1] or STEEL[5], 11 + i * 3, 4, 2, 3) end
    c:box(INK, 3, 9, 26, 22)
    for _, x in ipairs({ 4, 17 }) do
      c:box(STEEL[2], x, 10, 11, 21)
      c:box(STEEL[1], x, 10, 2, 21)
      c:box(STEEL[4], x + 10, 10, 1, 21)
      c:box(STEEL[3], x + 3, 13, 5, 13)
    end
  end)
end

-- What one wipes one's feet on by the street.
local function streetMat()
  return Picture.draw(CELL * 2, CELL, function(c)
    c:box(INK, 1, 1, 30, 14)
    c:box(RED[2], 2, 2, 28, 12)
    c:box(RED[1], 2, 2, 28, 1)
    c:box(YELLOW[1], 4, 4, 24, 1)
    c:box(YELLOW[1], 4, 11, 24, 1)
    c:box(YELLOW[1], 4, 4, 1, 8)
    c:box(YELLOW[1], 27, 4, 1, 8)
    c:box(RED[3], 2, 13, 28, 1)
  end)
end

function UndergroundPieces.add(pieces)
  pieces.frontShutter = { draw = frontShutter, high = 2, solid = { "##", "##" } }
  pieces.acrossShutter = { draw = acrossShutter, high = 3, solid = { ".", "#", "#" } }
  for name, tone in pairs({ lever = YELLOW, redLever = RED }) do
    pieces[name] = { draw = lever(tone), high = 1, flat = true }
  end
  for high = 1, 2 do
    local solid = high == 1 and { "#" } or { "#", "#" }
    pieces["plantBox" .. high] = { draw = box(high), high = high, solid = solid, flat = true }
    pieces["flowerBox" .. high] = { draw = box(high, true), high = high, solid = solid, flat = true }
  end
  pieces.longTable = { draw = longTable(3), high = 3, solid = { "c", "c", "c" }, flat = true }
  pieces.redSeat = { draw = seat, high = 1, flat = true }
  pieces.cellarUp = { draw = steps(true), high = 1, flat = true }
  pieces.cellarDown = { draw = steps(false), high = 1, flat = true }
  pieces.ironDoor = { draw = ironDoor, high = 2, solid = { "#", "#" }, flat = true }
  pieces.darkWay = { draw = darkWay, high = 2, flat = true }
  pieces.noEntry = { draw = board, high = 1, flat = true }
  pieces.liftDoor = { draw = liftDoor, high = 2, flat = true }
  pieces.streetMat = { draw = streetMat, high = 1, flat = true }
  pieces.crateRow = { rows = CRATES, solid = { "##" }, pair = SILPH, whole = true }
  pieces.crateStack = { rows = { CRATES[1], CRATES[1] }, solid = { "##", "##" }, pair = SILPH, whole = true }
  return pieces
end

return UndergroundPieces
