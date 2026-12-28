-- What stands on the floor of Johto's old houses: the lower ground of the
-- entrance, where the shoes are left, a lamp of paper, a small pine, a bed of
-- quilts and a screen.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local OldFloorThings = {}

local INK, BEAM, STONE, PAPER, LEAF = Joinery.INK, Joinery.BEAM, Joinery.STONE, Joinery.PAPER, Joinery.LEAF

local CLOGS = { "kkk.kkk", "kwk.kwk", "krk.krk", "kwk.kwk", "kwk.kwk", "kkk.kkk" }

-- Three cells wide; its second row is past the floor, where the door is.
local function lowGround(c)
  c:box(INK, 0, 0, 48, 24)
  c:box(Joinery.BOARD[1], 0, 0, 48, 2)
  c:box(BEAM[1], 1, 2, 46, 1)
  c:box(BEAM[3], 1, 3, 46, 2)
  c:box(STONE[2], 1, 6, 46, 14)
  c:box(STONE[4], 1, 6, 46, 2)
  c:box(STONE[3], 1, 6, 2, 14)
  for y = 8, 19 do
    for x = 3, 46 do
      local spot = Pixels.chance(x, y, 87)
      local isSeam = y == 13 or (x + (y > 13 and 8 or 0)) % 16 == 0
      c:dot(isSeam and STONE[3] or spot < 0.12 and STONE[1] or STONE[2], x, y)
    end
  end
  c:box(BEAM[1], 1, 20, 46, 1)
  c:box(BEAM[2], 1, 21, 46, 2)
end

function OldFloorThings.entrance()
  return Picture.draw(48, 32, function(c)
    lowGround(c)
    c:stamp(CLOGS, { k = INK, w = Joinery.CHEST[1], r = Joinery.RED[2] }, 5, 9)
    c:stamp(CLOGS, { k = INK, w = Joinery.CHEST[2], r = Joinery.INDIGO[2] }, 36, 9)
  end)
end

-- Of a shop or a barn, where nobody takes them off.
function OldFloorThings.doorstep()
  return Picture.draw(48, 32, lowGround)
end

function OldFloorThings.lamp()
  return Picture.draw(16, 32, function(c)
    c:box(Joinery.SHADOW, 4, 29, 12, 2)
    c:box(INK, 2, 5, 12, 25)
    c:box(BEAM[2], 3, 6, 10, 23)
    c:box(BEAM[1], 3, 6, 10, 1)
    c:box({ 255, 231, 148 }, 4, 8, 8, 16)
    c:box({ 255, 247, 206 }, 5, 11, 6, 10)
    c:box({ 255, 255, 247 }, 6, 14, 4, 5)
    c:box(BEAM[2], 4, 13, 8, 1)
    c:box(BEAM[2], 8, 8, 1, 16)
    c:box(BEAM[3], 3, 24, 10, 1)
    c:box(INK, 5, 26, 6, 4)
    c:box(BEAM[4], 3, 25, 10, 1)
  end)
end

function OldFloorThings.pine()
  return Picture.draw(16, 32, function(c)
    c:box(Joinery.SHADOW, 3, 29, 13, 2)
    for _, bit in ipairs({ { 7, 19 }, { 7, 18 }, { 8, 17 }, { 8, 16 }, { 7, 15 }, { 6, 14 }, { 6, 13 }, { 9, 15 },
      { 10, 14 } }) do
      c:box(INK, bit[1] - 1, bit[2], 4, 1)
      c:box(BEAM[2], bit[1], bit[2], 2, 1)
    end
    for _, tuft in ipairs({ { 11, 13, 4, 3 }, { 4, 11, 4, 3 }, { 8, 6, 5, 4 } }) do
      Joinery.disc(c, LEAF, tuft[1], tuft[2], tuft[3], tuft[4], INK)
    end
    c:box(INK, 1, 20, 14, 7)
    Joinery.face(c, Joinery.INDIGO, 2, 21, 12, 5)
    c:box(LEAF[3], 3, 20, 10, 1)
    c:box(Joinery.INDIGO[1], 3, 23, 9, 1)
    c:box(INK, 2, 27, 3, 3)
    c:box(INK, 11, 27, 3, 3)
    c:box(INK, 0, 27, 16, 1)
    c:box(BEAM[2], 1, 26, 14, 1)
  end)
end

