-- What we draw for Goldenrod's RADIO TOWER, on the floor of Kanto's offices:
-- the desk of the entrance, the studios with their glass, racks of music, and
-- the shutter that closes the way up.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local RadioPieces = {}

local CELL = 16
local INK, WHITE = { 66, 66, 99 }, { 255, 255, 255 }
local STEEL = { { 231, 231, 239 }, { 189, 189, 206 }, { 148, 148, 173 }, { 107, 107, 140 }, { 74, 74, 107 } }
local CREAM = { { 255, 255, 222 }, { 247, 239, 156 }, { 222, 198, 107 }, { 173, 148, 74 } }
local OAK = { { 239, 198, 140 }, { 222, 173, 107 }, { 189, 132, 82 }, { 140, 90, 66 } }
local PANE = { { 239, 255, 255 }, { 189, 231, 255 }, { 132, 198, 247 }, { 90, 156, 222 } }
local PINK = { { 255, 181, 206 }, { 231, 99, 148 }, { 165, 57, 115 } }
local LAMPS = { { 255, 99, 90 }, { 255, 222, 74 }, { 107, 231, 132 }, { 107, 206, 255 } }
local TINTS = { PINK[2], LAMPS[4], LAMPS[2], { 140, 107, 206 }, LAMPS[3], { 255, 156, 74 }, WHITE }

