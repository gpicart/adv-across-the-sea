-- The webs of Azalea Town's GYM (src/TreeFloor.lua): those one walks on, tied
-- to white cords, and those of the spiders that live in the trees.
local TreeWebs = {}

local INK, WHITE, SILK = { 90, 57, 49 }, { 255, 255, 255 }, { 198, 222, 222 }
local LEAVES = { 41, 99, 82 } -- seen through a web
local FAR = { { 181, 231, 206 }, { 140, 198, 173 } }
local THREADS = 8

-- A web from its middle: half its width and height, the tones of its threads
-- and of its rings, and where each ring is, of 1.  Only what is inside `box`
-- (x, y, w, h) is drawn, if there is one.
local function web(c, x, y, wide, high, look)
  local box, points = look.box, {}
  local own = { dot = function(_, rgb, px, py)
    px, py = math.floor(px), math.floor(py)
    if not box or px >= box[1] and px < box[1] + box[3] and py >= box[2] and py < box[2] + box[4] then
      c:dot(rgb, px, py)
    end
  end }
  local function thread(rgb, from, to, share)
    c.line(own, rgb, x + from[1] * share, y + from[2] * share, x + to[1] * share, y + to[2] * share)
  end
  for i = 0, THREADS do
    local angle = 2 * math.pi * i / THREADS + 0.39
    points[i] = { math.cos(angle) * wide, math.sin(angle) * high }
  end
  for _, share in ipairs(look.rings) do
    for i = 1, THREADS do
      local from, to = points[i - 1], points[i]
      local middle = { (from[1] + to[1]) / 2 * 0.86, (from[2] + to[2]) / 2 * 0.86 }
      thread(look[2], from, middle, share)
      thread(look[2], middle, to, share)
    end
  end
  for i = 1, THREADS do thread(look[1], { 0, 0 }, points[i], box and 1.6 or 1) end
end

-- x, y, w, h, and whether one goes up and down by it.
local WAYS = { { 176, 64, 64, 32 }, { 192, 96, 32, 16, true }, { 192, 172, 32, 20, true }, { 128, 128, 16, 32, true },
  { 272, 128, 16, 32, true } }

local function cords(c, x, y, w, h, isUpright)
  if isUpright then
    c:boxes({ { INK, -1, 0, 1, h }, { WHITE, 0, 0, 2, h }, { INK, w, 0, 1, h }, { WHITE, w - 2, 0, 2, h } }, x, y)
  else
    c:boxes({ { INK, 0, -1, w, 1 }, { WHITE, 0, 0, w, 2 }, { WHITE, 0, h - 2, w, 2 }, { INK, 0, h, w, 1 } }, x, y)
  end
end

function TreeWebs.walked(c)
  for _, way in ipairs(WAYS) do
    local x, y, w, h = unpack(way)
    local isLong = w >= h
    local count = math.floor((isLong and w / h or h / w) + 0.5)
    local wide, high = isLong and w / count or w, isLong and h or h / count
    local rings = math.min(wide, high) * 0.62 < 11 and { 0.42, 0.82, 1.2 } or { 0.28, 0.55, 0.82, 1.1 }
    c:box(LEAVES, x, y, w, h)
    for i = 0, count - 1 do
      web(c, x + (isLong and i or 0) * wide + wide / 2, y + (isLong and 0 or i) * high + high / 2, wide * 0.62,
        high * 0.62, { WHITE, SILK, rings = rings, box = way })
    end
    cords(c, unpack(way))
  end
end

local SPIDER = { "k.kk.k", ".kyyk.", "kkrykk", ".kyyk.", "k.kk.k" }

function TreeWebs.hung(c)
  for _, one in ipairs({ { 60, 58, 30 }, { 352, 74, 32 }, { 48, 196, 26 }, { 366, 214, 28 }, { 208, 24, 24 } }) do
    local x, y, half = unpack(one)
    web(c, x, y, half, half, { FAR[1], FAR[2], rings = { 0.3, 0.62, 0.94 } })
    if y > half then
      c:line(FAR[1], x + 6, y + 8, x + 6, y + 20)
      c:stamp(SPIDER, { k = { 33, 57, 49 }, y = { 222, 198, 74 }, r = { 198, 74, 66 } }, x + 4, y + 19)
    end
  end
end

return TreeWebs
