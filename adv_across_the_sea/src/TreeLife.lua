-- What lives in the treetop of Azalea Town's GYM: birds that cross over the
-- forest, butterflies, SPINARAK on their webs, and leaves that fall.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local TreeWebs = require(folder .. "TreeWebs")

local TreeLife = {}

local BIRDS, FLOCK = 3, 5
local PLACE = { w = 416, h = 304 } -- of the room

-- A flock of birds far below, each with its wings going up and down.
function TreeLife.birds(view, size, time)
  local g = love.graphics
  for flock = 1, BIRDS do
    local turn = time / (13 + flock * 3) + flock * 0.4
    local at, share = math.floor(turn), turn % 1
    local isBack = Pixels.chance(flock, at, 1) < 0.5
    local way = isBack and -1 or 1
    local x = (isBack and 1 - share or share) * (PLACE.w + 300) - 150
    local y = Pixels.chance(at, flock, 2) * PLACE.h + share * 60
    for i = 0, FLOCK - 1 do
      local rank = math.ceil(i / 2)
      local left, top = view:seen(size, x - way * rank * 15, y + (i % 2 == 0 and 1 or -1) * rank * 11)
      local wing = math.sin(time * 9 + i * 1.3 + flock)
      local reach = 3 + math.floor((wing + 1) * 1.5)
      g.setColor(0.35, 0.22, 0.16, 1)
      g.rectangle("fill", left - 2, top - 1, 5, 2)
      g.setColor(0.72, 0.5, 0.32, 1)
      g.polygon("fill", left - 1, top, left + 2, top, left - way * 2, top - reach - 1)
      g.polygon("fill", left - 1, top, left + 2, top, left - way * 2, top + reach + 1)
      g.setColor(0.97, 0.9, 0.7, 1)
      g.rectangle("fill", left + way * 2, top - 1, 1, 2)
    end
  end
end

local WINGS = { { 1, 1, 1 }, { 0.98, 0.85, 0.4 }, { 0.75, 0.75, 1 } }
local FLUTTERS = 9

function TreeLife.butterflies(view, time)
  local g = love.graphics
  for i = 1, FLUTTERS do
    local x = Pixels.chance(i, 1, 21) * PLACE.w + math.sin(time * 0.5 + i * 2) * 34 + math.sin(time * 1.7 + i) * 8
    local y = Pixels.chance(i, 2, 21) * PLACE.h + math.cos(time * 0.43 + i * 3) * 26 + math.sin(time * 3 + i) * 4
    local left, top = view:seen(1.05, x, y)
    local isOpen = math.sin(time * 14 + i * 2) > 0
    g.setColor(0.15, 0.12, 0.25, 1)
    g.rectangle("fill", left, top - 1, 1, 4)
    g.setColor(WINGS[i % #WINGS + 1])
    local wide = isOpen and 3 or 1
    g.rectangle("fill", left - wide, top - 1, wide, 2)
    g.rectangle("fill", left + 1, top - 1, wide, 2)
    g.rectangle("fill", left - math.max(1, wide - 1), top + 1, math.max(1, wide - 1), 1)
    g.rectangle("fill", left + 1, top + 1, math.max(1, wide - 1), 1)
  end
end

local LEAVES = 22
local TINTS = { { 0.62, 0.84, 0.32 }, { 0.36, 0.65, 0.27 }, { 0.93, 0.76, 0.3 } }

-- Leaves that go down in the wind, from above the walks to under them.
function TreeLife.leaves(view, time, from, to)
  local g = love.graphics
  for i = 1, LEAVES do
    local turn = time / (7 + i % 5) + i * 0.31
    local at, share = math.floor(turn), turn % 1
    local size = 1.15 - share * 0.6
    if size > from and size <= to then
      local x = Pixels.chance(i, at, 31) * PLACE.w + share * 50 + math.sin(time * 2 + i) * 9
      local y = Pixels.chance(at, i, 32) * PLACE.h + share * 30
      local left, top = view:seen(size, x, y)
      local tone, turned = TINTS[i % 3 + 1], math.sin(time * 4 + i) > 0
      local dim = math.min(1, size + 0.1)
      g.setColor(tone[1] * dim, tone[2] * dim, tone[3] * dim, math.min(1, (1 - share) * 4))
      g.rectangle("fill", left, top, turned and 3 or 2, turned and 1 or 2)
      if turned then g.rectangle("fill", left + 1, top + 1, 2, 1) end
    end
  end
end

-- Webs with somebody at home: their middle, and half their width.
local NESTS = { { 76, 86, 34 }, { 342, 128, 36 }, { 78, 196, 30 }, { 336, 226, 28 } }

local SPINARAK = {
  "..k...kk...k..", ".k.k.kGGk.k.k.", ".k..kGgggk..k.", "y..kGgkkggk..y", ".kkkggggggkkk.", "k..kgkggkgk..k",
  "y..kgkkkkgk..y", ".kkkggggggkkk.", "k..kkgwwgkk..k", "y..k.kggk.k..y", "...k.rkkr.k...", "...y.......y..",
}

local art

local function load()
  art = { webs = {} }
  for i, nest in ipairs(NESTS) do
    local half = nest[3]
    art.webs[i] = Pixels.image(half * 2 + 1, half * 2 + 1, function(c)
      TreeWebs.round(c, half, half, half, 13, 6)
    end)
  end
  art.spider = Pixels.image(14, 12, function(c)
    c:stamp(SPINARAK, { k = { 24, 49, 41 }, G = { 181, 231, 107 }, g = { 107, 189, 82 }, y = { 247, 214, 74 },
      w = { 255, 255, 255 }, r = { 222, 74, 90 } }, 0, 0)
  end)
end

-- Where the one of a web is at its step number `n`, from the middle.
local function spot(i, n)
  local half = NESTS[i][3]
  return (Pixels.chance(i, n, 41) - 0.5) * half, (Pixels.chance(n, i, 42) - 0.5) * half
end

-- It stays, goes a little, and stays again.
local function drawSpider(i, left, top, time)
  local turn = time / 3 + i * 0.7
  local share = math.min(1, turn % 1 * 3)
  local x1, y1 = spot(i, math.floor(turn))
  local x2, y2 = spot(i, math.floor(turn) + 1)
  love.graphics.draw(art.spider, math.floor(left + x1 + (x2 - x1) * share) - 7,
    math.floor(top + y1 + (y2 - y1) * share) - 6)
end

function TreeLife.nests(view, time)
  if not art then load() end
  local g = love.graphics
  g.setLineStyle("rough")
  g.setLineWidth(1)
  for i, nest in ipairs(NESTS) do
    local left, top = view:seen(1, nest[1], nest[2])
    g.setColor(0.9, 0.96, 1, 0.75)
    -- Its threads are tied to the leaves around.
    for spoke = 0, 5 do
      local angle = spoke / 6 * 6.283 + i
      local cos, sin = math.cos(angle), math.sin(angle)
      g.line(left + cos * nest[3], top + sin * nest[3], left + cos * (nest[3] + 26), top + sin * (nest[3] + 26))
    end
    g.draw(art.webs[i], left - nest[3], top - nest[3])
    g.setColor(1, 1, 1, 1)
    drawSpider(i, left, top, time)
  end
end

return TreeLife
