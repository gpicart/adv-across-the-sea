-- How far down Violet City's GYM goes: the inside of its tower below the
-- walks (src/SkyGym.lua), drawn before the map, which has nothing there.  It
-- is a pile of slices, each smaller and slower than the one above it, so that
-- walls, posts and floors move against each other as one walks.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local SkyGym = require(folder .. "SkyGym")

local SkyShaft = { MAP = "JO_VIOLET_GYM" }

local EYE = 190 -- from the eye to the walks, in pixels of the map
local LAST = 0.27 -- how large the ground is seen
local SLICES = 120
local STOREY, STOREYS = 128, 4
local TILT = 30 -- how much lower the ground is seen than it would be
local ROOM = { x = 16, y = 48, w = 336, h = 352 } -- between its walls
local LEDGE = 15 -- the floor each storey has around

local INK = { 41, 33, 57 }
local RED = { { 239, 132, 82 }, { 222, 99, 57 }, { 189, 74, 49 }, { 132, 49, 49 } }
local LIME = { { 231, 231, 239 }, { 206, 206, 222 }, { 173, 173, 206 } }
local WOOD = { { 206, 148, 99 }, { 173, 115, 74 }, { 123, 82, 66 } }
local GLOW = { { 255, 247, 181 }, { 255, 206, 107 }, { 222, 140, 74 } }
local IRON = { { 107, 107, 132 }, { 74, 74, 99 }, { 49, 49, 74 } }

local BAY = 64 -- from one post of a wall to the next

-- The colour of a wall, `along` it and `down` a storey.
local function wallTone(along, down)
  local bay = along % BAY
  if down < 12 then return (down < 2 or down > 9) and INK or RED[down < 5 and 1 or 3] end
  if down > 100 then return down < 103 and INK or bay % 16 < 2 and INK or WOOD[down < 108 and 2 or 3] end
  if bay < 12 then return (bay < 2 or bay > 9) and INK or RED[bay < 5 and 2 or 3] end
  local across, line = bay - 22, down - 34
  if across >= 0 and across < 32 and line >= 0 and line < 46 then
    local isBar = across < 3 or across > 28 or line < 3 or line > 42 or across % 10 < 2 and line > 3
    return isBar and INK or GLOW[line < 18 and 1 or 2]
  end
  return LIME[down < 20 and 3 or down < 70 and 1 or 2]
end

-- The first storey's texture on its side, for the walls at the sides, and
-- standing, for the one at the back.
local function wallImages()
  local long = math.max(ROOM.w, ROOM.h)
  local flat = Pixels.image(long, STOREY, function(c)
    for y = 0, STOREY - 1 do for x = 0, long - 1 do c:dot(wallTone(x, y), x, y) end end
  end)
  local tall = Pixels.image(STOREY, long, function(c)
    for y = 0, STOREY - 1 do for x = 0, long - 1 do c:dot(wallTone(x, y), y, x) end end
  end)
  return flat, tall
end

local WIDEST = 14

-- Slices of a post by half their width: its body, and one all dark.
local function discs()
  local out = {}
  for half = 1, WIDEST do
    out[half] = Pixels.image(half * 2 + 1, half * 2 + 1, function(c)
      for y = -half, half do
        for x = -half, half do
          local share = (x + half) / (half * 2)
          local light = share < 0.15 and 0.85 or share < 0.4 and 1 or share < 0.7 and 0.82 or 0.62
          local tone = 255 * light
          if x * x + y * y <= (half + 0.3) ^ 2 then c:dot({ tone, tone, tone }, x + half, y + half) end
        end
      end
    end)
  end
  return out
end

-- What a lamp lights around it, and its flame.
local function lampAt(c, x, y)
  for line = -8, 8 do
    for i = -8, 8 do
      local far = math.sqrt(i * i + line * line)
      if far <= 8.3 and (far <= 5 or (i + line) % 2 == 0) then c:dot({ 206, 173, 132 }, x + i, y + line) end
    end
  end
  c:box(INK, x - 2, y - 2, 5, 5)
  c:box(GLOW[2], x - 1, y - 1, 3, 3)
  c:dot(GLOW[1], x, y)
end

-- The ground floor as large as it is seen, with the lift's place in it.
local function ground()
  local wide, high = math.ceil(ROOM.w * LAST), math.ceil(ROOM.h * LAST)
  return Pixels.image(wide, high, function(c)
    for y = 0, high - 1 do
      for x = 0, wide - 1 do
        local seam = y % 5 == 4 or (x + math.floor(y / 5) * 7) % 19 == 0
        c:dot(seam and { 140, 115, 107 } or { 173, 148, 123 }, x, y)
      end
    end
    for _, lamp in ipairs({ { 0.17, 0.2 }, { 0.83, 0.2 }, { 0.17, 0.6 }, { 0.83, 0.6 } }) do
      lampAt(c, math.floor(wide * lamp[1]), math.floor(high * lamp[2]))
    end
    local mx, my = math.floor(wide / 2), math.floor(high * 0.79)
    c:box({ 107, 57, 74 }, mx - 5, 10, 11, high - 20)
    c:box({ 173, 74, 82 }, mx - 4, 10, 9, high - 20)
    for line = -9, 9 do
      for i = -9, 9 do
        local far = math.sqrt(i * i + line * line * 1.4)
        if far <= 9 then
          c:dot(far > 8 and INK or far > 5 and { 239, 222, 173 } or far > 3 and { 214, 107, 74 } or { 255, 247, 214 },
            mx + i, my + line)
        end
      end
    end
  end)
