-- What the chambers of the RUINS OF ALPH are made of, besides the walls that
-- the ruins of the SEVII ISLANDS lend them (src/Furniture.lua): the letters
-- carved in their stones, the panel of the puzzle, the floor that opens under
-- it, and the walls between the halls.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local RuinLetters = require(folder .. "RuinLetters")

local RuinPieces = { PAIR = "building__tanoby_ruins" }

local CELL, GLYPH = 16, 9
local INK = { 82, 74, 90 }
local BRICK = { { 247, 231, 148 }, { 214, 198, 99 }, { 181, 156, 66 }, { 140, 115, 57 } }
local STONE = { { 222, 222, 214 }, { 181, 181, 181 }, { 140, 140, 148 }, { 99, 99, 115 } }
local PIT = { { 24, 16, 33 }, { 49, 41, 57 }, { 90, 74, 66 } }
local WOOD, LIGHT = { { 239, 198, 123 }, { 189, 132, 74 } }, { 255, 255, 214 }
local WIDTHS = { 2, 6, 14, 18 } -- of the walls there are, in cells
local FRIEZE = "THELETTERSWALKWHENNOBODYLOOKSQUIZVEXEDFJPCMG"
local KEYS = { orange = 0x289, yellow = 0x28A, gray = 0x28C, blue = 0x28D }

-- A letter cut in the stone: dark, and lit on its lower edge.
local function carve(c, letter, left, top, dark, light)
  for line, row in ipairs(RuinLetters[letter]) do
    for column = 1, GLYPH do
      if row:sub(column, column) == "#" then c:dot(light, left + column, top + line) end
    end
  end
  for line, row in ipairs(RuinLetters[letter]) do
    for column = 1, GLYPH do
      if row:sub(column, column) == "#" then c:dot(dark, left + column - 1, top + line - 1) end
    end
  end
end

local function frieze(wide)
  return Picture.draw(wide * CELL, CELL, function(c)
    c:box(INK, 0, 0, wide * CELL, 14)
    c:box(BRICK[2], 0, 1, wide * CELL, 12)
    c:box(BRICK[1], 0, 1, wide * CELL, 1)
    c:box(BRICK[3], 0, 12, wide * CELL, 1)
    for x = 0, wide - 1 do
      local at = (x + wide * 3) % #FRIEZE + 1
      carve(c, FRIEZE:sub(at, at), x * CELL + 3, 2, BRICK[4], BRICK[1])
    end
  end)
end

-- One letter in a slab of the floor.
local function slab(letter)
  return Picture.draw(CELL, CELL, function(c)
    c:box(STONE[4], 1, 1, 14, 14)
    c:box(STONE[2], 1, 1, 13, 13)
    c:box(STONE[1], 1, 1, 13, 1)
    c:box(STONE[1], 1, 1, 1, 13)
    carve(c, letter, 3, 3, INK, STONE[1])
  end)
end

local function bricks(c, left, top, wide)
  c:box(INK, left, top, wide, 8)
  c:box(BRICK[2], left + 1, top, wide - 2, 7)
  c:box(BRICK[1], left + 1, top, wide - 2, 2)
  c:box(BRICK[3], left + 1, top + 5, wide - 2, 2)
  for x = left + 15, left + wide - 3, 16 do c:box(BRICK[4], x, top + 2, 1, 5) end
end

-- The two steps in front of the panel, four cells wide.
local function dais()
  return Picture.draw(CELL * 4, CELL, function(c)
    bricks(c, 0, 0, 64)
    bricks(c, 8, 8, 48)
  end)
end

-- The picture in small, in its sixteen pieces, and what is written beside it.
local function panel(gem)
  return function()
    return Picture.draw(CELL * 2, CELL * 2, function(c)
      c:box(INK, 0, 6, 32, 26)
      c:box(STONE[1], 1, 7, 30, 3)
      c:box(STONE[2], 1, 10, 30, 17)
      c:box(STONE[3], 1, 27, 30, 4)
      c:box(INK, 2, 10, 16, 16)
      for y = 0, 3 do
        for x = 0, 3 do
          local left, top = 3 + x * 4 - (x > 1 and 1 or 0), 11 + y * 4 - (y > 1 and 1 or 0)
          c:box(BRICK[(x + y) % 2 == 0 and 2 or 3], left, top, 3, 3)
        end
      end
      c:box(gem[2], 8, 16, 4, 4)
      c:box(gem[1], 8, 16, 2, 2)
      for y = 12, 24, 3 do c:box(STONE[4], 20, y, y % 2 == 0 and 9 or 7, 1) end
    end)
  end
end

