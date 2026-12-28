-- How KURT's BALLS look: the POKé BALL of the player's own game, in the bag
-- and in a battle, with another colour and what src/KurtBallArt.lua draws on
-- it.  In a battle each opens with the light of one of the engine's.
local folder = (...):gsub("[^.]+$", "")
local Art = require(folder .. "KurtBallArt")
local ItemPicture = require(folder .. "ItemPicture")
local KurtBalls = require(folder .. "KurtBalls")
local Pixels = require(folder .. "Pixels")

local KurtBallPainter = {}

local POKE_BALL = 4
local FIRST = 12 -- the engine's own pictures end before it
local BAG, THROWN, FRAMES = 24, 16, 3
-- The red half of each picture, from its main colour to its darkest.
local BAG_SHELL = { { 255, 148, 58 }, { 222, 90, 58 }, { 255, 214, 58 }, { 156, 74, 58 } }
-- And the light one, which only the GS BALL has of another colour.
local BAG_BASE = { { 222, 206, 247 }, { 165, 165, 197 } }
local THROWN_SHELL = { { 214, 41, 41 }, { 173, 0, 0 }, { 255, 156, 123 }, { 132, 0, 0 } }
-- Whose light each opens with, in the order of src/KurtBalls.lua.
local LIGHT = { 2, 7, 10, 8, 11, 9, 3 }

-- What `draw` leaves on a clear canvas.
local function pictureOf(width, height, draw)
  local g, canvas = love.graphics, love.graphics.newCanvas(width, height)
  g.push("all")
  g.reset()
  g.setCanvas(canvas)
  g.clear(0, 0, 0, 0)
  draw(g)
  g.pop()
  return canvas:newImageData()
end

local function near(a, b) return math.abs(a - b) < 4 end

-- The other colour of a pixel of the red half; nil for the rest.
local function recolored(red, green, blue, from, to)
  for i, color in ipairs(from) do
    if near(red, color[1]) and near(green, color[2]) and near(blue, color[3]) then return to[i] end
  end
end

-- `mark`: the art's `bag` or `thrown`.
local function dressed(data, shell, art, mark)
  data:mapPixel(function(_, _, r, g, b, a)
    local color = a > 0 and (recolored(r * 255, g * 255, b * 255, shell, art.shell)
      or art.base and recolored(r * 255, g * 255, b * 255, BAG_BASE, art.base))
    if not color then return r, g, b, a end
    return color[1] / 255, color[2] / 255, color[3] / 255, 1
  end)
  Pixels.new(data:getWidth(), data:getHeight(), function(x, y, rgb)
    data:setPixel(x, y, rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  end):stamp(mark.rows, art.colors, mark.x, mark.y)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

-- In the bag; `ball`: { id, number }.
function KurtBallPainter.wrapIcon(engine, ball)
  local draw = engine.BagChrome.drawItemIcon
  ItemPicture.wrapImage(engine, ball.number, function()
    local plain = pictureOf(BAG, BAG, function() draw(POKE_BALL, 0, 0) end)
    return dressed(plain, BAG_SHELL, Art[ball.id], Art[ball.id].bag)
  end)
end

-- The three frames of the one that is thrown, one over the other.
local function thrown(ballQuad, id)
  local plain = pictureOf(THROWN, THROWN * FRAMES, function(g)
    for frame = 0, FRAMES - 1 do
      local image, quad = ballQuad(0, frame)
      if image then g.draw(image, quad, 0, frame * THROWN) end
    end
  end)
  return dressed(plain, THROWN_SHELL, Art[id], Art[id].thrown)
end

local function wrapThrown(ui)
  local ballQuad, images, quads = ui.ballQuad, {}, {}
  for frame = 0, FRAMES - 1 do
    quads[frame] = love.graphics.newQuad(0, frame * THROWN, THROWN, THROWN, THROWN, THROWN * FRAMES)
  end
  function ui.ballQuad(picture, frame)
    local ball = KurtBalls.LIST[(tonumber(picture) or 0) - FIRST + 1]
    if not ball then return ballQuad(picture, frame) end
    images[picture] = images[picture] or thrown(ballQuad, ball.id)
    return images[picture], quads[math.max(0, math.min(FRAMES - 1, math.floor(tonumber(frame) or 0)))], picture
  end
end

-- An item is one of our pictures, but opens as one of the engine's.
local function wrapOpening(open)
  local pictures, light, idOf = {}, {}, open.ballIdForItem
  for i, ball in ipairs(KurtBalls.LIST) do pictures[ball.number], light[ball.number] = FIRST + i - 1, LIGHT[i] end
  local opening = false
  function open.ballIdForItem(item)
    local number = tonumber(item)
    if opening then return idOf(light[number] or item) end
    return pictures[number] or idOf(item)
  end
  for _, name in ipairs({ "start", "startParticles" }) do
    local run = open[name]
    open[name] = function(...)
      opening = true
      local id = run(...)
      opening = false
      return id
    end
  end
end

function KurtBallPainter.install(engine)
  for _, ball in ipairs(KurtBalls.LIST) do KurtBallPainter.wrapIcon(engine, ball) end
  wrapThrown(engine.BattleUi)
  wrapOpening(engine.BallOpen)
end

return KurtBallPainter