end

local DAWN, DUSK = { 0.8, 0.82, 0.92 }, { 0.3, 0.33, 0.56 } -- what is left of each tone, first and last
local STEPS = 14
local LAMPLIT = { 0.7, 0.66, 0.74 } -- the ground, which has lamps

-- How much of each tone is seen of a slice, by its size.
local function shade(size)
  local far = math.floor((1 - size) / (1 - LAST) * STEPS) / STEPS
  local share = far ^ 0.8
  local out = {}
  for i = 1, 3 do out[i] = DAWN[i] + (DUSK[i] - DAWN[i]) * share end
  return unpack(out)
end

local art

local function load()
  local flat, tall = wallImages()
  art = { flat = flat, tall = tall, discs = discs(), ground = ground(),
    quad = love.graphics.newQuad(0, 0, 1, 1, flat:getDimensions()) }
end

local function round(value) return math.floor(value + 0.5) end

-- The slices from the ground up: how large each is, and how deep.
local slices = {}
for i = 0, SLICES do
  local size = LAST + (0.995 - LAST) * i / SLICES
  slices[i + 1] = { size = size, deep = EYE * (1 / size - 1) }
end
local DEEPEST = slices[1].deep

-- Where a point of the map is seen in a slice.
local function seen(view, size, x, y)
  return round(view.w / 2 + (x - view.x) * size), round(view.h / 2 + (y - view.y) * size + TILT * (1 - size))
end

local function tint(r, g, b, tone)
  love.graphics.setColor(r * tone[1] / 255, g * tone[2] / 255, b * tone[3] / 255, 1)
end

local THICK = 3 -- lines of a wall in each slice, so that no gap is seen

local function drawWalls(view, slice, down)
  local g, size, quad = love.graphics, slice.size, art.quad
  local left, top = seen(view, size, ROOM.x, ROOM.y)
  local right, bottom = seen(view, size, ROOM.x + ROOM.w, ROOM.y + ROOM.h)
  local line = math.floor(down % STOREY)
  g.setColor(shade(size))
  quad:setViewport(0, line, ROOM.w, 1)
  g.draw(art.flat, quad, left, top - THICK, 0, (right - left) / ROOM.w, THICK)
  g.draw(art.flat, quad, left, bottom, 0, (right - left) / ROOM.w, THICK)
  quad:setViewport(line, 0, 1, ROOM.h, art.tall:getDimensions())
  g.draw(art.tall, quad, left - THICK, top, 0, THICK, (bottom - top) / ROOM.h)
  g.draw(art.tall, quad, right, top, 0, THICK, (bottom - top) / ROOM.h)
  quad:setViewport(0, 0, 1, 1, art.flat:getDimensions())
end

-- The floor around the walls of a storey: its boards, and a dark line.
local function drawLedge(view, slice, isTop)
  local g, size = love.graphics, slice.size
  local r, gr, b = shade(size)
  local left, top = seen(view, size, ROOM.x, ROOM.y)
  local right, bottom = seen(view, size, ROOM.x + ROOM.w, ROOM.y + ROOM.h)
  local deep = round(LEDGE * size)
  local function ring(tone, from, to)
    tint(r, gr, b, tone)
    g.rectangle("fill", left + from, top + from, right - left - from * 2, to - from)
    g.rectangle("fill", left + from, bottom - to, right - left - from * 2, to - from)
    g.rectangle("fill", left + from, top + from, to - from, bottom - top - from * 2)
    g.rectangle("fill", right - to, top + from, to - from, bottom - top - from * 2)
  end
  ring(isTop and WOOD[2] or WOOD[3], 0, deep)
  if isTop then ring(WOOD[1], deep - 3, deep - 1) end
  ring(INK, deep - 1, deep)
end

local ACROSS = { 120, 264 } -- beams from wall to wall
local ALONG = { 120, 248 }

local function drawBeams(view, slice, isTop)
  local g, size = love.graphics, slice.size
  local r, gr, b = shade(size)
  local half = math.max(1, round(5 * size))
  local left, top = seen(view, size, ROOM.x, ROOM.y)
  local right, bottom = seen(view, size, ROOM.x + ROOM.w, ROOM.y + ROOM.h)
  local function beam(tone, thick)
    tint(r, gr, b, tone)
    for _, y in ipairs(ACROSS) do
      local _, line = seen(view, size, 0, y)
      g.rectangle("fill", left, line - thick, right - left, thick * 2 + 1)
    end
    for _, x in ipairs(ALONG) do
      local column = seen(view, size, x, 0)
      g.rectangle("fill", column - thick, top, thick * 2 + 1, bottom - top)
    end
  end
  beam(INK, half)
  beam(isTop and RED[2] or RED[4], half - 1)