-- Broken slabs around the dark.
local function hole(wide)
  return Picture.draw(wide * CELL, CELL, function(c)
    c:box(PIT[1], 1, 1, wide * CELL - 2, CELL - 2)
    for x = 0, wide * CELL - 1 do
      local rough = (x * 7 + math.floor(x / 3) * 5) % 4
      c:box(PIT[3], x, 0, 1, 2 + rough)
      c:box(PIT[2], x, 2 + rough, 1, 3)
      c:box(INK, x, CELL - 1 - rough % 2, 1, 1 + rough % 2)
    end
    c:box(INK, 0, 0, 1, CELL)
    c:box(INK, wide * CELL - 1, 0, 1, CELL)
  end)
end

-- A way in the wall, from its second row down to the floor.
local function mouth(wide)
  local w = wide * CELL
  return Picture.draw(w, CELL * 2, function(c)
    c:box(INK, 0, 6, w, 26)
    c:box(BRICK[3], 1, 7, w - 2, 25)
    c:box(BRICK[1], 1, 7, w - 2, 1)
    c:box(INK, 3, 10, w - 6, 22)
    c:box(PIT[1], 4, 11, w - 8, 21)
    for y = 24, 31, 3 do c:box(PIT[y > 28 and 3 or 2], 4, y, w - 8, 1) end
  end)
end

-- What one climbs out of the hall by: a ladder, and the light of the day at
-- its foot.
local function ladder()
  return Picture.draw(CELL, CELL * 2, function(c)
    for line = 20, 31 do
      local half = math.floor(8 * math.sqrt(1 - ((line - 25.5) / 6.5) ^ 2) + 0.5)
      c:box(LIGHT, 8 - half, line, half * 2, 1)
    end
    for _, x in ipairs({ 2, 11 }) do
      c:box(INK, x, 0, 3, 29)
      c:box(WOOD[2], x + 1, 0, 1, 28)
    end
    for y = 2, 26, 5 do
      c:box(INK, 4, y - 1, 8, 4)
      c:box(WOOD[1], 4, y, 8, 1)
      c:box(WOOD[2], 4, y + 1, 8, 1)
    end
  end)
end

-- The way out: slabs of the same bricks, two cells wide.
local function sill()
  return Picture.draw(CELL * 2, CELL, function(c)
    bricks(c, 0, 0, 32)
    bricks(c, 0, 8, 32)
  end)
end

local function row(block, wide)
  local out = {}
  for x = 1, wide do out[x] = block end
  return out
end

local function flat(draw, high, solid) return { draw = draw, high = high, flat = true, solid = solid } end

local GEMS = {
  Kabuto = { { 255, 206, 148 }, { 222, 123, 57 } }, Omanyte = { { 198, 231, 247 }, { 99, 165, 206 } },
  Aerodactyl = { { 222, 222, 222 }, { 132, 132, 140 } }, HoOh = { { 255, 247, 165 }, { 231, 198, 49 } },
}

function RuinPieces.add(pieces)
  for _, wide in ipairs(WIDTHS) do
    pieces["frieze" .. wide] = flat(function() return frieze(wide) end, 1)
    pieces["ruinWall" .. wide] = { pair = RuinPieces.PAIR, whole = true,
      rows = { row(0x284, wide), row(0x287, wide), row(0x2DC, wide) },
      solid = { ("#"):rep(wide), ("#"):rep(wide), ("."):rep(wide) } }
  end
  for color, block in pairs(KEYS) do
    pieces[color .. "Key"] = { pair = RuinPieces.PAIR, whole = true, rows = { { 0x286 }, { block }, { 0x28E } },
      solid = { "#", "#", "." } }
  end
  for letter in pairs(RuinLetters) do pieces["rune" .. letter] = flat(function() return slab(letter) end, 1) end
  for name, gem in pairs(GEMS) do pieces["panel" .. name] = { draw = panel(gem), high = 2, solid = { "..", "##" } } end
  pieces.dais = flat(dais, 1)
  pieces.ruinHole = flat(function() return hole(2) end, 1)
  pieces.ruinPit = flat(function() return hole(1) end, 1)
  pieces.ruinMouth = flat(function() return mouth(1) end, 2)
  pieces.ruinArch = flat(function() return mouth(2) end, 2)
  pieces.ruinLadder = { draw = ladder, high = 2, flat = true }
  pieces.ruinSill = flat(sill, 1)
  -- What covers a hole and the way in the wall, until they open.
  pieces.ruinSlabs = { pair = RuinPieces.PAIR, whole = true, rows = { { 0x288, 0x288 } }, solid = { ".." } }
  pieces.ruinPlug = { pair = RuinPieces.PAIR, whole = true, rows = { { 0x281 }, { 0x287 } }, solid = { "#", "#" } }
end

return RuinPieces
