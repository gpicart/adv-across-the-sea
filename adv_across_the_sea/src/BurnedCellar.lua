-- What fell into the cave below the BURNED TOWER: things of src/MapThings.lua.
local folder = (...):gsub("[^.]+$", "")
local BurnedWood = require(folder .. "BurnedWood")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local BurnedCellar = {}

local CELL = 16
local INK, OLD, CHAR = BurnedWood.INK, BurnedWood.OLD, BurnedWood.CHAR
local SOOT = { { 90, 82, 82 }, { 115, 107, 90 } }
local beam, tiles = BurnedWood.beam, BurnedWood.tiles

-- Soot on the ground: thin, and thinner at its edge.
local function dust(c, x, y, wide, high)
  for line = -high, high do
    for column = -wide, wide do
      local far = (column / wide) ^ 2 + (line / high) ^ 2 + Pixels.rough(column + line * 5, 4, 9) * 0.35
      local isDot = (column + line * 2) % 4 == 0
      if far < 0.45 or far < 1 and isDot then
        c:dot(far < 0.3 and isDot and SOOT[1] or SOOT[2], x + column, y + line)
      end
    end
  end
end

-- Under the hole: the boards that broke, trodden flat.
local function boards()
  return Picture.draw(CELL * 5, CELL * 3, function(c)
    dust(c, 40, 24, 27, 15)
    beam(c, 8, 16, 28, 9, 5, 0.5)
    beam(c, 70, 31, 54, 40, 5, 0.4)
    beam(c, 56, 7, 71, 13, 4, 0.6)
    beam(c, 12, 38, 25, 42, 4, 0.7)
    tiles(c, { { 60, 22 }, { 21, 26 } })
  end)
end

-- Where each of the three slept, the ground is still black.
local function nests()
  return Picture.draw(CELL * 6, CELL * 2, function(c)
    for i, at in ipairs({ { 8, 9 }, { 56, 23 }, { 88, 9 } }) do
      dust(c, at[1], at[2], i == 2 and 13 or 8, 7)
    end
  end)
end

-- Two beams of the tower that lean on the rock.
local function fallen()
  return Picture.draw(CELL * 3, CELL * 2, function(c)
    beam(c, 46, 6, 4, 22, 8, 0.45)
    beam(c, 8, 4, 30, 28, 7, 0.6)
    tiles(c, { { 32, 21 }, { 38, 23 } })
  end)
end

-- The way back up, through the rock.
local function ladder()
  return Picture.draw(CELL, CELL * 2, function(c)
    for line = 0, 27 do
      for _, side in ipairs({ 2, 11 }) do
        c:box(INK, side - 1, line, 4, 1)
        c:box(line < 6 and CHAR[1] or OLD[2], side, line, 2, 1)
        c:box(line < 6 and CHAR[1] or OLD[1], side, line, 1, 1)
      end
    end
    for line = 2, 24, 5 do
      c:box(INK, 4, line - 1, 7, 4)
      c:box(OLD[1], 4, line, 7, 1)
      c:box(OLD[2], 4, line + 1, 7, 1)
    end
    c:box(INK, 1, 28, 4, 1)
    c:box(INK, 10, 28, 4, 1)
  end)
end

-- `things`: those of src/MapThings.lua.
function BurnedCellar.add(things)
  things.burnedBoards = { cells = { 5, 3 }, high = 3, draw = boards, flat = true }
  things.burnedNests = { cells = { 6, 2 }, high = 2, draw = nests, flat = true }
  things.burnedBeams = { cells = { 3, 2 }, high = 2, draw = fallen }
  things.burnedLadder = { cells = { 1, 2 }, high = 2, draw = ladder }
  return things
end

return BurnedCellar