-- A thing with the light on its left and its top.
local function box(c, tones, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(tones[2], x + 1, y + 1, w - 2, h - 2)
  c:box(tones[1], x + 1, y + 1, w - 2, 1)
  c:box(tones[1], x + 1, y + 1, 1, h - 2)
  c:box(tones[3], x + w - 2, y + 2, 1, h - 3)
end

-- The desk of the entrance: a long top with an arm down each side, open below.

local DESK = { wide = 160, high = 64, top = 10, arm = 14 }

local function deskTop(c, x, y, w, h)
  box(c, CREAM, x, y, w, h)
  c:box(CREAM[3], x + 2, y + h - 2, w - 4, 1)
end

local function deskFace(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(STEEL[3], x + 1, y, w - 2, h - 1)
  c:box(STEEL[2], x + 1, y, w - 2, 1)
  c:box(STEEL[5], x + 1, y + h - 2, w - 2, 1)
end

local function screen(c, x, y)
  box(c, STEEL, x, y, 14, 12)
  c:box(INK, x + 2, y + 2, 10, 7)
  c:box(PANE[4], x + 3, y + 3, 8, 5)
  c:box(PANE[2], x + 3, y + 3, 5, 1)
  c:box(PANE[2], x + 4, y + 5, 6, 1)
  c:box(STEEL[4], x + 4, y + 12, 6, 2)
end

local function reception()
  return Picture.draw(DESK.wide, DESK.high, function(c)
    local armRight = DESK.wide - DESK.arm - 1
    for _, x in ipairs({ 1, armRight }) do
      deskTop(c, x, DESK.top, DESK.arm, 45)
      deskFace(c, x, DESK.top + 44, DESK.arm, 9)
    end
    deskTop(c, 1, DESK.top, DESK.wide - 2, 15)
    deskFace(c, DESK.arm, DESK.top + 14, DESK.wide - 2 * DESK.arm, 8)
    c:box(CREAM[2], 3, DESK.top + 12, DESK.arm - 4, 4)
    c:box(CREAM[2], armRight + 2, DESK.top + 12, DESK.arm - 4, 4)
    for x = 24, DESK.wide - 30, 22 do c:box(STEEL[4], x, DESK.top + 16, 1, 4) end
    screen(c, 80, 1)
    c:box(WHITE, 40, 14, 9, 6)
    c:box(STEEL[3], 41, 16, 6, 1)
    c:box(STEEL[3], 41, 18, 5, 1)
    box(c, PINK, 120, 12, 8, 8)
    c:box(WHITE, 122, 14, 3, 3)
  end)
end

-- Boards of light wood, for a studio of `wide` by `high` cells.
local function boards(wide, high)
  return Picture.draw(wide * CELL, high * CELL, function(c)
    c:box(OAK[2], 0, 0, wide * CELL, high * CELL)
    for y = 0, high * CELL - 1, 8 do
      c:box(OAK[1], 0, y, wide * CELL, 1)
      c:box(OAK[3], 0, y + 7, wide * CELL, 1)
      for x = (y / 8) % 2 * 16 + 9, wide * CELL - 1, 32 do c:box(OAK[3], x, y, 1, 7) end
    end
    c:box(OAK[4], 0, 0, wide * CELL, 1)
  end)
end

-- The glass of a studio, `wide` cells of it.
local function glass(wide)
  local w = wide * CELL
  return Picture.draw(w, CELL * 2, function(c)
    c:box(INK, 0, 0, w, 32)
    c:box(STEEL[1], 1, 1, w - 2, 5)
    c:box(STEEL[2], 1, 4, w - 2, 2)
    c:box(INK, 1, 6, w - 2, 1)
    for x = 0, w - 1, CELL do
      c:box(PANE[3], x + 1, 7, CELL - 2, 18)
      c:box(PANE[2], x + 1, 7, CELL - 2, 3)
      for i = 0, 9 do
        c:box(PANE[1], x + 12 - i, 9 + i, 2, 1)
        if i < 6 then c:box(PANE[2], x + 13 - i, 15 + i, 1, 1) end
      end
      c:box(STEEL[2], x, 7, 1, 18)
      c:box(INK, x + CELL - 1, 7, 1, 18)
    end
    c:box(INK, 0, 25, w, 1)
    c:box(STEEL[3], 1, 26, w - 2, 4)
    c:box(STEEL[2], 1, 26, w - 2, 1)
  end)
end

-- What plays the music: a cell wide.
local function rack()
  return Picture.draw(CELL, CELL * 2, function(c)
    box(c, STEEL, 0, 3, 16, 28)
    for i = 0, 1 do
      local y = 6 + i * 10
      c:box(INK, 2, y, 12, 8)
      for _, x in ipairs({ 5, 10 }) do
        c:box(STEEL[2], x - 2, y + 1, 4, 5)
        c:box(STEEL[5], x - 1, y + 2, 2, 3)
      end
      c:box(LAMPS[i + 1], 3, y + 6, 10, 1)
    end
    for i = 0, 3 do c:box(LAMPS[i + 1], 3 + i * 3, 27, 2, 2) end
  end)
end

local function microphone(c, x, y)
  c:box(INK, x, y, 8, 8)
  c:box(STEEL[3], x + 1, y + 1, 6, 6)
  c:box(STEEL[1], x + 2, y + 1, 2, 3)
  c:box(STEEL[5], x + 1, y + 5, 6, 1)
  c:box(INK, x + 3, y + 8, 2, 6)
  c:box(INK, x, y + 13, 8, 2)
end

-- The table where they talk, two cells by two, and a little over the one
-- behind it.
local function studioTable()
  return Picture.draw(CELL * 2, CELL * 3, function(c)
    box(c, STEEL, 0, 8, 32, 32)
    c:box(STEEL[3], 2, 37, 28, 1)
    c:box(INK, 0, 40, 32, 7)
    c:box(STEEL[4], 1, 40, 30, 5)
    c:box(STEEL[3], 1, 40, 30, 1)
    c:box(STEEL[5], 5, 42, 9, 2)
    c:box(STEEL[5], 18, 42, 9, 2)
    microphone(c, 4, 3)
    microphone(c, 19, 3)
    for i, x in ipairs({ 4, 17 }) do
      c:box(STEEL[4], x + 1, 24, 11, 11)
      c:box(WHITE, x, 23, 11, 11)
      for line = 25, 31, 2 do c:box(STEEL[3], x + 2, line, 5 + (line * i) % 4, 1) end
    end
  end)
end

-- Records and tapes up to the wall, `wide` cells of them.
local function records(wide)
  return Picture.draw(wide * CELL, CELL * 2 + 8, function(c)
    for cell = 0, wide - 1 do
      local left = cell * CELL
      box(c, STEEL, left, 0, CELL, 39)
      for shelf = 0, 2 do
        local y = 5 + shelf * 11
        c:box(INK, left + 2, y, 12, 9)
        for i = 0, 5 do
          local tone = TINTS[(cell * 5 + shelf * 3 + i * 2 + math.floor(i / 3)) % #TINTS + 1]
          c:box(tone, left + 2 + i * 2, y + 1 + (i + shelf) % 3 % 2, 1, 8 - (i + shelf) % 3 % 2)
          c:box(STEEL[4], left + 3 + i * 2, y + 2, 1, 7)
        end
      end
    end
  end)
end

-- What one can win, in a case of two cells by two.
local function prizes()
  return Picture.draw(CELL * 2, CELL * 3, function(c)
    box(c, STEEL, 0, 10, 32, 37)
    c:box(PINK[2], 1, 11, 30, 4)
    c:box(PINK[1], 1, 11, 30, 1)
    for i = 0, 5 do
      local x, y = 2 + i % 3 * 10, 17 + math.floor(i / 3) * 11
      c:box(INK, x, y, 8, 9)
      c:box(PANE[2], x + 1, y + 1, 6, 7)
      c:box(INK, x + 2, y + 3, 4, 4)
      c:box(TINTS[i + 1], x + 3, y + 3, 2, 3)
    end
    c:box(STEEL[4], 2, 40, 28, 4)
  end)
end

-- A desk of the offices, two cells wide; `hasScreen`, or a drawer and papers.
local function officeDesk(hasScreen)
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    box(c, CREAM, 0, 9, 32, 13)
    c:box(INK, 0, 21, 32, 10)
    c:box(STEEL[2], 1, 22, 30, 8)
    c:box(STEEL[1], 1, 22, 30, 1)
    c:box(STEEL[4], 1, 29, 30, 1)
    for _, x in ipairs({ 3, 18 }) do
      c:box(STEEL[3], x, 24, 11, 4)
      c:box(INK, x + 4, 25, 3, 1)
    end
    c:box(WHITE, 3, 11, 8, 8)
    for y = 13, 17, 2 do c:box(STEEL[3], 4, y, 5, 1) end
    if hasScreen then return screen(c, 15, 2) end
    box(c, PINK, 23, 11, 5, 6)
    c:box(TINTS[2], 14, 12, 6, 7)
    c:box(WHITE, 15, 13, 4, 1)
  end)
end

-- That of the DIRECTOR: three cells wide, with an arm up on its left.
local function directorDesk()
  return Picture.draw(CELL * 3, CELL * 3, function(c)
    box(c, OAK, 0, 6, 14, 36)
    box(c, OAK, 0, 26, 48, 14)
    c:box(OAK[2], 2, 24, 10, 6)
    c:box(INK, 0, 39, 48, 9)
    c:box(OAK[3], 1, 40, 46, 7)
    c:box(OAK[4], 1, 46, 46, 1)
    for x = 15, 32, 16 do c:box(OAK[4], x, 41, 1, 5) end
    screen(c, 1, 0)
    c:box(WHITE, 18, 29, 9, 8)
    for y = 31, 35, 2 do c:box(STEEL[3], 20, y, 5, 1) end
    box(c, CREAM, 34, 28, 9, 7)
    c:box(LAMPS[1], 36, 30, 2, 2)
  end)
end

local function roundTable()
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 2, 1, 12, 12)
    c:box(INK, 1, 3, 14, 8)
    c:box(STEEL[1], 3, 2, 10, 9)
    c:box(WHITE, 2, 3, 12, 6)
    c:box(STEEL[3], 3, 11, 10, 1)
    c:box(INK, 6, 13, 4, 3)
  end)
