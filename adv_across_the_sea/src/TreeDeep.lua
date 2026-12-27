-- The forest under Azalea Town's GYM (src/TreeFloor.lua): the crowns of other
-- trees at several depths in the haze, the trunk of the giant one and its
-- branches, sunlight, and who lives there (src/TreeLife.lua).
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local TreeFloor = require(folder .. "TreeFloor")
local TreeLife = require(folder .. "TreeLife")

local TreeDeep = { MAP = "JO_AZALEA_GYM", FLOOR = TreeFloor.FLOOR }

local LAST = 0.36 -- how large the ground is seen
local ROOM = { w = 416, h = 304 }
local GROUND = { { 24, 66, 57 }, { 33, 82, 66 }, { 41, 99, 74 }, { 57, 115, 82 } }
local STREAM = { { 82, 165, 189 }, { 148, 214, 222 } }
local CROWNS = {
  { { 24, 74, 57 }, { 33, 99, 66 }, { 49, 132, 74 }, { 82, 165, 82 }, { 132, 206, 99 } },
  { { 33, 82, 49 }, { 57, 115, 57 }, { 90, 148, 66 }, { 132, 181, 74 }, { 181, 214, 99 } },
  { { 16, 66, 66 }, { 24, 90, 82 }, { 41, 115, 90 }, { 66, 148, 99 }, { 107, 181, 115 } },
}
local INK = { 16, 49, 49 }
local BARK = { { 148, 107, 82 }, { 115, 82, 66 }, { 90, 62, 57 } }

local TILE, KINDS, HALF = 128, 6, 44
local TAU = 2 * math.pi

-- The ground, with a stream; it has no seam.
local function ground()
  local image = Pixels.image(TILE, TILE, function(c)
    for y = 0, TILE - 1 do
      for x = 0, TILE - 1 do
        local u, v = x / TILE * TAU, y / TILE * TAU
        local value = 0.5 + 0.28 * math.sin(u * 3 + math.sin(v * 2) * 2) * math.sin(v * 3 + math.cos(u * 2) * 1.5)
          + (Pixels.chance(x, y, 3) - 0.5) * 0.3
        local off = math.abs((x - 64 - math.sin(v) * 22 - math.sin(v * 3) * 5 + TILE) % TILE - 64)
        local tone = off < 6 and STREAM[Pixels.chance(x, math.floor(y / 3), 5) < 0.2 and 2 or 1]
          or off < 7.5 and GROUND[1] or Pixels.tone(GROUND, value, x, y, 0.8)
        c:dot(tone, x, y)
      end
    end
  end)
  image:setWrap("repeat", "repeat")
  return image
end

