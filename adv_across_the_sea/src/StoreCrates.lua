-- What is kept under Goldenrod City, in piles two cells wide and two high:
-- crates of wood, those of TEAM ROCKET, boxes of the DEPT. STORE, drums, and a
-- rack of steel.  Each has its top, its front, and nothing outside of its
-- cells, so that the ones that close a way can be taken out.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local StoreCrates = {}

local CELL = 16
local INK, WHITE, STEEL, NIGHT, GOLD = T.INK, T.WHITE, T.STEEL, T.NIGHT, T.GOLD
local WOOD = { { 240, 208, 152 }, { 216, 172, 116 }, { 178, 128, 90 }, { 128, 86, 74 } }
local CARD = { { 238, 208, 168 }, { 214, 178, 136 }, { 180, 142, 110 }, { 138, 104, 90 } }
local RED = { { 240, 138, 122 }, { 206, 74, 78 }, { 148, 46, 66 } }
local LIDS = { T.BLUE, T.ROSE, T.TEAL, GOLD }

-- The top of a box and its front: `deep` lines of the first.
local function block(c, tones, x, y, w, h, deep)
  c:box(INK, x, y, w, h)
  c:box(tones[1], x + 1, y + 1, w - 2, deep)
  c:box(tones[3], x + 1, y + deep + 1, w - 2, h - deep - 2)
  c:box(tones[2], x + 1, y + deep + 2, w - 3, h - deep - 4)
end

-- Boards with a frame around them and one aslant.
local function crate(c, x, y, w, h, mark)
  local deep = 9
  block(c, WOOD, x, y, w, h, deep)
  for line = 3, deep, 3 do c:box(WOOD[2], x + 1, y + line, w - 2, 1) end
  local top, high = y + deep + 2, h - deep - 3
  for line = 4, high - 2, 4 do c:box(WOOD[3], x + 1, top + line, w - 2, 1) end
  for i = 0, high > 9 and w - 9 or -1 do
    local down = math.floor(i * (high - 5) / (w - 9))
    c:box(WOOD[4], x + 3 + i, top + down, 1, 5)
    c:box(WOOD[1], x + 3 + i, top + down + 1, 1, 3)
  end
  for _, at in ipairs({ x + 1, x + w - 4 }) do
    c:box(WOOD[1], at, top, 3, high)
    c:box(WOOD[4], at + (at == x + 1 and 3 or -1), top, 1, high)
    c:dot(WOOD[4], at + 1, top + 1)
    c:dot(WOOD[4], at + 1, top + high - 2)
  end
  if mark then mark(c, x + math.floor(w / 2), top + math.floor(high / 2)) end
end

local ROCKET = { "RRRRRR..", "RRRRRRR.", "RR...RR.", "RRRRRRR.", "RRRRRR..", "RR.RR...", "RR..RR..", "RR...RR." }

local function rocketMark(c, x, y)
  T.round(c, { NIGHT[1], NIGHT[2], NIGHT[3] }, x - 7, y - 6, 14, 12)
  T.stamp(c, ROCKET, { R = RED[2] }, x - 4, y - 4)
end

local ARROWS = { "..o...o..", ".ooo.ooo.", "..o...o..", "..o...o..", "ooooooooo" }

-- A box of cardboard with its tape and what it says.
local function carton(c, x, y, w, h, lid)
  local deep = math.min(7, math.floor(h / 3))
  block(c, CARD, x, y, w, h, deep)
  local middle = x + math.floor(w / 2)
  c:box(WHITE, middle - 1, y + 1, 3, deep)
  c:box({ 238, 226, 202 }, middle - 1, y + deep + 1, 3, 3)
  if lid then
    c:box(lid[2], x + 1, y + h - 7, w - 2, 3)
    c:box(lid[1], x + 1, y + h - 7, w - 2, 1)
  elseif w > 13 and h > 16 then
    T.stamp(c, ARROWS, { o = CARD[4] }, x + 3, y + h - 8)
  end
end

