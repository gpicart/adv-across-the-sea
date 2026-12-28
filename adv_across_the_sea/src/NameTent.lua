-- The tent of the man of the names, in Goldenrod City: a round one, seen a bit
-- from above.  Every part of it is a ring around the same pole, so the cloth
-- turns away from the light on its right, and the eaves, the wall and the
-- ground line all bend alike.  Its way in is on the third of its five cells.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local INK, GRAY = Parts.INK, Parts.GRAY
local PURPLE = { { 74, 33, 107 }, { 99, 49, 132 }, { 140, 74, 181 }, { 181, 107, 214 }, { 222, 165, 239 } }
local GOLD = { { 156, 107, 41 }, { 214, 156, 41 }, { 247, 206, 74 }, { 255, 239, 148 } }
local CREAM = { { 132, 99, 90 }, { 173, 140, 82 }, { 222, 189, 115 }, { 247, 222, 156 }, { 255, 247, 206 } }
local DARK, DARKER, RUG = { 57, 41, 82 }, { 41, 24, 57 }, { 181, 49, 58 }
local WIDTH, HEIGHT, POLE = 80, 96, 39.5
local TILT = 0.3 -- how much of a ring's depth is seen
local SUN = -0.75 -- where the light comes from, as an angle around the pole

-- What `tone(x, y)` gives, with a line of ink around it.
local function shape(c, tone)
  for y = 0, HEIGHT - 1 do
    for x = 0, WIDTH - 1 do
      local rgb = tone(x, y)
      if rgb then
        local inner = tone(x - 1, y) and tone(x + 1, y) and tone(x, y - 1) and tone(x, y + 1)
        c:dot(inner and rgb or INK, x, y)
      end
    end
  end
end

-- The angle around the pole of a column on a ring, 0 in front; nil outside.
local function angle(x, radius)
  local side = (x - POLE) / radius
  if side > -1 and side < 1 then return math.asin(side) end
end

-- The line where a ring in front of the pole is seen on a column.
local function front(ring, turn) return ring.y + ring.radius * TILT * math.cos(turn) end

-- A ring of a roof, `down` from 0 at its top to 1 at its eaves: the cloth hangs
-- a little between the two.
local function ringOf(roof, down)
  return { y = roof.y + roof.h * down, radius = roof.top + (roof.foot - roof.top) * down ^ 1.3 }
end

-- How far down a roof a pixel is, and its angle; nil outside.
local function onRoof(roof, x, y)
  local low, high = 0, 1
  for _ = 1, 9 do
    local middle = (low + high) / 2
    local ring = ringOf(roof, middle)
    local turn = angle(x, ring.radius)
    if turn and front(ring, turn) >= y then high = middle else low = middle end
  end
  local ring = ringOf(roof, high)
  local turn = angle(x, ring.radius)
  if turn and math.abs(front(ring, turn) - y) < 1.5 then return high, turn end
end

local PANELS = 5 / math.pi -- five panels of cloth are seen on a roof

local function roofTone(roof)
  return function(x, y)
    local down, turn = onRoof(roof, x, y)
    if not down then return end
    local panel = (turn + math.pi / 2) * PANELS
    local across = panel % 1
    local light = 0.27 + 0.6 * math.max(0, math.cos(turn - SUN)) + 0.26 * (0.5 - across) - 0.1 * down
    if math.floor(panel) % 2 == 1 then light = light - 0.12 end
    return Pixels.tone(PURPLE, light, x, y, 0.15)
  end
end

-- The rounds of gold that hang from the eaves, narrower as they turn away.
local function trim(c, roof, rounds, long)
  local eaves = ringOf(roof, 1)
  shape(c, function(x, y)
    local turn = angle(x, eaves.radius + 0.5)
    if not turn then return end
    local at = (turn / math.pi + 0.5) * rounds % 1
    local top = front(eaves, turn) - 1
    local foot = top + 4 + long * math.sin(at * math.pi)
    if y < top or y > foot then return end
    local light = 0.25 + 0.75 * math.cos(turn - SUN) - 0.3 * (y - top) / (foot - top)
    return GOLD[math.max(1, math.min(4, math.ceil(light * 4)))]
  end)
