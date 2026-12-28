-- What stands in the hall of the sages (src/SagesHall.lua): a bell in its
-- frame, a small TIN TOWER, lamps, maples in a pot, and the leaves that the
-- wind brings in by the gate.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local Picture = require(folder .. "Picture")
local SagesGate = require(folder .. "SagesGate")

local SagesThings = {}

local INK, RED, MAPLE, AMBER, GOLD = SagesGate.INK, SagesGate.RED, SagesGate.MAPLE, SagesGate.AMBER, GymRoom.GOLD
local BRONZE = { { 222, 231, 173 }, { 148, 181, 132 }, { 99, 140, 115 }, { 57, 90, 90 } }
local WOOD = { { 206, 148, 107 }, { 165, 107, 82 }, { 123, 74, 66 } }
local CREAM = { 255, 239, 206 }

local function painted(wide, high, draw)
  local c = GymRoom.new({ wide = wide, high = high })
  draw(c)
  return { width = wide, height = high, pixels = c.pixels }
end

-- Half the width of the bell at each of its lines.
local BELL = { 3, 5, 6, 7, 7, 7, 8, 8, 8, 8, 8, 8, 8, 9, 9, 9, 9, 10, 10 }

local function bell(c, x, top)
  c:boxes({ { INK, -2, -5, 4, 6 }, { GOLD[2], -1, -4, 2, 4 } }, x, top)
  for line, half in ipairs(BELL) do
    local y = top + line - 1
    local isBand = line == 6 or line == 13 or line == 18
    for column = -half, half - 1 do
      local share = (column + half) / (half * 2)
      local tone = share < 0.15 and 2 or share < 0.35 and 1 or share < 0.7 and 2 or 3
      if isBand then tone = math.min(4, tone + 1) end
      c:dot((column == -half or column == half - 1 or line == 1) and INK or BRONZE[tone], x + column, y)
    end
  end
  c:box(INK, x - 10, top + #BELL, 20, 1)
  c:rings(x, top + 14.5, 2.5, 2.5, { { BRONZE[4], 1 }, { BRONZE[1], 0.6 } })
end

-- The frame: two posts on their feet and a beam that goes past them.
function SagesThings.bell()
  return painted(32, 48, function(c)
    c:box(Picture.SHADOW, 3, 44, 29, 3)
    for _, x in ipairs({ 1, 26 }) do
      c:boxes({ { INK, 0, 9, 5, 36 }, { RED[2], 1, 9, 3, 35 }, { RED[1], 1, 9, 1, 35 }, { INK, -1, 40, 7, 6 },
        { GOLD[2], 0, 41, 5, 4 }, { GOLD[1], 0, 41, 2, 3 } }, x)
    end
    c:boxes({ { INK, 0, 5, 32, 7 }, { RED[1], 1, 6, 30, 1 }, { RED[2], 1, 7, 30, 3 }, { RED[3], 1, 10, 30, 1 },
      { GOLD[2], 1, 6, 2, 5 }, { GOLD[2], 29, 6, 2, 5 } })
    bell(c, 16, 16)
    c:boxes({ { INK, 5, 40, 22, 4 }, { RED[2], 6, 41, 20, 2 }, { RED[1], 6, 41, 20, 1 } })
  end)
end

local ROOFS = 9

-- A roof of the tower, its corners of gold, and the windows below it.
local function roof(c, half, y)
  c:boxes({ { INK, -half + 2, 2, half * 2 - 4, 3 }, { CREAM, -half + 3, 3, half * 2 - 6, 1 },
    { INK, -half, 1, half * 2, 2 }, { INK, -half + 1, 0, half * 2 - 2, 1 },
    { MAPLE[2], -half + 2, 0, half * 2 - 4, 1 }, { RED[2], -half + 1, 1, half * 2 - 2, 1 },
    { GOLD[2], -half, 1, 1, 1 }, { GOLD[2], half - 1, 1, 1, 1 } }, 16, y)
  for x = 16 - half + 5, 16 + half - 6, 3 do c:dot(RED[4], x, y + 3) end
end

-- The tower behind the hall, with its nine roofs, on a table.
function SagesThings.tower()
  return painted(32, 64, function(c)
    c:box(Picture.SHADOW, 4, 60, 28, 3)
    c:boxes({ { INK, 14, 7, 4, 8 }, { GOLD[2], 15, 8, 2, 7 }, { INK, 13, 10, 6, 1 }, { INK, 13, 12, 6, 1 } })
    for i = 0, ROOFS - 1 do roof(c, 6 + math.floor(i * 0.75), 14 + i * 4) end
    c:boxes({ { INK, 1, 50, 30, 5 }, { WOOD[1], 2, 51, 28, 2 }, { WOOD[2], 2, 53, 28, 1 }, { INK, 3, 54, 26, 7 },
      { WOOD[2], 4, 55, 24, 5 }, { WOOD[3], 4, 58, 24, 2 }, { WOOD[3], 15, 55, 1, 5 }, { GOLD[2], 12, 56, 2, 1 },
      { GOLD[2], 17, 56, 2, 1 }, { GOLD[2], 2, 51, 2, 3 }, { GOLD[2], 28, 51, 2, 3 } })
  end)
end

local GLOW = { { 255, 255, 239 }, { 255, 247, 189 }, { 255, 222, 123 } }

-- A lamp of paper as tall as a man, with a small roof.
function SagesThings.lamp()
  return painted(16, 32, function(c)
    c:box(Picture.SHADOW, 4, 29, 12, 2)
    c:boxes({ { INK, 4, 0, 8, 2 }, { INK, 2, 1, 12, 2 }, { INK, 1, 3, 14, 3 }, { RED[1], 4, 1, 8, 1 },
      { RED[2], 3, 2, 10, 1 }, { RED[2], 2, 3, 12, 1 }, { RED[3], 2, 4, 12, 1 }, { INK, 3, 6, 10, 15 },
      { GLOW[3], 4, 6, 8, 14 }, { GLOW[2], 5, 8, 6, 11 }, { GLOW[1], 6, 10, 4, 7 }, { RED[3], 4, 12, 8, 1 },
      { INK, 2, 20, 12, 3 }, { RED[2], 3, 21, 10, 1 }, { INK, 6, 23, 4, 4 }, { RED[2], 7, 23, 2, 4 },
      { INK, 3, 26, 10, 4 }, { RED[2], 4, 27, 8, 2 }, { RED[1], 4, 27, 8, 1 } })
  end)
end

local CHINA = { { 247, 247, 255 }, { 189, 206, 239 }, { 99, 123, 189 } }

-- A maple as small as a flower, in a pot of china.
function SagesThings.maple()
  return painted(16, 32, function(c)
    c:box(Picture.SHADOW, 4, 29, 12, 2)
    for _, bit in ipairs({ { 7, 20 }, { 7, 18 }, { 6, 16 }, { 6, 14 }, { 8, 14 }, { 9, 12 } }) do
      c:boxes({ { INK, -1, 0, 4, 2 }, { WOOD[2], 0, 0, 2, 2 } }, bit[1], bit[2])
    end
    for _, at in ipairs({ { 11, 11, 4 }, { 4, 11, 4 }, { 8, 6, 5 } }) do
      c:balls({ MAPLE[3], MAPLE[2], MAPLE[1] }, { at }, { edge = MAPLE[4], leaves = 0.3, soft = 0 })
    end
    c:boxes({ { INK, 2, 21, 12, 3 }, { CHINA[1], 3, 22, 10, 1 }, { INK, 3, 24, 10, 6 }, { CHINA[2], 4, 24, 8, 5 },
      { CHINA[1], 4, 24, 2, 5 }, { CHINA[3], 4, 26, 8, 1 }, { CHINA[3], 11, 24, 1, 5 } })
  end)
end

local WIND = { wide = 80, high = 80, frames = 24 }
-- Where each leaf comes in, how far it goes to a side, and when.
local FLYING = { { 26, 16, 26, 0, MAPLE }, { 48, 22, -30, 9, AMBER }, { 38, 14, 12, 17, MAPLE } }
local TURNS = { { "aa.", ".ab", "..b" }, { ".a.", "aab", ".b." }, { "..a", "ab.", "b.." }, { "aab", "...", "..." } }

-- Leaves that come in by the gate, a while in the air, and are gone.
function SagesThings.leaves(frame)
  return painted(WIND.wide, WIND.high, function(c)
    for i, one in ipairs(FLYING) do
      local at = ((frame or 0) + one[4]) % WIND.frames
      local share = at / 18
      if share < 1 then
        local x = one[1] + one[3] * share + 5 * math.sin(share * 9 + i)
        c:stamp(TURNS[(math.floor(at / 2) + i) % #TURNS + 1], { a = one[5][2], b = one[5][4] }, math.floor(x),
          math.floor(one[2] + 50 * share))
      end
    end
  end)
end

-- `pieces`: those of src/Furniture.lua.
function SagesThings.add(pieces)
  pieces.sagesBell = { draw = SagesThings.bell, high = 3, flat = true, solid = { "..", "##", "##" } }
  pieces.sagesTower = { draw = SagesThings.tower, high = 4, flat = true, solid = { "..", "..", "##", "##" } }
  pieces.sagesLamp = { draw = SagesThings.lamp, high = 2, solid = { ".", "#" } }
  pieces.sagesMaple = { draw = SagesThings.maple, high = 2, solid = { ".", "#" } }
  pieces.windLeaves = { draw = SagesThings.leaves, high = 5, frames = WIND.frames }
  return pieces
end

return SagesThings
