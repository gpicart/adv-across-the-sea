-- The floor of the foundry under Olivine City's GYM: two channels of melted
-- steel, the moulds they fill, and belts where the ingots cool under a press.
local folder = (...):gsub("[^.]+$", "")
local DeepView = require(folder .. "DeepView")
local FoundryWall = require(folder .. "FoundryWall")
local Pixels = require(folder .. "Pixels")

local FoundryWorks = {}

local SIZE = 0.52 -- how large the floor is seen
FoundryWorks.SIZE = SIZE
FoundryWorks.ROOM = { x = 32, y = 96, w = 368, h = 250 } -- between its walls

local ROOM = FoundryWorks.ROOM
local WIDE, HIGH = math.ceil(ROOM.w * SIZE), math.ceil(ROOM.h * SIZE)
local INK = { 33, 33, 57 }
local GROUND = { { 74, 74, 107 }, { 90, 90, 123 }, { 107, 107, 140 }, { 132, 132, 165 } }
local BELT = { { 57, 57, 82 }, { 82, 82, 107 } }
local STEEL = { { 214, 222, 239 }, { 148, 156, 189 }, { 90, 99, 132 } }
local HOT = { { 255, 255, 214 }, { 255, 214, 99 }, { 255, 148, 49 }, { 222, 82, 41 }, { 148, 49, 57 } }
local AMBER = { 239, 181, 57 }

local CHANNELS = {} -- the middle of each, in pixels of the floor
for i, spout in ipairs(FoundryWall.SPOUTS) do CHANNELS[i] = math.floor((spout[1] - ROOM.x) * SIZE) end
local ENDS = 74 -- where the channels end, in the moulds
local BELTS = { y = ENDS + 4, h = 15 }

local function channel(c, x)
  c:box(INK, x - 7, 0, 15, ENDS)
  c:box(STEEL[2], x - 6, 0, 2, ENDS)
  c:box(STEEL[3], x + 5, 0, 2, ENDS)
  for y = 0, ENDS - 1 do
    for column = -4, 4 do
      local tone = math.abs(column) + Pixels.chance(column, y, 2) * 1.4
      c:dot(HOT[tone < 2 and 2 or tone < 4 and 3 or 4], x + column, y)
    end
  end
end

local function mould(c, x)
  c:box(INK, x - 13, ENDS - 4, 27, 27)
  c:box(STEEL[2], x - 12, ENDS - 3, 25, 25)
  c:box(STEEL[1], x - 12, ENDS - 3, 25, 2)
  c:box(STEEL[3], x - 12, ENDS + 18, 25, 4)
  c:box(INK, x - 8, ENDS + 1, 17, 15)
  c:box(HOT[3], x - 7, ENDS + 2, 15, 13)
  c:box(HOT[2], x - 6, ENDS + 3, 11, 9)
  c:box(HOT[1], x - 5, ENDS + 4, 6, 4)
end

local function ground()
  return Pixels.image(WIDE, HIGH, function(c)
    for y = 0, HIGH - 1 do
      for x = 0, WIDE - 1 do
        local isSeam = x % 26 == 0 or y % 26 == 0
        local tone = isSeam and GROUND[1] or (x % 26 == 1 or y % 26 == 1) and GROUND[4]
          or Pixels.tone({ GROUND[2], GROUND[3] }, 0.5 + 0.4 * math.sin(x / 19) * math.cos(y / 15), x, y, 0.7)
        c:dot(tone, x, y)
      end
    end
    for x = 0, WIDE - 1 do
      for line = 0, 2 do
        c:dot((x + line) % 8 < 4 and AMBER or INK, x, BELTS.y - 5 + line)
        c:dot((x + line) % 8 < 4 and AMBER or INK, x, BELTS.y + BELTS.h + 3 + line)
      end
    end
    for _, x in ipairs(CHANNELS) do channel(c, x) end
    c:box(BELT[1], 0, BELTS.y, CHANNELS[1], BELTS.h)
    c:box(BELT[1], CHANNELS[2], BELTS.y, WIDE - CHANNELS[2], BELTS.h)
    for _, x in ipairs(CHANNELS) do mould(c, x) end
  end)
end

local art

