-- What moves in Goldenrod City's GYM: the light on the glass, the sun that
-- comes in, petals, butterflies, and water for the flowers.
local folder = (...):gsub("[^.]+$", "")
local GreenhouseFloor = require(folder .. "GreenhouseFloor")
local GreenhouseWall = require(folder .. "GreenhouseWall")
local Pixels = require(folder .. "Pixels")

local GreenhouseAir = {}

local WIDE, HIGH = GreenhouseFloor.FLOOR.wide, GreenhouseFloor.FLOOR.high
local END, SIDE = GreenhouseWall.HIGH, GreenhouseWall.SIDE

-- A slanted band of light on a pane.
local function band(x, y, wide, high, light)
  local g = love.graphics
  g.setColor(1, 1, 1, light)
  g.polygon("fill", x, y, x + wide, y, x + wide - high * 0.5, y + high, x - high * 0.5, y + high)
end

function GreenhouseAir.glass(left, top, time)
  local g = love.graphics
  g.setColor(0.75, 0.93, 1, 0.13)
  g.rectangle("fill", left, top, WIDE, END)
  g.rectangle("fill", left, top + END, SIDE, HIGH - END)
  g.rectangle("fill", left + WIDE - SIDE, top + END, SIDE, HIGH - END)
  for i = 0, 7 do
    band(left + SIDE + 16 + i * 40, top, 7, END, 0.2)
    band(left + SIDE + 27 + i * 40, top, 3, END, 0.2)
  end
  -- One that goes along all of it now and then.
  local gone = time % 9 / 2.4
  if gone < 1 then band(left + gone * (WIDE + 60), top, 16, END, 0.35) end
end

local RAYS = 5

function GreenhouseAir.sun(left, top, time)
  local g = love.graphics
  g.setBlendMode("add")
  for i = 1, RAYS do
    local light = 0.055 + 0.025 * math.sin(time * 0.5 + i * 1.9)
    local x = left + (i - 1) * 128 + math.sin(time * 0.17 + i) * 12
    local wide = 22 + i % 3 * 12
    g.setColor(light, light * 0.93, light * 0.6, 1)
    g.polygon("fill", x, top, x + wide, top, x + wide + 170, top + HIGH, x + 130, top + HIGH)
  end
  g.setBlendMode("alpha")
end

local PETALS = 60
local PINKS = { { 1, 0.56, 0.72 }, { 1, 0.74, 0.84 }, { 0.95, 0.4, 0.6 } }

-- They come down as if in the wind, turn, lie a while on the floor and go.
function GreenhouseAir.petals(view, time)
  local g = love.graphics
  for i = 1, PETALS do
    local turn = time / (8 + i % 6) + i * 0.37
    local at, share = math.floor(turn), turn % 1
    local fall = math.min(1, share * 1.25)
    local x = Pixels.chance(i, at, 31) * (WIDE + 60) - 60 + fall * 60 + math.sin(fall * 14 + i) * 7
    local y = Pixels.chance(at, i, 32) * (HIGH - 20) + 20 - (1 - fall) * 90
    local left, top = view:seen(1, x, y)
    local tone = PINKS[i % 3 + 1]
    local isLow = fall == 1
    if not isLow then
      local far = math.floor((1 - fall) * 26)
      g.setColor(0.35, 0.2, 0.4, 0.22)
      g.rectangle("fill", left + far, top + far + 4, 3, 2)
    end
    local turned = not isLow and math.sin(time * 5 + i * 2) > 0
    g.setColor(tone[1], tone[2], tone[3], math.min(1, (1 - share) * 8))
    g.rectangle("fill", left, top, turned and 2 or 4, turned and 4 or 2)
    g.rectangle("fill", left + 1, top + 1, turned and 2 or 3, 2)
    g.setColor(1, 1, 1, math.min(0.8, (1 - share) * 8))
    g.rectangle("fill", left, top, 1, 1)
  end
end

local WINGS = { { { 255, 239, 132 }, { 255, 181, 66 } }, { { 173, 222, 255 }, { 99, 148, 247 } },
  { { 255, 255, 255 }, { 214, 198, 247 } }, { { 255, 189, 132 }, { 247, 107, 82 } } }
local OPEN = { ".##...##.", "#LL#.#LL#", "#LLLkLLL#", ".#dLkLd#.", ".#ddkdd#.", "..##.##.." }
local CLOSED = { "..#.#..", ".#L#L#.", ".#LkL#.", ".#dkd#.", "..#k#..", "......." }
local BODY = { 82, 57, 99 }
local FLUTTERS = 10

local butterfly

-- A picture with its wings open, and one with them half closed, by color.
local function load()
  butterfly = {}
  for i, tones in ipairs(WINGS) do
    local colors = { ["#"] = BODY, k = BODY, L = tones[1], d = tones[2] }
    butterfly[i] = { open = Pixels.image(9, 6, function(c) c:stamp(OPEN, colors, 0, 0) end),
      closed = Pixels.image(7, 6, function(c) c:stamp(CLOSED, colors, 0, 0) end) }
  end
end

function GreenhouseAir.butterflies(left, top, time)
  if not butterfly then load() end
  local g = love.graphics
  for i = 1, FLUTTERS do
    local x = SIDE + (i - 0.5) / FLUTTERS * (WIDE - SIDE * 2) + math.sin(time * 0.5 + i * 2) * 36
    local y = END + 20 + Pixels.chance(i, 2, 21) * (HIGH - END - 50) + math.cos(time * 0.43 + i * 3) * 26
      + math.sin(time * 3 + i) * 4
    local image = butterfly[i % #WINGS + 1][math.sin(time * 14 + i * 2) > 0 and "open" or "closed"]
    x, y = math.floor(left + x + math.sin(time * 1.7 + i) * 8), math.floor(top + y)
    g.setColor(0.35, 0.2, 0.4, 0.25)
    g.rectangle("fill", x - 2, y + 14, 5, 2)
    g.setColor(1, 1, 1, 1)
    g.draw(image, x - math.floor(image:getWidth() / 2), y - 3)
  end
end

-- Where water comes out, over the flowers: cells of the maze.
local TAPS = { { 9, 1 }, { 4, 2 }, { 15, 2 }, { 2, 7 }, { 15, 8 }, { 10, 13 }, { 5, 12 }, { 17, 7 } }
local DROPS, REACH, EVERY = 16, 22, 11

-- Each opens for a while, in its turn.
function GreenhouseAir.water(left, top, time)
  local g = love.graphics
  for i, tap in ipairs(TAPS) do
    local x = left + (GreenhouseFloor.LEFT + tap[1]) * 16 + 8
    local y = top + (GreenhouseFloor.TOP + tap[2]) * 16
    local since = (time + i * 4.1) % EVERY
    if since < 4 then
      local much = math.min(1, since * 2, (4 - since) * 2)
      for drop = 1, DROPS do
        local share = (time * 1.3 + drop / DROPS * 3) % 1
        local angle = drop / DROPS * math.pi * 2 + time * 0.8
        local dx, dy = math.cos(angle) * REACH * share, math.sin(angle) * REACH * share * 0.6
        g.setColor(0.8, 0.95, 1, much * (1.1 - share))
        g.rectangle("fill", math.floor(x + dx), math.floor(y + dy - math.sin(share * math.pi) * 12), 1, 2)
      end
    end
  end
end

return GreenhouseAir