-- The crown of a tree from above: a ring of boughs, others over them, and the
-- top in the light.
local function crown(kind)
  return Pixels.image(HALF * 2 + 1, HALF * 2 + 1, function(c)
    local tones = CROWNS[(kind - 1) % #CROWNS + 1]
    for level, ring in ipairs({ { 9, 0.66, 0.32 }, { 7, 0.4, 0.3 }, { 4, 0.16, 0.24 } }) do
      for i = 1, ring[1] do
        local angle = (i + Pixels.chance(i, kind, level) * 0.5) / ring[1] * TAU + level
        local far = HALF * ring[2]
        local x, y = HALF + math.cos(angle) * far - level, HALF + math.sin(angle) * far - level * 2
        c:balls(tones, { { x, y, HALF * (ring[3] - Pixels.chance(kind, i, level) * 0.06) } },
          { edge = level == 1 and INK or tones[1], leaves = 0.45, soft = 0.8 })
      end
    end
  end)
end

-- A slice of the giant trunk, with ridges of bark all around.
local function slice()
  local trunk = TreeFloor.TRUNK
  return Pixels.image(trunk.w * 2 + 1, trunk.h * 2 + 1, function(c)
    for y = -trunk.h, trunk.h do
      for x = -trunk.w, trunk.w do
        local out = (x / trunk.w) ^ 2 + (y / trunk.h) ^ 2
        if out <= 1 then
          local ridge = Pixels.rough((math.atan2(y, x) + 3.2) * 20, 5, 3)
          local shade = ridge > 0.25 and 0 or ridge > -0.3 and 1 or 2
          c:dot(BARK[math.min(3, 1 + shade + (x > trunk.w * 0.4 and 1 or 0))], x + trunk.w, y + trunk.h)
        end
      end
    end
  end)
end

-- Other trees by how large they are seen: how many, and how much haze there is
-- over them.
local LAYERS = { { 0.45, 26, 0.3 }, { 0.55, 20, 0.25 }, { 0.67, 13, 0.18 }, { 0.8, 9, 0.1 } }

local art

local function load()
  art = { ground = ground(), quad = love.graphics.newQuad(0, 0, 1, 1, TILE, TILE), crowns = {}, slice = slice(),
    trees = {} }
  for kind = 1, KINDS do art.crowns[kind] = crown(kind) end
  for i, layer in ipairs(LAYERS) do
    local trees = {}
    for tree = 1, layer[2] do
      local column = (tree - 1) % 5
      local row = math.floor((tree - 1) / 5)
      local x = (column + Pixels.chance(tree, i, 1)) / 5 * (ROOM.w + 260) - 130
      local y = (row + Pixels.chance(i, tree, 2)) / math.ceil(layer[2] / 5) * (ROOM.h + 220) - 110
      trees[tree] = { x = x, y = y, kind = (tree * 5 + i) % KINDS + 1, wide = 0.95 + Pixels.chance(tree, i, 4) * 0.5 }
    end
    table.sort(trees, function(a, b) return a.y < b.y end)
    art.trees[i] = trees
  end
end

local function drawGround(view)
  art.quad:setViewport(math.floor(view.x * LAST) % TILE, math.floor(view.y * LAST) % TILE, view.w, view.h)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(art.ground, art.quad, 0, 0)
end

local function haze(view, much)
  love.graphics.setColor(0.52, 0.78, 0.82, much)
  love.graphics.rectangle("fill", 0, 0, view.w, view.h)
end

local function drawTrees(view, i, time)
  local g, size = love.graphics, LAYERS[i][1]
  for n, tree in ipairs(art.trees[i]) do
    local sway = math.sin(time * 0.8 + n * 1.7 + i) * 1.6
    local x, y = view:seen(size, tree.x + sway, tree.y)
    local scale = tree.wide * (0.5 + size * 0.5)
    if x > -HALF * 2 and y > -HALF * 2 and x < view.w + HALF * 2 and y < view.h + HALF * 2 then
      g.setColor(0.04, 0.14, 0.14, 0.4)
      g.circle("fill", x + 7, y + 10, HALF * scale * 0.9)
      g.setColor(1, 1, 1, 1)
      g.draw(art.crowns[tree.kind], x, y, 0, scale, scale, HALF, HALF)
    end
  end
end

-- The trunk between two sizes, a slice for every line or two.
local function drawTrunk(view, from, to)
  local g, trunk = love.graphics, TreeFloor.TRUNK
  local steps = math.ceil((to - from) * 110)
  for i = 0, steps do
    local size = from + (to - from) * i / steps
    local x, y = view:seen(size, trunk.x, trunk.y + 6)
    local wide = size * (0.86 + (1 - size) * 0.35)
    local light = 0.35 + 0.6 * ((size - LAST) / (1 - LAST)) ^ 1.3
    g.setColor(light, light * 1.02, light * 1.05, 1)
    g.draw(art.slice, x, y, 0, wide, wide, trunk.w, trunk.h)
  end
end

-- What holds the planks: from the trunk to under each corner, and the size at
-- which it leaves the trunk.
local BOUGHS = { { 150, 78 }, { 266, 78 }, { 146, 196 }, { 270, 196 }, { 208, 200 }, { 130, 152 }, { 286, 140 } }

local function drawBoughs(view)
  local g, trunk = love.graphics, TreeFloor.TRUNK
  for i, bough in ipairs(BOUGHS) do
    local low, high = 0.74 + i % 3 * 0.03, i > 5 and 0.9 or 0.97
    for step = 0, 26 do
      local share = step / 26
      local size = low + (high - low) * share
      local bend = math.sin(share * math.pi) * (i % 2 == 0 and 7 or -7)
      local x, y = view:seen(size, trunk.x + (bough[1] - trunk.x) * share + bend,
        trunk.y + (bough[2] - trunk.y) * share)
      local half = (11 - share * 5) * size
      local light = 0.62 + share * 0.28
      g.setColor(0.36 * light, 0.24 * light, 0.22 * light, 1)
      g.circle("fill", x + 1, y + 2, half)
      g.setColor(0.56 * light, 0.4 * light, 0.3 * light, 1)
      g.circle("fill", x - 1, y - 1, half * 0.72)
    end
  end
end

local RAYS = 6

local function drawRays(view, time, much)
  local g = love.graphics
  g.setBlendMode("add")
  for i = 1, RAYS do
    local x = (i - 0.4) / RAYS * (ROOM.w + 120) + math.sin(time * 0.2 + i * 2) * 16
    local light = much * (0.7 + 0.3 * math.sin(time * 0.5 + i * 1.9))
    local x1, y1 = view:seen(1, x, -20)
    local x2, y2 = view:seen(0.7, x - 190, ROOM.h + 60)
    local wide = 14 + i % 3 * 9
    g.setColor(light, light * 0.95, light * 0.55, 1)
    g.polygon("fill", x1, y1, x1 + wide, y1, x2 + wide * 1.8, y2, x2, y2)
  end
  g.setBlendMode("alpha")
end

-- A web catches the light all over, so that one sees where it can be walked.
local function drawWebs(view, time)
  local g = love.graphics
  for i, web in ipairs(TreeFloor.WEBS) do
    local left, top = view:seen(1, web[1], web[2])
    g.setColor(0.92, 0.97, 1, 0.26 + 0.04 * math.sin(time * 1.5 + i))
    g.rectangle("fill", left, top, web[3], web[4])
  end
end

function TreeDeep.draw(view)
  if not art then load() end
  local time = love.timer.getTime()
  drawGround(view)
  haze(view, 0.2)
  local before = LAST
  for i, layer in ipairs(LAYERS) do
    drawTrunk(view, before, layer[1])
    drawTrees(view, i, time)
    haze(view, layer[3])
    before = layer[1]
    if i == 2 then TreeLife.birds(view, 0.6, time) end
  end
  drawTrunk(view, before, 0.99)
  drawBoughs(view)
  TreeLife.leaves(view, time, 0, 1)
  drawRays(view, time, 0.13)
  TreeLife.nests(view, time)
  drawWebs(view, time)
  view:blacken()
end

local DROPS = 5 -- of dew, on each web

local function drawDew(view, time)
  local g = love.graphics
  for i, web in ipairs(TreeFloor.WEBS) do
    for drop = 1, DROPS do
      local light = math.sin(time * 1.6 + drop * 2.1 + i)
      if light > 0.35 then
        local x, y = view:seen(1, web[1] + Pixels.chance(i, drop, 51) * web[3],
          web[2] + Pixels.chance(drop, i, 52) * web[4])
        g.setColor(1, 1, 1, light)
        g.rectangle("fill", x, y, 1, 1)
        if light > 0.8 then
          g.rectangle("fill", x - 1, y, 3, 1)
          g.rectangle("fill", x, y - 1, 1, 3)
        end
      end
    end
  end
end

-- Dew that shines on the webs, and what flies over the walks.
function TreeDeep.over(view)
  local g, time = love.graphics, love.timer.getTime()
  local left, top = view:seen(1, 0, 0)
  g.setScissor(left, top, view.floor.wide, view.floor.high)
  drawDew(view, time)
  TreeLife.leaves(view, time, 1, 2)
  TreeLife.butterflies(view, time)
  drawRays(view, time, 0.045)
  g.setScissor()
end

return TreeDeep