end

local WALL = { radius = 32, y = 83, top = 48 }
local LOW = { y = 27, h = 21, top = 15, foot = 38.5 }
local HIGH = { y = 8, h = 16, top = 1.5, foot = 18 }

-- The cloth of the wall in folds, in the shade of the eaves at its top.
local function wall(c)
  local eaves = ringOf(LOW, 1)
  shape(c, function(x, y)
    local turn = angle(x, WALL.radius)
    if not turn or y < WALL.top then return end
    local foot = front(WALL, turn)
    if y > foot then return end
    local fold = (turn / math.pi + 0.5) * 11 % 1
    local light = 0.3 + 0.58 * math.max(0, math.cos(turn - SUN)) + 0.2 * (0.5 - fold)
    if y < front(eaves, turn) + 13 then light = light - 0.3 end
    return Pixels.tone(y > foot - 6 and PURPLE or CREAM, light, x, y, 0)
  end)
end

-- The shadow on the ground, to the right.
local function ground(c)
  for y = 70, HEIGHT - 1 do
    for x = 40, WIDTH - 1 do
      local across, along = (x - POLE - 5) / WALL.radius, (y - WALL.y - 2) / (WALL.radius * TILT + 1)
      if across * across + along * along < 1 then c:dot(GRAY, x, y) end
    end
  end
end

-- Half of the way in, `line` counted from its top: the curtains are tied low.
local function gap(line) return 3 + 7 * (line / 32) ^ 0.55 end

-- A curtain drawn to a side (-1 or 1), in three folds.
local function curtain(c, side)
  for line = 0, 32 do
    local from, wide = gap(line), line < 20 and 5 or line < 23 and 3 or 4
    for at = 0, wide do
      local tone = at == wide and INK or PURPLE[side < 0 and 5 - at % 3 or 4 - at % 3]
      if line >= 20 and line < 23 and at < wide then tone = GOLD[side < 0 and 4 or 3] end
      c:dot(tone, POLE + side * (from + at), 60 + line)
    end
  end
end

local function wayIn(c)
  for line = 0, 32 do
    local half = gap(line)
    for x = math.floor(POLE - half), math.ceil(POLE + half) do
      c:dot(line < 9 and DARKER or line > 27 and RUG or DARK, x, 60 + line)
    end
  end
  c:box(GOLD[2], 31, 88, 18, 1)
  curtain(c, -1)
  curtain(c, 1)
  c:light("light", 31, 68, 18, 24)
  c:door("open", 32, 76, 16, 16)
end

-- A lantern hanging from the eaves.
local function lantern(c, x, y)
  c:box(INK, x + 2, y - 4, 1, 4)
  c:box(INK, x, y, 5, 8)
  c:box(GOLD[3], x + 1, y + 1, 3, 6)
  c:box(GOLD[4], x + 1, y + 2, 2, 3)
  c:light("small", x + 1, y + 1, 3, 6)
end

local function star(c, x, y)
  c:box(GOLD[4], x, y - 1, 1, 3)
  c:box(GOLD[4], x - 1, y, 3, 1)
end

local function ball(c)
  shape(c, function(x, y)
    local away = (x - POLE) ^ 2 + (y - 4.5) ^ 2
    if away > 21 then return end
    local lit = (x - POLE + 1.5) ^ 2 + (y - 3) ^ 2
    return GOLD[lit < 2 and 4 or lit < 9 and 3 or 2]
  end)
end

return { draw = function()
  return Picture.draw(WIDTH, HEIGHT, function(c)
    ground(c)
    wall(c)
    wayIn(c)
    for _, x in ipairs({ 18, 57 }) do lantern(c, x, 68) end
    shape(c, roofTone(LOW))
    for _, at in ipairs({ { 14, 49 }, { 27, 44 }, { 40, 51 }, { 53, 44 } }) do star(c, at[1], at[2]) end
    trim(c, LOW, 9, 5)
    shape(c, roofTone(HIGH))
    trim(c, HIGH, 7, 2)
    ball(c)
  end)
end }
