-- What is walked in Azalea Town's GYM: planks and webs around the cut top of a
-- giant tree, over the forest (src/TreeDeep.lua).
--
--   .  planks   w  a web   s  the wood of the cut trunk   b  the branch by
--   which one comes in     o  nothing below
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")
local Pixels = require(folder .. "Pixels")
local TreeWebs = require(folder .. "TreeWebs")

local TreeFloor = {}

local CELL = 16
TreeFloor.FLOOR = HoleFloor.new({
  "oooooooooooooooooooooooooo",
  "oooooooooooooooooooooooooo",
  "oooooooooooooooooooooooooo",
  "oooooooooooooooooooooooooo",
  "oooooooo...wwww...oooooooo",
  "oooooooo...wwww...oooooooo",
  "oooooooo..oowwoo..oooooooo",
  "oooooooo..osssso..oooooooo",
  "oooooooowossssssowoooooooo",
  "oooooooowossssssowoooooooo",
  "oooooooo..osssso..oooooooo",
  "oooooooo..oowwoo..oooooooo",
  "oooooooo..........oooooooo",
  "oooooooo..........oooooooo",
  "oooooooooobbbbbboooooooooo",
  "oooooooooobbbbbboooooooooo",
  "ooooooooooobbbbooooooooooo",
  "ooooooooooobbbbooooooooooo",
  "oooooooooooooooooooooooooo",
}, ".wsb", "all")

-- The cut top of the trunk: its middle, and half its width and height.
TreeFloor.TRUNK = { x = 208, y = 144, w = 52, h = 41 }

-- The webs one walks on, in pixels: x, y, w, h, and whether one goes up and
-- down by them.
TreeFloor.WEBS = { { 176, 64, 64, 32 }, { 128, 128, 16, 32, true }, { 272, 128, 16, 32, true },
  { 192, 96, 32, 16, true }, { 192, 176, 32, 16, true } }

local INK = { 57, 33, 33 }
local PLANK = { { 231, 181, 115 }, { 206, 148, 90 }, { 181, 123, 74 }, { 132, 82, 57 }, { 99, 57, 49 } }
local WOOD = { { 255, 222, 156 }, { 239, 198, 123 }, { 222, 173, 99 }, { 189, 132, 74 } }
local BARK = { { 165, 115, 82 }, { 132, 90, 66 }, { 99, 66, 57 }, { 74, 49, 49 } }
local MOSS = { { 156, 206, 82 }, { 107, 165, 66 }, { 66, 123, 57 } }

local function at(x, y) return TreeFloor.FLOOR:letter(x, y) end

-- Planks across, two in a cell, each as long as it came.
local function planks(c, x, y)
  for line = 0, CELL - 1 do
    local row = y * 2 + math.floor(line / 8)
    local down = line % 8
    for column = 0, CELL - 1 do
      local px = x * CELL + column
      local along = (px + Pixels.chance(row, 1, 2) * 40) % 44
      local tone = 2 + (Pixels.chance(row, math.floor((px + Pixels.chance(row, 1, 2) * 40) / 44), 5) < 0.4 and 1 or 0)
      if down == 0 then tone = 1 elseif down == 7 or along < 1 then tone = 4 end
      if down > 1 and down < 6 and Pixels.rough(px, row * 3 + down, 8) > 0.55 then tone = tone + 1 end
      if (along > 2 and along < 4 or along > 41 and along < 43) and down == 3 then tone = 5 end
      c:dot(PLANK[math.min(5, tone)], px, y * CELL + line)
    end
  end
end

local THICK = 9 -- lines of the edge of the planks that are seen

-- The side of the planks towards us, with moss and roots that hang from it.
local function edge(c, x, y)
  local left, top = x * CELL, (y + 1) * CELL
  c:box(PLANK[4], left, top, CELL, THICK - 2)
  c:box(PLANK[3], left, top, CELL, 1)
  c:box(PLANK[5], left, top + 4, CELL, 1)
  c:box(INK, left, top + THICK - 2, CELL, 1)
  for column = 0, CELL - 1 do
    local long = math.floor(Pixels.rough(left + column, y + 3, 6) * 7)
    if long > 0 then
      c:box(MOSS[2], left + column, top, 1, long)
      c:dot(MOSS[1], left + column, top)
      c:dot(MOSS[3], left + column, top + long)
    end
  end
end

local function rim(c, x, y)
  local left, top = x * CELL, y * CELL
  if at(x - 1, y) == "o" then c:box(INK, left, top, 1, CELL) c:box(PLANK[1], left + 1, top, 1, CELL) end
  if at(x + 1, y) == "o" then c:box(INK, left + 15, top, 1, CELL) c:box(PLANK[4], left + 14, top, 1, CELL) end
  if at(x, y - 1) == "o" then c:box(INK, left, top, CELL, 1) end
end

local WIDE, THIN = 50, 35 -- half the branch, at the planks and where it ends

