-- Where Johto's old houses cook and eat: a stove of clay with its fire, a tub
-- of water and the hearth in the floor.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local OldHearth = { FRAMES = 4 }

local INK, CLAY, IRON, FIRE, CHEST = Joinery.INK, Joinery.CLAY, Joinery.IRON, Joinery.FIRE, Joinery.CHEST
local STEAM = { { 255, 255, 255 }, { 231, 231, 239 } }

-- An iron pot sunk in the clay, with its lid of wood.
local POT = { "....kkkk....", "...kddddk...", ".kkkkkkkkkk.", "kaabbbbbbcck", "kabbbbbbbcck", "kkkkkkkkkkkk",
  "kxyyyyyyyyzk", "kxyyyyyyyzzk", ".kyyyyyyzzk.", "..kkkkkkkk.." }
local POT_INKS = { k = INK, a = CHEST[1], b = CHEST[2], c = CHEST[3], d = CHEST[1],
  x = IRON[1], y = IRON[2], z = IRON[3] }

local function mouth(c, x, y)
  c:box(INK, x, y + 1, 11, 9)
  c:box(INK, x + 1, y, 9, 1)
  c:box(FIRE[4], x + 1, y + 3, 9, 7)
  c:box(FIRE[3], x + 2, y + 5, 7, 5)
  c:box(FIRE[2], x + 3, y + 6, 5, 4)
  c:box(FIRE[1], x + 4, y + 8, 3, 2)
  c:dot(FIRE[3], x + 4, y + 4)
  c:dot(FIRE[2], x + 7, y + 5)
end

function OldHearth.stove()
  return Picture.draw(32, 48, function(c)
    c:box(INK, 1, 11, 30, 30)
    c:box(INK, 2, 10, 28, 1)
    c:box(CLAY[1], 2, 11, 28, 9)
    c:box(CLAY[2], 2, 20, 28, 20)
    for y = 21, 39 do
      for x = 2, 29 do
        local spot = Pixels.chance(math.floor(x / 2), y, 85)
        if x > 27 or spot < 0.08 then c:dot(CLAY[3], x, y) end
      end
    end
    c:box(CLAY[1], 2, 20, 27, 1)
    c:box(CLAY[3], 2, 37, 28, 3)
    c:stamp(POT, POT_INKS, 3, 8)
    c:stamp(POT, POT_INKS, 17, 8)
    mouth(c, 4, 27)
    mouth(c, 18, 27)
    for _, puff in ipairs({ { 8, 5 }, { 10, 3 }, { 9, 1 }, { 22, 6 }, { 24, 4 } }) do
      c:box(STEAM[1], puff[1], puff[2], 2, 1)
      c:dot(STEAM[2], puff[1] + 1, puff[2] + 1)
    end
    Joinery.shadow(c, 1, 37, 30, 4)
  end)
end

local function hoop(c, y)
  c:box(Joinery.GOLD[3], 2, y, 13, 1)
  c:box(Joinery.GOLD[2], 3, y, 5, 1)
end

-- A tub with hoops of bamboo, full, and a ladle on it.
function OldHearth.tub()
  return Picture.draw(16, 48, function(c)
    c:box(INK, 1, 22, 15, 17)
    c:box(INK, 3, 39, 11, 2)
    c:box(CHEST[2], 2, 22, 13, 17)
    for x = 2, 14, 3 do c:box(CHEST[3], x, 24, 1, 15) end
    c:box(CHEST[1], 3, 24, 1, 15)
    c:box(CHEST[4], 13, 24, 2, 15)
    hoop(c, 29)
    hoop(c, 36)
    Joinery.disc(c, { CHEST[1] }, 8, 21, 7, 4, INK)
    Joinery.disc(c, { { 173, 222, 247 }, { 115, 181, 231 }, { 82, 140, 206 } }, 8, 21, 5, 2, INK)
    c:box(INK, 7, 18, 8, 1)
    c:box(Joinery.BOARD[1], 8, 17, 8, 1)
    c:box(INK, 4, 17, 4, 4)
    c:box(Joinery.BOARD[2], 5, 18, 2, 2)
    Joinery.shadow(c, 3, 37, 11, 4)
  end)
end

local FLAMES = {
  { "...a....", "..ab..a.", ".abbc.b.", ".bccbbc.", "bcddccdb" },
  { "....a...", ".a..ba..", ".b.abb..", "bbbbccb.", "bcdccddb" },
  { ".....a..", "..a.ab..", ".ab.bba.", ".bcbbcb.", "bcddcddb" },
  { "..a.....", "..ba..a.", "..bba.b.", ".bccbbb.", "bdcdccdb" },
}

local KETTLE = { "...kkkkkk....", "..k......k...", "..k.kkkk.k...", ".kkkyyyykkkk.", "kxxyyyyyyzkxk", "kxyyyyyyyzzk.",
  "kxyyyyyyyzzk.", "kyyyyyyyzzzk.", ".kyyyyyzzzk..", "..kkkkkkkk..." }

local function kettle(c, x, y, frame)
  c:stamp(KETTLE, POT_INKS, x, y)
  local rise = frame * 2
  c:box(STEAM[1], x + 12 + frame % 2, y + 1 - rise, 2, 1)
  c:box(STEAM[2], x + 13 - frame % 2, y - 1 - rise, 2, 1)
end

-- A ring of iron on legs that stand in the ash, at both sides of the fire.
local function trivet(c, x, y)
  c:box(INK, x, y, 15, 2)
  c:box(IRON[1], x + 1, y, 13, 1)
  for _, leg in ipairs({ x, x + 13 }) do
    c:box(INK, leg, y + 1, 2, 7)
    c:box(IRON[2], leg, y + 2, 1, 5)
  end
end

-- The hearth: ash in a frame of dark wood in the floor, coals, and the kettle
-- on its trivet over them.  Two cells by two, and one more above for the steam.  `frame`
-- is from 0, the one for a still picture.
function OldHearth.hearth(frame)
  frame = frame or 0
  local beam = Joinery.BEAM
  return Picture.draw(32, 48, function(c)
    c:box(INK, 0, 16, 32, 31)
    c:box(beam[1], 1, 17, 30, 28)
    c:box(beam[2], 2, 18, 29, 27)
    c:box(beam[3], 1, 45, 30, 1)
    c:box(INK, 5, 21, 22, 20)
    c:box({ 206, 198, 189 }, 6, 22, 20, 18)
    c:box({ 156, 140, 148 }, 6, 22, 20, 4)
    c:box({ 156, 140, 148 }, 6, 22, 2, 18)
    for y = 27, 39, 3 do
      for x = 9, 25 do if Pixels.chance(math.floor(x / 4), y, 86) < 0.75 then c:dot({ 231, 222, 206 }, x, y) end end
    end
    Joinery.disc(c, { FIRE[4], FIRE[3], FIRE[4] }, 16, 37, 7, 2)
    c:stamp(FLAMES[frame + 1], { a = FIRE[1], b = FIRE[2], c = FIRE[3], d = FIRE[4] }, 12, 33)
    trivet(c, 9, 31)
    kettle(c, 10, 22, frame)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function OldHearth.add(pieces)
  pieces.clayStove = { draw = OldHearth.stove, high = 3, flat = true }
  pieces.waterTub = { draw = OldHearth.tub, high = 3, flat = true }
  pieces.hearth = { draw = OldHearth.hearth, high = 3, frames = OldHearth.FRAMES, solid = { "..", "##", "##" } }
  return pieces
end

return OldHearth