-- A bed laid on the mats: the pillow, and a quilt with waves of thread.
function OldFloorThings.bed()
  local quilt = Joinery.INDIGO
  return Picture.draw(32, 48, function(c)
    c:box(Joinery.SHADOW, 4, 45, 26, 2)
    c:box(INK, 2, 3, 28, 42)
    Joinery.face(c, { PAPER[1], PAPER[2], PAPER[3] }, 3, 4, 26, 38)
    c:box(PAPER[3], 3, 41, 26, 3)
    c:box(INK, 8, 6, 16, 9)
    Joinery.face(c, { { 255, 255, 255 }, PAPER[1], PAPER[3] }, 9, 7, 14, 7)
    c:box(INK, 2, 17, 28, 27)
    for y = 18, 42 do
      for x = 3, 28 do
        local arc = (x + (math.floor(y / 4) % 2) * 4) % 8 - 4
        local isThread = y > 23 and (y % 4 == math.floor(math.abs(arc) / 2))
        c:dot(y > 40 and quilt[3] or isThread and quilt[1] or x > 26 and quilt[3] or quilt[2], x, y)
      end
    end
    c:box(PAPER[1], 3, 18, 26, 4)
    c:box(PAPER[3], 3, 22, 26, 1)
  end)
end

-- A screen of four leaves that stands in folds, gold with a branch of maple.
function OldFloorThings.screen()
  local gold = Joinery.GOLD
  return Picture.draw(48, 32, function(c)
    for x = 0, 47 do
      local fold, at = math.floor(x / 12), x % 12
      local lift = math.floor((fold % 2 == 0 and at or 11 - at) / 3)
      local top, isLit = 1 + lift, fold % 2 == 0
      c:box(Joinery.SHADOW, x, 27 + lift, 1, 3)
      c:box(INK, x, top, 1, 27)
      if at > 0 then
        c:box(BEAM[isLit and 2 or 3], x, top + 1, 1, 25)
        c:box(isLit and gold[1] or gold[2], x, top + 3, 1, 21)
        local branch = math.floor(15 - 6 * math.sin(x / 15) + Pixels.rough(x, 88, 9) * 3)
        c:box(BEAM[4], x, branch + lift, 1, 2)
        if Pixels.chance(x, 1, 89) < 0.6 then
          local y = branch + lift - 3 + math.floor(Pixels.chance(x, 2, 89) * 8)
          c:box(Joinery.RED[isLit and 1 or 2], x, y, 1, 2)
        end
      end
    end
  end)
end

-- A bale that lies on its side: straw tied with rope around what it holds.
local HUSK = { { 255, 239, 173 }, { 239, 206, 123 }, { 206, 165, 99 }, { 165, 123, 82 } }
local function bale(c, x, y)
  c:box(INK, x + 2, y, 17, 13)
  c:box(INK, x, y + 2, 21, 9)
  c:box(INK, x + 1, y + 1, 19, 11)
  for line = 1, 11 do
    local tone = line < 3 and 1 or line < 7 and 2 or line < 10 and 3 or 4
    local cut = (line == 1 or line == 11) and 1 or 0
    for px = 1 + cut, 19 - cut do
      local isStraw = Pixels.chance(math.floor(px / 3), line, 90) < 0.25
      c:dot(HUSK[isStraw and math.min(4, tone + 1) or tone], x + px, y + line)
    end
  end
  for _, rope in ipairs({ 5, 10, 15 }) do
    c:box(BEAM[2], x + rope, y + 1, 1, 11)
    c:box(BEAM[1], x + rope, y + 2, 1, 4)
  end
  c:box(HUSK[4], x + 1, y + 4, 1, 5)
  c:box(HUSK[4], x + 19, y + 4, 1, 5)
end

-- A heap of them, against a wall.
function OldFloorThings.bales()
  return Picture.draw(32, 48, function(c)
    Joinery.shadow(c, 1, 38, 30, 4)
    bale(c, 6, 5)
    bale(c, 3, 16)
    bale(c, 10, 17)
    bale(c, 0, 28)
    bale(c, 11, 28)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function OldFloorThings.add(pieces)
  pieces.entrance = { draw = OldFloorThings.entrance, high = 2, flat = true }
  pieces.doorstep = { draw = OldFloorThings.doorstep, high = 2, flat = true }
  pieces.paperLamp = { draw = OldFloorThings.lamp, high = 2, solid = { ".", "#" } }
  pieces.smallPine = { draw = OldFloorThings.pine, high = 2, solid = { ".", "#" } }
  pieces.bales = { draw = OldFloorThings.bales, high = 3, flat = true, solid = { "..", "##", "##" } }
  pieces.quilts = { draw = OldFloorThings.bed, high = 3, flat = true, solid = { "##", "##", "##" } }
  pieces.goldScreen = { draw = OldFloorThings.screen, high = 2, solid = { "...", "###" } }
  return pieces
end

return OldFloorThings
