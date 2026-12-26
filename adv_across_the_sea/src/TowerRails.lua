-- What divides the floors of Johto's old towers: logs that stand side by side
-- or lie on the floor, heaps of what a fire left, slats over the dark, and
-- steps in a box.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local TowerRails = {}

local INK = Parts.INK
local CELL, TALL = 16, 24 -- pixels: a cell, and logs with their tops
local WOOD = { { 247, 222, 165 }, { 222, 181, 115 }, { 189, 140, 82 }, { 140, 99, 66 } }
local COAL = { { 148, 140, 148 }, { 107, 99, 115 }, { 74, 66, 82 }, { 41, 33, 49 } }
local DARK = { { 24, 16, 33 }, { 49, 41, 57 }, { 90, 66, 66 } }

-- Two logs, their cut ends above.
local function across(tones)
  return function()
    return Picture.draw(CELL, CELL * 2, function(c)
      local top = CELL * 2 - TALL
      for x = 0, CELL - 1, 8 do
        c:box(INK, x, top + 1, 8, TALL - 1)
        c:box(INK, x + 1, top, 6, 1)
        c:box(tones[1], x + 1, top + 1, 6, 5)
        c:box(tones[2], x + 2, top + 2, 4, 3)
        c:box(tones[1], x + 1, top + 7, 2, TALL - 9)
        c:box(tones[2], x + 3, top + 7, 2, TALL - 9)
        c:box(tones[3], x + 5, top + 7, 2, TALL - 9)
        c:box(tones[4], x + 1, top + TALL - 3, 6, 2)
      end
    end)
  end
end

-- A log that goes away from us, with its shade on the floor.
local function down(tones)
  return function()
    return Picture.draw(CELL, CELL, function(c)
      c:box(INK, 3, 0, 10, CELL)
      c:box(tones[1], 4, 0, 2, CELL)
      c:box(tones[2], 6, 0, 3, CELL)
      c:box(tones[3], 9, 0, 3, CELL)
      c:box(tones[4], 13, 0, 2, CELL)
      c:box(tones[3], 4, 7, 5, 1)
      c:box(tones[4], 9, 7, 3, 1)
    end)
  end
end

-- What fell, from the back to the front: how high each line of it is, and how
-- many pieces it has.
local PILE = { { 13, 2 }, { 16, 3 }, { 20, 4 }, { 24, 4 } }

local function lump(c, x, y, size, light)
  c:box(COAL[4], x, y + 1, size + 2, size)
  c:box(COAL[4], x + 1, y, size, size + 2)
  c:box(COAL[3], x + 1, y + 1, size, size)
  c:box(COAL[2], x + 1, y + 1, size, size - 2)
  c:box(COAL[1], x + 1, y + 1, light and size - 1 or 1, 1)
end

-- `seed`: no two heaps are alike.
local function heap(seed)
  return function()
    return Picture.draw(CELL, CELL * 2, function(c)
      if seed % 2 == 0 then
        c:box(COAL[4], 8, 8, 4, 8)
        c:box(COAL[2], 9, 9, 2, 7)
      end
      for line, row in ipairs(PILE) do
        local wide = row[2] * 4 + (line == #PILE and 0 or 1)
        for i = 0, row[2] - 1 do
          local moved = math.floor(Pixels.chance(i, line, seed) * 3) - 1
          local size = 3 + math.floor(Pixels.chance(line, i, seed + 7) * 2)
          local x = math.max(0, math.min(CELL - size - 2, math.floor((CELL - wide) / 2) + i * 4 + moved))
          lump(c, x, row[1] + moved % 2, size, (i + line + seed) % 2 == 0)
        end
      end
    end)
  end
end

local function slats()
  return Picture.draw(CELL, CELL, function(c)
    c:box(DARK[1], 0, 0, CELL, CELL)
    for y = 2, CELL - 1, 5 do
      c:box(DARK[3], 0, y, CELL, 1)
      c:box(DARK[2], 0, y + 1, CELL, 1)
    end
    c:box(DARK[2], 7, 0, 2, CELL)
  end)
end

-- Steps into the light, or into the dark.
local function box(tones)
  return function()
    return Picture.draw(CELL, CELL, function(c)
      c:box(INK, 0, 0, CELL, CELL)
      c:box(WOOD[4], 1, 1, CELL - 2, CELL - 2)
      for i = 0, 3 do
        c:box(tones[i + 1], 2, 2 + i * 3, CELL - 4, 2)
        c:box(INK, 2, 4 + i * 3, CELL - 4, 1)
      end
    end)
  end
end

local STANDS, LIES = { ".", "#" }, { "#" }

local PIECES = {
  logsAcross = { draw = across(WOOD), high = 2, solid = STANDS },
  logsDown = { draw = down(WOOD), high = 1, flat = true, solid = LIES },
  coalAcross = { draw = across(COAL), high = 2, solid = STANDS },
  coalDown = { draw = down(COAL), high = 1, flat = true, solid = LIES },
  slats = { draw = slats, high = 1, flat = true, solid = LIES },
  boxUp = { draw = box({ WOOD[4], WOOD[3], WOOD[2], WOOD[1] }), high = 1, flat = true },
  boxDown = { draw = box({ WOOD[2], WOOD[4], DARK[3], DARK[1] }), high = 1, flat = true },
}
TowerRails.HEAPS = 3
for i = 1, TowerRails.HEAPS do PIECES["heap" .. i] = { draw = heap(i), high = 2, solid = STANDS } end

function TowerRails.add(pieces)
  for name, piece in pairs(PIECES) do pieces[name] = piece end
  return pieces
end

return TowerRails
