-- How far down Violet City's GYM goes: the inside of its tower below the
-- walks (src/SkyGym.lua), drawn before the map, which has nothing there.  It
-- is a pile of slices, each smaller and slower than the one above it, so that
-- walls, posts and floors move against each other as one walks.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local SkyFall = require(folder .. "SkyFall")
local SkyGym = require(folder .. "SkyGym")

local SkyShaft = { MAP = "JO_VIOLET_GYM" }

local EYE = 190 -- from the eye to the walks, in pixels of the map
local LAST = 0.27 -- how large the deepest slice is seen
local SLICES = 120
local STOREY, STOREYS = 128, 4
local TILT = 30 -- how much lower the deepest is seen than it would be
local ROOM = { x = 16, y = 48, w = 336, h = 352 } -- between its walls
local LEDGE = 15 -- the floor each storey has around

local INK = { 41, 33, 57 }
local RED = { { 239, 132, 82 }, { 222, 99, 57 }, { 189, 74, 49 }, { 132, 49, 49 } }
local LIME = { { 231, 231, 239 }, { 206, 206, 222 }, { 173, 173, 206 } }
local WOOD = { { 206, 148, 99 }, { 173, 115, 74 }, { 123, 82, 66 } }
local GLOW = { { 255, 247, 181 }, { 255, 206, 107 }, { 222, 140, 74 } }
local IRON = { { 107, 107, 132 }, { 74, 74, 99 }, { 49, 49, 74 } }

local BAY = 64 -- from one post of a wall to the next

-- The beam at the head of a storey, and a post.
local function beamTone(down) return (down < 2 or down > 9) and INK or RED[down < 5 and 1 or 3] end
local function postTone(bay) return (bay < 2 or bay > 9) and INK or RED[bay < 5 and 2 or 3] end

local function panelTone(bay, down)
  if down < 103 or bay % 16 < 2 then return INK end
  return WOOD[down < 108 and 2 or 3]
end

local function windowTone(across, line)
  local isFrame = across < 3 or across > 28 or line < 3 or line > 42
  if isFrame or across % 10 < 2 then return INK end
  return GLOW[line < 18 and 1 or 2]
end

-- The colour of a wall, `along` it and `down` a storey.
local function wallTone(along, down)
  local bay = along % BAY
  if down < 12 then return beamTone(down) end
  if down > 100 then return panelTone(bay, down) end
  if bay < 12 then return postTone(bay) end
  local across, line = bay - 22, down - 34
  if across >= 0 and across < 32 and line >= 0 and line < 46 then return windowTone(across, line) end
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

local DAWN = { 0.84, 0.84, 0.94 } -- what is left of each tone in the first slice
local NIGHT = { 1.25, 1.1, 0.8 } -- and how fast each goes out
local BLACK_AT = 0.74 -- how far down, of all the way, nothing is seen
local STEPS = 22

-- How much of each tone is seen of a slice, by its size: the light goes out
-- on the way down, the blue last, and there is no ground to see.
local function shade(size)
  local far = math.floor((1 - size) / (1 - LAST) * STEPS) / STEPS / BLACK_AT
  local light, out = math.max(0, 1 - far), {}
  for i = 1, 3 do out[i] = DAWN[i] * light ^ NIGHT[i] end
  return unpack(out)
end

local art

local function load()
  local flat, tall = wallImages()
  art = { flat = flat, tall = tall, discs = discs(),
    quad = love.graphics.newQuad(0, 0, 1, 1, flat:getDimensions()) }
end

local function round(value) return math.floor(value + 0.5) end

-- The slices from the deepest up: how large each is, and how deep.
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

-- From one slice to another.
local function drawPost(view, post, isEdge, from, to)
  for i = from, to do
    local slice = slices[i]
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

-- Those between two rows of beams, which hide what is below them.
local function drawPosts(view, from, to)
  for _, post in ipairs(POSTS) do
    drawPost(view, post, true, from, to)
    drawPost(view, post, false, from, to)
  end
end

local BEAM = 8 -- how thick the beams and the floors are

-- Whether a slice cuts the beams of a storey: "top" is where they end.
local function beamAt(i)
  local up = slices[i] and DEEPEST - slices[i].deep or 0
  if up < STOREY / 2 or up >= STOREY * STOREYS or up % STOREY >= BEAM then return nil end
  local above = slices[i + 1] or slices[i]
  return up % STOREY + slices[i].deep - above.deep >= BEAM and "top" or "side"
end

-- The first slice that is not all black.
local SEEN = 1
while shade(slices[SEEN].size) == 0 do SEEN = SEEN + 1 end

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

-- Who falls, over the slices that are deeper.
local function drawFaller(view)
  view.fall:draw(view.game, EYE / (EYE + view.fall:depth()),
    function(size, x, y) return seen(view, size, x, y) end, shade)
end

-- `view`: w and h of the screen, x and y the point of the map in its middle;
-- `fall` is src/SkyFall.lua's.
function SkyShaft.draw(view)
  if not art then load() end
  local g = love.graphics
  g.push("all")
  g.setColor(0, 0, 0, 1)
  g.rectangle("fill", 0, 0, view.w, view.h)
  local from, deep = SEEN, view.fall:depth()
  for i = SEEN, #slices do
    local beam = beamAt(i)
    if beam and not beamAt(i - 1) then
      drawPosts(view, from, i - 1)
      from = i
    end
    if deep and slices[i].deep <= deep then
      drawPosts(view, from, i - 1)
      drawFaller(view)
      from, deep = i, nil
    end
    drawWalls(view, slices[i], STOREY - 1 - (DEEPEST - slices[i].deep) % STOREY)
    if beam then
      drawBeams(view, slices[i], beam == "top")
      drawLedge(view, slices[i], beam == "top")
    end
  end
  drawPosts(view, from, #slices)
  if deep then drawFaller(view) end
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

-- `engine`: FieldView, Map, OwSprites, Player, Task and Tiles; `pair` is the
-- name of the map's blocks.
function SkyShaft.install(engine, pair)
  local field, view = engine.FieldView.draw, engine.FieldView
  local fall = SkyFall.new(engine, SkyShaft.MAP)
  local function look(game, w, h)
    local player = engine.Player
    return { game = game, fall = fall, w = w, h = h,
      x = math.floor(player.px + 8 - w / 2) + (view.cameraPanX or 0) + w / 2,
      y = math.floor(player.py + 8 - h / 2) + (view.cameraPanY or 0) + h / 2 }
  end
  function view.draw(game, w, h, opts)
    local isGround = not (opts and (opts.prepareOnly or opts.actorsOnly))
    if not (isGround and w and engine.Map.current == SkyShaft.MAP) then return field(game, w, h, opts) end
    open(engine.Tiles.get(pair))
    fall:look()
    overShaft(function() SkyShaft.draw(look(game, w, h)) end, function() field(game, w, h, opts) end)
  end
end

return SkyShaft