-- The branch by which one comes in, thicker towards the planks, with its bark
-- at both sides and worn flat where it is walked.
local function branch(c, from, to)
  for y = from, to do
    local share = math.max(0, math.min(1, (y - from - 2 * CELL) / 24))
    local half = WIDE - (WIDE - THIN) * share * share * (3 - 2 * share) + Pixels.rough(y, 4, 20) * 2
    for x = -math.ceil(half), math.ceil(half) do
      local out = math.abs(x) / half
      local grain = Pixels.rough(x + Pixels.rough(y, 9, 40) * 5, 12, 5)
      local tones, tone = WOOD, grain > 0.45 and 4 or grain > 0.1 and 3 or 2
      if out > 0.84 then
        local isMoss = Pixels.rough(y + x * 0.4, x < 0 and 5 or 6, 9) > 0.15
        tones, tone = isMoss and MOSS or BARK, (x < 0 and 1 or 2) + (grain > 0.3 and 1 or 0)
      end
      c:dot(out > 1 - 1.2 / half and INK or tones[tone], TreeFloor.TRUNK.x + x, y)
    end
  end
end

-- The side of the trunk, that is seen under its cut top.
local function bark(dx, below)
  if below > 1 then return nil end
  return below > 0.97 and INK or BARK[math.floor((dx + 60) / 4) % 2 == 0 and 2 or 3]
end

-- Its cut top: rings, and cracks from the middle.  `out`: 1 at its border.
local function rings(dx, dy, out)
  local angle = math.atan2(dy, dx)
  if out > 0.97 then return INK end
  if out > 0.88 then return BARK[math.floor(angle * 22) % 3 == 0 and 3 or dy < 0 and 1 or 2] end
  local ring = out * 13 + Pixels.rough((angle + 3.2) * 6, 8, 5) * 0.5
  local crack = math.abs((angle / 6.283 * 5 + 0.2) % 1 - 0.5) * out * 30
  if crack < 0.35 and out > 0.35 or ring % 1 < 0.22 then return WOOD[4] end
  return WOOD[math.floor(ring) % 3 == 0 and 3 or dx + dy < 0 and 1 or 2]
end

local function stump(c)
  local trunk = TreeFloor.TRUNK
  local function far(dx, dy) return math.sqrt((dx / trunk.w) ^ 2 + (dy / trunk.h) ^ 2) end
  for dy = -trunk.h, trunk.h + 8 do
    for dx = -trunk.w, trunk.w do
      local out = far(dx, dy)
      local tone = out <= 1 and rings(dx, dy, out) or dy > 0 and bark(dx, far(dx, dy - 8)) or nil
      c:dot(tone, trunk.x + dx, trunk.y + dy)
    end
  end
end

-- Where leaves cover the borders and the corners: x, y and about half how
-- wide.
local LEAVES = {
  { 6, 20, 30 }, { 44, 4, 26 }, { 90, -4, 24 }, { 140, 0, 22 }, { 188, -8, 24 }, { 236, -4, 22 }, { 284, 0, 26 },
  { 334, -4, 26 }, { 384, 4, 28 }, { 410, 28, 26 }, { 0, 72, 24 }, { 4, 122, 28 }, { -2, 176, 24 }, { 6, 226, 28 },
  { 12, 280, 32 }, { 58, 300, 26 }, { 104, 304, 26 }, { 146, 302, 22 }, { 414, 80, 26 }, { 418, 134, 24 },
  { 410, 184, 28 }, { 416, 236, 26 }, { 404, 284, 32 }, { 356, 302, 26 }, { 310, 304, 26 }, { 270, 302, 22 },
}
local TUFTS = { { 122, 60, 15 }, { 296, 58, 14 }, { 120, 226, 16 }, { 299, 224, 15 }, { 116, 112, 11 },
  { 301, 176, 12 }, { 150, 238, 13 }, { 268, 240, 13 } }

local BLOOM = { ".pp.pp.", "pPPpPPp", "pPPyPPp", ".pyYyp.", "pPPyPPp", "pPPpPPp", ".pp.pp." }

local BLOOMS = { { 116, 54 }, { 298, 52 }, { 114, 222 }, { 302, 218 }, { 146, 233 }, { 270, 235 }, { 126, 230 } }

local function flowers(c)
  for i, spot in ipairs(BLOOMS) do
    local isPink = i % 2 == 0
    c:stamp(BLOOM, { p = isPink and { 222, 99, 148 } or { 206, 206, 239 }, P = isPink and { 255, 156, 189 }
      or { 255, 255, 255 }, y = { 247, 189, 66 }, Y = { 255, 231, 123 } }, spot[1] - 3, spot[2] - 3)
  end
end

local function draw(c)
  local floor = TreeFloor.FLOOR
  stump(c)
  branch(c, 14 * CELL, floor.high - 1)
  floor:cells(function(x, y, letter)
    if letter ~= "." then return end
    planks(c, x, y)
    rim(c, x, y)
    if at(x, y + 1):find("[ow]") then edge(c, x, y) end
  end)
  for _, web in ipairs(TreeFloor.WEBS) do TreeWebs.bridge(c, web, web[5]) end
  for i, one in ipairs(TUFTS) do TreeWebs.leaves(c, one[1], one[2], one[3], i + 40) end
  for i, one in ipairs(LEAVES) do TreeWebs.leaves(c, one[1], one[2], one[3], i) end
  flowers(c)
end

-- `pieces`: those of src/Furniture.lua.
function TreeFloor.add(pieces)
  pieces.treeTop = TreeFloor.FLOOR:piece(draw)
  return pieces
end

return TreeFloor
