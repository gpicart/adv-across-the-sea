-- Johto's buildings, each a picture to stand on a map (src/MapThings.lua).
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local JohtoHouses = {}

local CELL = 16
local WALL, ROOF = 25, 29 -- a house's, in pixels

local function windows(c, cells, door)
  for cell = 0, cells - 1 do
    local last = cell == 0 or cell == cells - 1
    if cell ~= door then
      Parts.window(c, cell * CELL + (cell == 0 and 7 or 2), ROOF + 6, last and 8 or 11, 9, cell % 2 == 0)
    end
  end
end

-- A home `cells` wide with its door at the cell `door`, counted from 0.
-- `roof` and `cloth` are its tones; `front`: a small roof in the middle.
function JohtoHouses.home(cells, door, roof, cloth, front)
  local w = cells * CELL
  local posts = { 1 }
  for cell = 1, cells - 1 do posts[#posts + 1] = cell * CELL - 4 end
  posts[#posts + 1] = w - 10
  return Picture.draw(w, ROOF + WALL, function(c)
    Parts.wall(c, 3, ROOF, w - 6, WALL, posts)
    windows(c, cells, door)
    Parts.door(c, cloth, door * CELL, ROOF + WALL - 19, 18)
    Parts.roof(c, roof, 0, 0, w, ROOF + 1, 10)
    if front then Parts.gable(c, roof, (w - 34) / 2, ROOF - 15, 34, 17) end
    Parts.lantern(c, door * CELL - 6, ROOF + 5)
  end)
end

-- Elm's: a glass porch, a window on the roof and what measures the wind.
local function porch(c, x, bottom)
  c:box(Parts.INK, x, bottom - 27, 28, 27)
  c:box(Parts.STONE[1], x + 1, bottom - 26, 26, 25)
  c:box(Parts.TEAL[3], x + 1, bottom - 26, 26, 5)
  c:box(Parts.TEAL[1], x + 1, bottom - 26, 26, 1)
  Parts.glass(c, x + 4, bottom - 20, 11, 20)
  Parts.glass(c, x + 14, bottom - 20, 11, 20)
end

local function vane(c, x, y)
  c:box(Parts.INK, x, y, 2, 24)
  c:box(Parts.INK, x - 5, y + 2, 12, 1)
  for _, cup in ipairs({ { -6, 0 }, { 4, 0 }, { -1, -4 } }) do
    c:box(Parts.INK, x + cup[1], y + cup[2], 4, 4)
    c:box(Parts.LAMP[2], x + cup[1] + 1, y + cup[2] + 1, 2, 2)
  end
end

function JohtoHouses.lab()
  local w, h, wall = 112, 84, 34
  return Picture.draw(w, h, function(c)
    Parts.wall(c, 3, h - wall, w - 6, wall, { 1, 17, 33, 71, 87, w - 10 })
    for _, x in ipairs({ 7, 23, 77, 93 }) do Parts.glass(c, x, h - 27, 12, 13) end
    porch(c, 42, h)
    Parts.roof(c, Parts.TEAL, 0, h - wall - 43, w, 42, 14)
    Parts.gable(c, Parts.TEAL, 37, h - wall - 17, 38, 19)
    c:box(Parts.INK, 18, h - 66, 20, 15)
    c:box(Parts.STONE[1], 19, h - 65, 18, 13)
    Parts.glass(c, 21, h - 63, 14, 9)
    vane(c, 84, h - 80)
  end)
end

-- A pinwheel on a stick; `tones` are the two of its sails.
function JohtoHouses.pinwheel(tones)
  return Picture.draw(CELL, 22, function(c)
    c:box(Parts.INK, 7, 9, 2, 13)
    c:box(Parts.WOOD[1], 7, 10, 1, 11)
    for turn = 0, 3 do
      local ux, uy = ({ [0] = 0, 1, 0, -1 })[turn], ({ [0] = -1, 0, 1, 0 })[turn]
      for out = 1, 6 do
        for side = 0, math.min(out, 7 - out) do
          local rim = side == math.min(out, 7 - out) or out == 6
          c:dot(rim and Parts.INK or tones[turn % 2 + 1], 7 + ux * out - uy * side, 7 + uy * out + ux * side)
        end
        c:dot(tones[turn % 2 + 1], 7 + ux * out, 7 + uy * out)
      end
    end
    c:box(Parts.GOLD[1], 7, 7, 2, 2)
  end)
end

return JohtoHouses