end

-- What holds the walks up: { x, y, half its width }.
local POSTS = {}
for _, spot in ipairs(SkyGym.POSTS) do POSTS[#POSTS + 1] = { spot[1], spot[2], 11 } end
for _, spot in ipairs({ { 24, 60 }, { 344, 60 }, { 125, 60 }, { 243, 60 } }) do
  POSTS[#POSTS + 1] = { spot[1], spot[2], 10 }
end
for _, spot in ipairs({ { 120, 120 }, { 248, 120 }, { 136, 216 }, { 232, 216 }, { 152, 344 }, { 216, 344 } }) do
  POSTS[#POSTS + 1] = { spot[1], spot[2], 6 }
end

local BAND = 30 -- of iron, at the foot of each storey of a post

local function drawPost(view, post, isEdge)
  for _, slice in ipairs(slices) do
    local size = slice.size
    local half = math.max(1, round(post[3] * size))
    local x, y = seen(view, size, post[1], post[2])
    local r, g, b = shade(size)
    local up = (DEEPEST - slice.deep) % STOREY
    if isEdge then
      tint(r, g, b, INK)
      half = half + 1
    else
      tint(r, g, b, up < BAND and (up > BAND - 5 and IRON[1] or IRON[2]) or RED[1])
    end
    love.graphics.draw(art.discs[half], x - half, y - half)
  end
end

-- Nothing is seen past the map's own edges.
local function drawAround(view)
  local left, top = seen(view, 1, 0, 0)
  local right, bottom = seen(view, 1, #SkyGym.ROWS[1] * 16, #SkyGym.ROWS * 16)
  love.graphics.setColor(0, 0, 0, 1)
  love.graphics.rectangle("fill", 0, 0, view.w, top)
  love.graphics.rectangle("fill", 0, bottom, view.w, math.max(0, view.h - bottom))
  love.graphics.rectangle("fill", 0, 0, left, view.h)
  love.graphics.rectangle("fill", right, 0, math.max(0, view.w - right), view.h)
end

-- `view`: w and h of the screen, x and y the point of the map in its middle.
function SkyShaft.draw(view)
  if not art then load() end
  local g = love.graphics
  g.push("all")
  g.setColor(0, 0, 0, 1)
  g.rectangle("fill", 0, 0, view.w, view.h)
  g.setColor(LAMPLIT)
  g.draw(art.ground, seen(view, LAST, ROOM.x, ROOM.y))
  for i, slice in ipairs(slices) do
    local up = DEEPEST - slice.deep
    drawWalls(view, slice, STOREY - 1 - up % STOREY)
    local floor = up % STOREY
    if up > STOREY / 2 and up < STOREY * STOREYS and floor < 8 then
      local isTop = floor + (slice.deep - (slices[i + 1] or slice).deep) >= 8
      drawBeams(view, slice, isTop)
      drawLedge(view, slice, isTop)
    end
  end
  for _, post in ipairs(POSTS) do
    drawPost(view, post, true)
    drawPost(view, post, false)
  end
  drawAround(view)
  g.pop()
end

local opened = setmetatable({}, { __mode = "k" })

-- Makes see-through the pixels of the map's blocks that have nothing.
local function open(tiles)
  if not tiles or not tiles.imageData or opened[tiles] then return end
  opened[tiles] = true
  tiles.imageData:mapPixel(function(_, _, r, g, b, a)
    if r == 0 and g == 0 and b > 0 and b < 0.05 then return 0, 0, 0, 0 end
    return r, g, b, a
  end)
  tiles.image:replacePixels(tiles.imageData)
end

-- Runs `drawMap`, with the black the engine puts behind a map changed for
-- what `behind` draws.
local function overShaft(behind, drawMap)
  local fill = love.graphics.rectangle
  love.graphics.rectangle = function()
    love.graphics.rectangle = fill
    behind()
  end
  local isDone, problem = pcall(drawMap)
  love.graphics.rectangle = fill
  if not isDone then error(problem, 0) end
end

-- `engine`: FieldView, Map, Player and Tiles; `pair` is the name of the map's
-- blocks.
function SkyShaft.install(engine, pair)
  local field, view = engine.FieldView.draw, engine.FieldView
  local function look(w, h)
    local player = engine.Player
    return { w = w, h = h,
      x = math.floor(player.px + 8 - w / 2) + (view.cameraPanX or 0) + w / 2,
      y = math.floor(player.py + 8 - h / 2) + (view.cameraPanY or 0) + h / 2 }
  end
  function view.draw(game, w, h, opts)
    local isGround = not (opts and (opts.prepareOnly or opts.actorsOnly))
    if not (isGround and w and engine.Map.current == SkyShaft.MAP) then return field(game, w, h, opts) end
    open(engine.Tiles.get(pair))
    overShaft(function() SkyShaft.draw(look(w, h)) end, function() field(game, w, h, opts) end)
  end
end

return SkyShaft