local function drum(c, x, y, tones)
  c:box(INK, x, y + 3, 14, 15)
  c:box(INK, x + 1, y + 2, 12, 18)
  c:box(tones[2], x + 1, y + 6, 12, 12)
  c:box(tones[1], x + 2, y + 6, 2, 12)
  c:box(tones[3], x + 10, y + 6, 3, 12)
  for _, line in ipairs({ 10, 15 }) do
    c:box(tones[3], x + 1, y + line, 12, 1)
    c:box(tones[1], x + 1, y + line + 1, 9, 1)
  end
  T.disc(c, { tones[1], tones[2], tones[2], tones[3] }, x + 7, y + 4, 6, 3, INK)
  c:box(INK, x + 9, y + 4, 2, 1)
end

local function pile(paint)
  return function() return Picture.draw(CELL * 2, CELL * 2, paint) end
end

local DRAWN = {
  woodCrate = pile(function(c) crate(c, 0, 0, 32, 32) end),
  rocketCrate = pile(function(c) crate(c, 0, 0, 32, 32, rocketMark) end),
  smallCrates = pile(function(c)
    crate(c, 0, 5, 17, 26)
    carton(c, 17, 2, 15, 16)
    crate(c, 16, 14, 16, 18)
  end),
  cartons = pile(function(c)
    carton(c, 0, 1, 18, 18)
    carton(c, 17, 4, 15, 15, LIDS[3])
    carton(c, 0, 16, 14, 16, LIDS[1])
    carton(c, 13, 14, 19, 18)
  end),
  giftBoxes = pile(function(c)
    carton(c, 0, 2, 17, 15, LIDS[2])
    carton(c, 16, 0, 16, 18)
    carton(c, 0, 13, 20, 19)
    carton(c, 19, 16, 13, 16, LIDS[4])
  end),
  drums = pile(function(c)
    drum(c, 1, 0, { STEEL[1], T.BLUE[4], T.BLUE[5] })
    drum(c, 16, 1, RED)
    drum(c, 2, 11, RED)
    drum(c, 17, 11, { STEEL[1], T.BLUE[4], T.BLUE[5] })
  end),
}

-- Two shelves of steel, four cells wide, full of boxes.
local function rack()
  return Picture.draw(CELL * 4, CELL * 2, function(c)
    c:box(INK, 0, 0, 64, 32)
    c:box(NIGHT[1], 2, 1, 60, 30)
    for shelf = 0, 1 do
      local floor, x = 13 + shelf * 15, 4
      for i = 0, 5 do
        local w, h = 7 + (i * 5 + shelf * 3) % 4, 7 + (i * 3 + shelf * 5) % 5
        if i % 3 == shelf then
          crate(c, x, floor - 11, w + 2, 11)
          w = w + 2
        else
          carton(c, x, floor - h, w, h, LIDS[(i + shelf) % 4 + 1])
        end
        x = x + w
      end
      c:box(STEEL[1], 1, floor, 62, 1)
      c:box(STEEL[3], 1, floor + 1, 62, 1)
      c:box(INK, 1, floor + 2, 62, 1)
    end
    for _, x in ipairs({ 0, 60 }) do
      c:box(INK, x, 0, 4, 32)
      c:box(STEEL[2], x + 1, 0, 1, 31)
      c:box(STEEL[4], x + 2, 0, 1, 31)
    end
  end)
end

-- A crate alone, a row of cells high.
local function lowCrate()
  return Picture.draw(CELL * 2, CELL, function(c)
    carton(c, 0, 0, 16, 16, LIDS[1])
    carton(c, 15, 0, 17, 16, LIDS[2])
  end)
end

-- `pieces`: those of src/Furniture.lua.
function StoreCrates.add(pieces)
  for name, draw in pairs(DRAWN) do
    pieces[name] = { draw = draw, high = 2, solid = { "##", "##" }, flat = true }
  end
  pieces.storeRack = { draw = rack, high = 2, solid = { "####", "####" }, flat = true }
  pieces.lowBoxes = { draw = lowCrate, high = 1, solid = { "##" }, flat = true }
  return pieces
end

return StoreCrates