end

-- What is written on the wall about a floor.
local function noticeBoard()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 1, 9, 14, 13)
    c:box(PINK[2], 2, 10, 12, 3)
    c:box(PINK[1], 2, 10, 12, 1)
    c:box(WHITE, 2, 13, 12, 8)
    for y = 14, 18, 2 do c:box(STEEL[4], 4, y, y == 16 and 6 or 8, 1) end
  end)
end

local function speaker()
  return Picture.draw(CELL, CELL * 2, function(c)
    box(c, { STEEL[3], STEEL[4], STEEL[5] }, 1, 4, 14, 27)
    for _, spot in ipairs({ { 4, 7, 8 }, { 3, 17, 10 } }) do
      local x, y, size = spot[1], spot[2], spot[3]
      c:box(INK, x + 1, y, size - 2, size)
      c:box(INK, x, y + 1, size, size - 2)
      c:box(STEEL[5], x + 2, y + 1, size - 4, size - 2)
      c:box(STEEL[5], x + 1, y + 2, size - 2, size - 4)
      c:box(STEEL[2], x + 3, y + 3, size - 6, size - 6)
    end
  end)
end

-- A stairwell in the wall, a cell wide, up into the light or down.
local function stairs(isUp)
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(INK, 0, 3, 16, 29)
    c:box(CREAM[2], 1, 4, 14, 28)
    c:box(CREAM[4], 1, 4, 14, 1)
    c:box(INK, 2, 6, 12, 26)
    for i = 0, 5 do
      local tone = STEEL[isUp and math.max(1, 5 - i) or math.min(5, i + 1)]
      local inset = isUp and 0 or i > 3 and 1 or 0
      c:box(isUp and tone or STEEL[math.max(1, 5 - i)], 3 + inset, 8 + i * 4, 10 - inset * 2, 3)
    end
    if not isUp then
      for i = 0, 2 do c:box({ 33, 33, 57 }, 3, 7 + i * 4, 10, 4) end
      c:box(STEEL[5], 3, 19, 10, 2)
    end
  end)
end

