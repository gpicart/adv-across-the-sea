-- What stands in Olivine City's harbour, as src/MapThings.lua has it: its
-- lighthouse, its boats, its ground of stone, and the lamps, the crates and
-- the parasols drawn here.
local folder = (...):gsub("[^.]+$", "")
local HarbourBoats = require(folder .. "HarbourBoats")
local HarbourGull = require(folder .. "HarbourGull")
local HarbourHomes = require(folder .. "HarbourHomes")
local Lighthouse = require(folder .. "Lighthouse")
local OlivineQuay = require(folder .. "OlivineQuay")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local HarbourThings = {}

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local IRON = { { 123, 140, 181 }, { 82, 99, 148 }, { 57, 66, 115 } }
local LAMP = { { 255, 255, 239 }, { 255, 239, 165 }, { 247, 206, 99 } }
local WOOD = { { 239, 198, 140 }, { 206, 156, 99 }, { 165, 115, 74 }, { 115, 74, 66 } }
local RED = { { 255, 148, 123 }, { 222, 82, 66 }, { 173, 49, 57 } }
local BLUE = { { 140, 198, 255 }, { 82, 140, 222 }, { 49, 82, 156 } }
local STONE = { { 239, 231, 214 }, { 206, 198, 189 }, { 165, 156, 165 } }
local LEAF = { { 156, 222, 115 }, { 90, 173, 90 }, { 49, 123, 82 } }
local GOLD = { { 255, 239, 148 }, { 247, 206, 74 }, { 189, 132, 49 } }

-- A lamp of iron: a globe on a post with a foot.
local GLOBE = { "..####..", ".#WWLL#.", "#WWLLLM#", "#WLLLLM#", "#LLLLMM#", ".#LLMM#.", "..####.." }
local function lamp()
  return Picture.draw(16, 44, function(c)
    c:box(GRAY, 7, 41, 9, 2)
    c:box(INK, 6, 14, 4, 29)
    c:box(IRON[2], 7, 14, 2, 28)
    c:box(IRON[1], 7, 14, 1, 28)
    c:box(INK, 4, 37, 8, 6)
    c:box(IRON[2], 5, 38, 6, 4)
    c:box(IRON[1], 5, 38, 2, 4)
    c:box(INK, 3, 12, 10, 4)
    c:box(IRON[1], 4, 13, 8, 1)
    c:box(IRON[3], 4, 14, 8, 1)
    c:box(INK, 5, 1, 6, 4)
    c:box(IRON[2], 6, 2, 4, 2)
    c:stamp(GLOBE, { ["#"] = INK, W = LAMP[1], L = LAMP[2], M = LAMP[3] }, 4, 5)
    c:light("lamps", 5, 6, 6, 5)
  end)
end

