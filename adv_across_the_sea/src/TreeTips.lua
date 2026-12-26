-- The point of a tree, seen over whatever is behind it.  Kanto has blocks of
-- its own for the ground and for tall grass; for the rest, a block and the tip
-- on it are one number here, and src/HostTiles.lua puts them together.
local TreeTips = {}

local GRASS, TALL = 0x00E, 0x00B -- a tip over each, its left half; the right one is next
local PLAIN = { [0x008] = true, [0x009] = true, [0x010] = true, [0x011] = true }
local TALL_GRASS = 0x00D
local STEP = 0x1000000 -- above any number of src/HostTiles.lua

-- A block with half a tip: `side` is 0 or 1, and `set` that of the tree.
function TreeTips.over(block, side, set)
  if PLAIN[block] then return GRASS + side + set end
  if block == TALL_GRASS and set == 0 then return TALL + side end
  return block + (GRASS + side + set) * STEP
end

-- What is over the people in `top`, seen over a block of the ground; over
-- plain grass, which `top` has, and a tree, with a crown there already, it is
-- `top` alone.
function TreeTips.roof(block, top)
  if not top then return block end
  return (PLAIN[block] or block >= STEP) and top or block + top * STEP
end

-- The block, and the one whose tip goes over it, if there is any.
function TreeTips.split(number)
  local tip = math.floor(number / STEP)
  return number % STEP, tip > 0 and tip or nil
end

return TreeTips