-- Lines of light that run down the channels.
local function drawFlow(left, top, time)
  local g = love.graphics
  for i, x in ipairs(CHANNELS) do
    for one = 0, 6 do
      local y = (one * 13 + time * 26 + i * 5) % ENDS
      local off = math.floor(Pixels.chance(one, i, 3) * 5) - 3
      g.setColor(1, 1, 0.8, 1)
      g.rectangle("fill", left + x + off, top + math.floor(y), 2, math.min(5, ENDS - math.floor(y)))
    end
  end
end

local GAP, SPEED = 20, 9 -- pixels between two ingots, and for each second
local REACH = 72 -- how far a belt goes

local function drawIngot(x, y, share)
  local g = love.graphics
  local tone = HOT[math.min(5, 1 + math.floor(share * 6))]
  if share > 0.8 then tone = STEEL[2] end
  g.setColor(INK[1] / 255, INK[2] / 255, INK[3] / 255, 1)
  g.rectangle("fill", x - 5, y - 4, 11, 9)
  g.setColor(tone[1] / 255, tone[2] / 255, tone[3] / 255, 1)
  g.rectangle("fill", x - 4, y - 3, 9, 7)
  g.setColor(1, 1, 1, 0.45)
  g.rectangle("fill", x - 4, y - 3, 9, 1)
  g.rectangle("fill", x - 4, y - 3, 1, 7)
end

-- The press comes down each time an ingot is under it, and sparks fly.
local function drawPress(x, y, share, side)
  local g = love.graphics
  local down = share < 0.15 and 1 or share < 0.4 and (0.4 - share) * 4 or 0
  local rise = math.floor((1 - down) * 7)
  g.setColor(0.13, 0.13, 0.22, 1)
  g.rectangle("fill", x - 9, y - 10 - rise, 19, 20)
  g.setColor(0.71, 0.75, 0.86, 1)
  g.rectangle("fill", x - 8, y - 9 - rise, 17, 18)
  g.setColor(0.93, 0.96, 1, 1)
  g.rectangle("fill", x - 8, y - 9 - rise, 17, 2)
  g.setColor(0.93, 0.7, 0.22, 1)
  g.rectangle("fill", x - 5, y - 4 - rise, 11, 8)
  if share > 0.3 then return end
  for i = 1, 9 do
    local angle = Pixels.chance(i, side, 7) * math.pi * 2
    local far = 8 + share * 70 * (0.5 + Pixels.chance(side, i, 8) * 0.5)
    g.setColor(1, 0.9, 0.5, 1 - share * 3)
    g.rectangle("fill", math.floor(x + math.cos(angle) * far), math.floor(y + math.sin(angle) * far * 0.7), 1, 1)
  end
end

local function drawBelts(left, top, time)
  local g, moved = love.graphics, time * SPEED
  local middle = top + BELTS.y + 7
  for side, x in ipairs(CHANNELS) do
    local way = side == 1 and -1 or 1
    g.setColor(BELT[2][1] / 255, BELT[2][2] / 255, BELT[2][3] / 255, 1)
    for far = moved % 5, REACH, 5 do
      g.rectangle("fill", left + x + way * math.floor(far + 13), top + BELTS.y, 1, BELTS.h)
    end
    for far = moved % GAP, REACH, GAP do drawIngot(left + x + way * math.floor(far + 12), middle, far / REACH) end
    drawPress(left + x + way * 34, middle, (moved - 22) % GAP / GAP, side)
  end
end

function FoundryWorks.draw(view, time)
  art = art or ground()
  local left, top = view:seen(SIZE, ROOM.x, ROOM.y)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(art, left, top)
  drawFlow(left, top, time)
  drawBelts(left, top, time)
end

local STREAM = 6 -- half its width at the spout

-- A slice of the two streams of steel, that run down.
function FoundryWorks.pour(view, size, time)
  local g, down = love.graphics, DeepView.depthOf(size)
  local wave = math.sin((down - time * 170) / 8) + math.sin((down - time * 170) / 21)
  local half = math.max(2, STREAM * size)
  for _, spout in ipairs(FoundryWall.SPOUTS) do
    local left, top = view:seen(size, spout[1], ROOM.y + 7)
    g.setColor(1, wave > 0.7 and 0.6 or 0.46, 0.16, 1)
    g.rectangle("fill", math.floor(left - half), top - 3, math.floor(half * 2), 6)
    g.setColor(1, wave > 0.3 and 1 or 0.82, wave > 0.3 and 0.82 or 0.36, 1)
    g.rectangle("fill", math.floor(left - half * 0.5), top - 2, math.max(1, math.floor(half)), 5)
  end
end

return FoundryWorks