local function crate(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(WOOD[1], x + 1, y + 1, w - 2, 4)
  c:box(INK, x + 1, y + 5, w - 2, 1)
  c:box(WOOD[2], x + 1, y + 6, w - 2, h - 7)
  for line = y + 9, y + h - 2, 4 do c:box(WOOD[3], x + 1, line, w - 2, 1) end
  c:box(WOOD[1], x + 1, y + 6, 2, h - 7)
  c:box(WOOD[3], x + w - 3, y + 6, 2, h - 7)
end

local function barrel(c, x, y)
  c:box(INK, x + 1, y, 11, 18)
  c:box(INK, x, y + 3, 13, 12)
  c:box(WOOD[2], x + 2, y + 1, 9, 16)
  c:box(WOOD[2], x + 1, y + 4, 11, 10)
  c:box(WOOD[1], x + 3, y + 4, 2, 12)
  c:box(WOOD[3], x + 9, y + 4, 2, 12)
  c:box(WOOD[1], x + 2, y + 1, 9, 2)
  c:box(INK, x + 2, y + 3, 9, 1)
  for _, line in ipairs({ 6, 12 }) do c:box(IRON[2], x + 1, y + line, 11, 2) end
end

-- What a ship leaves on the pier: crates, a barrel and a coil of rope.
local function cargo()
  return Picture.draw(32, 32, function(c)
    c:box(GRAY, 3, 30, 29, 2)
    crate(c, 1, 1, 15, 17)
    crate(c, 0, 14, 18, 17)
    barrel(c, 18, 12)
    c:box(INK, 14, 25, 9, 6)
    c:box(GOLD[1], 15, 26, 7, 1)
    c:box(GOLD[3], 15, 27, 7, 1)
    c:box(GOLD[2], 15, 28, 7, 2)
  end)
end

-- A net on two posts, to dry.
local function nets()
  return Picture.draw(32, 28, function(c)
    c:box(GRAY, 3, 26, 28, 1)
    for column = 3, 28 do
      local deep = 13 + math.floor(math.sin(column / 4) * 2)
      for down = 0, deep do
        if (column + down) % 4 == 0 or (column - down) % 4 == 0 then c:dot(BLUE[3], column, 5 + down) end
      end
      if column % 6 == 0 then c:box(column % 12 == 0 and RED[2] or GOLD[2], column, 5 + deep, 3, 3) end
    end
    for _, x in ipairs({ 1, 27 }) do
      c:box(INK, x, 0, 4, 27)
      c:box(WOOD[1], x + 1, 1, 1, 25)
      c:box(WOOD[3], x + 2, 1, 1, 25)
    end
    c:box(INK, 0, 3, 32, 3)
    c:box(WOOD[2], 1, 4, 30, 1)
  end)
end

-- Cloth in stripes over a table or a towel: the panels turn away on the right.
local function parasol(tones)
  return function()
    return Picture.draw(32, 32, function(c)
      c:box(Parts.DUSK, 9, 27, 18, 3)
      c:box(INK, 15, 12, 3, 17)
      c:box(WHITE, 16, 12, 1, 16)
      for line = 0, 11 do
        local half = math.floor(15 * math.sqrt(1 - ((11 - line) / 12) ^ 2) + 0.5)
        for column = -half, half do
          local panel = math.floor((column / (half + 0.5) + 1) * 3)
          local tone = panel % 2 == 0 and tones[column > 6 and 3 or 2] or column > 6 and STONE[2] or WHITE
          if column == -half or column == half or line == 0 then tone = INK end
          c:dot(tone, 16 + column, 2 + line)
        end
      end
      for column = 1, 30 do c:box(INK, column, 14 + (math.floor(column / 5) % 2), 1, 1) end
      c:box(INK, 15, 0, 3, 3)
      c:box(tones[1], 16, 1, 1, 1)
    end)
  end
end

local function towel()
  return Picture.draw(16, 16, function(c)
    c:box({ 206, 189, 115 }, 3, 3, 12, 13)
    c:box(INK, 2, 1, 11, 14)
    for line = 0, 11 do c:box(line % 4 < 2 and WHITE or BLUE[2], 3, 2 + line, 9, 1) end
    c:box(RED[1], 4, 3, 7, 3)
  end)
end

-- Flowers in a barrel cut in half.
local BLOOM = { ".r.y.r.", "rRryYrR", ".rgygr.", "gGgGgGg", "GgGgGgG" }
local function tub()
  return Picture.draw(16, 20, function(c)
    c:box(GRAY, 3, 18, 13, 1)
    c:box(INK, 1, 9, 14, 10)
    c:box(WOOD[2], 2, 10, 12, 8)
    c:box(WOOD[1], 2, 10, 3, 8)
    c:box(WOOD[3], 11, 10, 3, 8)
    c:box(IRON[2], 2, 13, 12, 2)
    local tones = { r = RED[1], R = RED[2], y = GOLD[1], Y = GOLD[2], g = LEAF[1], G = LEAF[2] }
    c:box(LEAF[3], 1, 5, 14, 5)
    for _, x in ipairs({ 1, 8 }) do
      c:stamp(BLOOM, tones, x, x == 1 and 3 or 4)
      c:stamp(BLOOM, tones, x == 1 and 4 or 7, 1)
    end
  end)
end

-- The anchor of an old ship, on a stone.
local ANCHOR = {
  "......####......", ".....#LMMD#.....", ".....#M##M#.....", ".....#M##D#.....", "......#MD#......",
  "..#####MD#####..",
  ".#LLLMMMDDDDDD#.", "..#####MD#####..", "......#LD#......", "......#LD#......", "......#LD#......",
  "......#LD#......",
  ".##...#LD#...##.", "#LM#..#LD#..#MD#", "#LLM#.#LD#.#MDD#", "#LMMM#MMD##MDDD#", ".#LMMMMMDDDDDD#.",
  "..#LMMMMDDDDD#..",
  "...##MMMDDD##...", ".....######.....",
}
local function anchor()
  return Picture.draw(32, 44, function(c)
    c:box(GRAY, 4, 41, 28, 3)
    c:box(INK, 1, 25, 30, 18)
    c:box(STONE[1], 2, 26, 28, 7)
    c:box(STONE[3], 2, 33, 28, 1)
    c:box(STONE[2], 2, 34, 28, 8)
    c:box(STONE[1], 2, 34, 4, 8)
    c:box(INK, 8, 35, 16, 6)
    c:box(GOLD[2], 9, 36, 14, 4)
    c:box(GOLD[3], 11, 37, 10, 1)
    c:stamp(ANCHOR, { ["#"] = INK, L = IRON[1], M = IRON[2], D = IRON[3] }, 8, 8)
  end)
end

-- A board in the colours of the sea, on two posts.
local function board()
  return Picture.draw(16, 18, function(c)
    c:box(GRAY, 2, 16, 14, 1)
    for _, x in ipairs({ 3, 10 }) do
      c:box(INK, x, 9, 3, 8)
      c:box(WOOD[2], x + 1, 9, 1, 7)
    end
    c:box(INK, 0, 1, 16, 11)
    c:box(WHITE, 1, 2, 14, 9)
    c:box(BLUE[2], 2, 3, 12, 7)
    c:box(BLUE[1], 2, 3, 12, 1)
    for i, w in ipairs({ 8, 6 }) do c:box(WHITE, 4, 3 + i * 2, w, 1) end
  end)
end

-- Two posts and the chain between them.
local function chain()
  return Picture.draw(16, 16, function(c)
    for x = 2, 13 do
      local y = 5 + math.floor(4 * math.sin((x - 2) / 11 * math.pi) + 0.5)
      c:box(INK, x, y, 1, 3)
      if x % 3 > 0 then c:dot(IRON[1], x, y + 1) end
    end
    for _, x in ipairs({ 0, 11 }) do
      c:box(INK, x, 2, 5, 13)
      c:box(IRON[2], x + 1, 3, 3, 11)
      c:box(IRON[1], x + 1, 3, 1, 11)
      c:box(GOLD[2], x + 1, 5, 3, 2)
    end
  end)
end

-- Where the stairs of the pier go down: a red carpet edged in gold.
local function mat()
  return Picture.draw(32, 16, function(c)
    c:box(INK, 0, 0, 32, 16)
    c:box(RED[3], 1, 1, 30, 15)
    c:box(GOLD[2], 3, 2, 26, 14)
    c:box(RED[2], 4, 3, 24, 13)
    for line = 0, 3 do c:box(GOLD[1], 13 + line, 8 + line, 6 - line * 2, 1) end
    c:box(GOLD[1], 15, 5, 2, 4)
  end)
end

local WIDE = Lighthouse.CELLS

-- The boats have no cells of their own: the sea there is one that nobody
-- swims in (`w` in src/MapGrid.lua), and goes on moving under them.
local THINGS = {
  lighthouse = { cells = { WIDE, 3 }, high = Lighthouse.HIGH, draw = Lighthouse.draw },
  lighthouseLamp = { cells = { WIDE, 0 }, high = Lighthouse.TOP, draw = Lighthouse.top, frames = Lighthouse.FRAMES },
  olivineQuay = { cells = { OlivineQuay.WIDE, OlivineQuay.HIGH }, high = OlivineQuay.HIGH, flat = true,
    draw = OlivineQuay.draw, seen = OlivineQuay.seen },
  fishingBoat = { cells = { 5, 0 }, high = 4, draw = HarbourBoats.fishing, frames = HarbourBoats.FRAMES },
  sailingBoat = { cells = { 3, 0 }, high = 6, draw = HarbourBoats.sailing, frames = HarbourBoats.FRAMES },
  rowingBoat = { cells = { 2, 0 }, high = 2, draw = HarbourBoats.rowing, frames = HarbourBoats.FRAMES },
  gullPost = { cells = { 1, 0 }, high = 2, draw = HarbourGull.draw, frames = HarbourBoats.FRAMES },
  buoy = { cells = { 1, 0 }, high = 2, draw = HarbourBoats.buoy, frames = HarbourBoats.FRAMES },
  harbourLamp = { cells = { 1, 1 }, high = 3, draw = lamp },
  cargo = { cells = { 2, 1 }, high = 2, draw = cargo },
  nets = { cells = { 2, 1 }, high = 2, draw = nets },
  redParasol = { cells = { 2, 1 }, high = 2, draw = parasol(RED) },
  blueParasol = { cells = { 2, 1 }, high = 2, draw = parasol(BLUE) },
  harbourSign = { cells = { 1, 1 }, high = 2, draw = board },
  chain = { cells = { 1, 1 }, high = 1, draw = chain },
  pierMat = { cells = { 2, 1 }, high = 1, flat = true, draw = mat },
  towel = { cells = { 1, 1 }, high = 1, flat = true, draw = towel },
  flowerTub = { cells = { 1, 1 }, high = 2, draw = tub },
  anchor = { cells = { 2, 1 }, high = 3, draw = anchor },
  -- The doors of these are on the second cell.
  harbourCafe = { cells = { 5, 3 }, high = 6, draw = HarbourHomes.cafe },
  fishersHome = { cells = { 5, 3 }, high = 5, draw = HarbourHomes.fishers },
  coralHome = { cells = { 5, 3 }, high = 5, draw = HarbourHomes.coral },
  sandHome = { cells = { 5, 3 }, high = 5, draw = HarbourHomes.sand },
}

-- `all`: the things of the towns.
function HarbourThings.add(all)
  for name, thing in pairs(THINGS) do all[name] = thing end
  return all
end

return HarbourThings
