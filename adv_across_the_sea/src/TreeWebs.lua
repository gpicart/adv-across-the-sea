-- Webs of thread and masses of leaves, for the treetop of Azalea Town's GYM
-- (src/TreeFloor.lua, src/TreeDeep.lua).
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local TreeWebs = {}

local THREAD = { { 255, 255, 255 }, { 214, 231, 247 }, { 156, 181, 214 } }
local LEAVES = { { 16, 66, 41 }, { 24, 99, 49 }, { 49, 140, 57 }, { 90, 181, 66 }, { 156, 222, 90 } }
local INK = { 16, 41, 33 }

local ROUND = 2 * math.pi

-- Which thread of a web passes at dx, dy from its middle; nil where none.
-- `spokes`: how many go out; `apart`: pixels between two turns.
local function threadAt(dx, dy, spokes, apart)
  local far = math.sqrt(dx * dx + dy * dy)
  if ROUND * far / spokes < 2.6 then spokes = spokes / 2 end -- not all of them get to the middle
  local at = (math.atan2(dy, dx) / ROUND + 0.02) * spokes
  local off = at - math.floor(at + 0.5)
  if math.abs(off) / spokes * ROUND * far < 0.5 or far < 1 then return THREAD[1] end
  -- Each turn hangs a little towards the middle, from spoke to spoke.
  local turn = far * (1 + 0.55 * (0.25 - off * off)) % apart
  return turn < 1 and THREAD[2] or nil
end

-- A round web with nothing between its threads.
function TreeWebs.round(c, x, y, half, spokes, apart)
  for dy = -half, half do
    for dx = -half, half do
      if dx * dx + dy * dy <= half * half then c:dot(threadAt(dx, dy, spokes, apart), x + dx, y + dy) end
    end
  end
end

-- A twisted rope of thread, from one point to another.
local function rope(c, x1, y1, x2, y2)
  local long = math.max(math.abs(x2 - x1), math.abs(y2 - y1))
  local isFlat = math.abs(x2 - x1) >= math.abs(y2 - y1)
  for i = 0, long do
    local x, y = x1 + (x2 - x1) * i / long, y1 + (y2 - y1) * i / long
    for wide = 0, 2 do
      local tone = THREAD[wide == 2 and 3 or (i + wide * 2) % 5 < 2 and 2 or 1]
      c:dot(tone, x + (isFlat and 0 or wide), y + (isFlat and wide or 0))
    end
  end
end

-- One that is walked, over a gap { x, y, w, h }, with its ropes along the way
-- one goes, and tied to the wood at both ends.
function TreeWebs.bridge(c, gap, isUpright)
  local x, y, w, h = unpack(gap)
  for line = 0, h - 1 do
    for column = 0, w - 1 do
      c:dot(threadAt(column - w / 2, line - h / 2, w > 40 and 16 or 12, 5), x + column, y + line)
    end
  end
  local TIE = 6
  if isUpright then
    rope(c, x, y - TIE, x, y + h + TIE)
    rope(c, x + w - 3, y - TIE, x + w - 3, y + h + TIE)
  else
    rope(c, x - TIE, y, x + w + TIE, y)
    rope(c, x - TIE, y + h - 3, x + w + TIE, y + h - 3)
  end
end

-- Leaves in one mass around x, y; `half` is about half how wide.
function TreeWebs.leaves(c, x, y, half, seed)
  local balls = { { x, y, half * 0.62 } }
  for i = 1, 6 do
    local angle = (i + Pixels.chance(i, seed, 1) * 0.6) / 6 * ROUND
    local far = half * (0.45 + Pixels.chance(seed, i, 2) * 0.2)
    balls[i + 1] = { x + math.cos(angle) * far, y + math.sin(angle) * far * 0.85,
      half * (0.36 + Pixels.chance(seed, i, 3) * 0.12) }
  end
  c:balls(LEAVES, balls, { edge = INK, leaves = 0.5, soft = 0.7 })
end

return TreeWebs