-- The slats of a shutter that is seen from its side, three cells long.
local function sideShutter()
  return Picture.draw(CELL, CELL * 4, function(c)
    c:box(INK, 2, 2, 12, 61)
    c:box(STEEL[2], 3, 3, 10, 6)
    c:box(STEEL[1], 3, 3, 10, 2)
    for y = 9, 57, 6 do
      c:box(STEEL[1], 3, y, 10, 1)
      c:box(STEEL[2], 3, y + 1, 10, 3)
      c:box(STEEL[4], 3, y + 4, 10, 1)
      c:box(INK, 3, y + 5, 10, 1)
    end
    for y = 9, 57, 12 do
      c:box(LAMPS[2], 3, y + 1, 3, 3)
      c:box(LAMPS[2], 10, y + 1, 3, 3)
    end
    c:box(STEEL[4], 3, 60, 10, 2)
  end)
end

-- Where the CARD KEY goes, on the wall.
local function cardSlot()
  return Picture.draw(CELL, CELL, function(c)
    box(c, STEEL, 4, 2, 9, 12)
    c:box(INK, 6, 4, 5, 3)
    c:box(LAMPS[1], 7, 5, 3, 1)
    c:box(INK, 6, 9, 5, 1)
    c:box(LAMPS[2], 6, 11, 2, 1)
  end)
end

local PAIR = "building__silph_co"
-- Kanto's, with the floor they stand on.
local OFFICE = {
  wallPlant = { rows = { { 0x34F }, { 0x356 } }, solid = { ".", "#" } },
  floorPlant = { rows = { { 0x34D }, { 0x355 } }, solid = { "#", "#" } },
  officeStool = { rows = { { 0x312 } }, bare = { 0x334, 0x335 } },
  officePhone = { rows = { { 0x37F }, { 0x387 } } },
  landscape = { rows = { { 0x35D }, { 0x365 } } },
  wideLandscape = { rows = { { 0x35E, 0x35F }, { 0x366, 0x367 } } },
  officeMachine = { rows = { { 0x3EF }, { 0x062 }, { 0x3F7 } }, solid = { ".", "#", "#" } },
  redMat = { rows = { { 0x3AA, 0x3AB, 0x3AB, 0x3AC }, { 0x01A, 0x01B, 0x01B, 0x01C } } },
  orangeSofa = { rows = { { 0x39D, 0x39E, 0x39F }, { 0x328, 0x329, 0x32A } }, solid = { "...", "###" } },
}

local function solids(high, first, row)
  local out = {}
  for line = 1, high do out[line] = line < first and "" or row end
  return out
end

-- `pieces`: those of src/Furniture.lua.
function RadioPieces.add(pieces)
  for name, piece in pairs(OFFICE) do
    piece.pair, piece.whole = PAIR, not piece.bare
    pieces[name] = piece
  end
  pieces.reception = { draw = reception, high = 4, solid = { "", "cccccccccc", "#........#", "#........#" } }
  for name, size in pairs({ smallBoards = { 6, 4 }, wideBoards = { 9, 4 } }) do
    pieces[name] = { draw = function() return boards(size[1], size[2]) end, high = size[2], flat = true }
  end
  for name, wide in pairs({ studioGlass = 4, longGlass = 8 }) do
    pieces[name] = { draw = function() return glass(wide) end, high = 2, solid = solids(2, 1, ("#"):rep(wide)) }
  end
  for name, wide in pairs({ records2 = 2, records3 = 3 }) do
    pieces[name] = { draw = function() return records(wide) end, high = 3, solid = solids(3, 3, ("#"):rep(wide)) }
  end
  pieces.musicRack = { draw = rack, high = 2, solid = { ".", "#" } }
  pieces.studioTable = { draw = studioTable, high = 3, solid = solids(3, 2, "##") }
  pieces.prizeCase = { draw = prizes, high = 3, solid = solids(3, 2, "##") }
  pieces.deskPlain = { draw = function() return officeDesk(false) end, high = 2, solid = { "", "##" } }
  pieces.deskScreen = { draw = function() return officeDesk(true) end, high = 2, solid = { "", "##" } }
  pieces.directorDesk = { draw = directorDesk, high = 3, solid = { "", "#..", "###" } }
  pieces.roundTable = { draw = roundTable, high = 1, solid = { "#" }, flat = true }
  pieces.noticeBoard = { draw = noticeBoard, high = 2, flat = true }
  pieces.speaker = { draw = speaker, high = 2, solid = { ".", "#" } }
  pieces.officeUp = { draw = function() return stairs(true) end, high = 2, flat = true }
  pieces.officeDown = { draw = function() return stairs(false) end, high = 2, flat = true }
  pieces.sideShutter = { draw = sideShutter, high = 4, solid = solids(4, 2, "#") }
  pieces.cardSlot = { draw = cardSlot, high = 1, flat = true }
  return pieces
end

return RadioPieces
