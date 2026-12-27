-- Who swims under the ice of Mahogany Town's GYM, seen from above as shadows:
-- a DEWGONG, a LANTURN with its two lights, a MANTINE, MAGIKARP, and far
-- below a GYARADOS.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local LakeSwimmers = {}

-- `body`: half its width every `step` pixels from the head on, `sway` how far
-- it bends; `fins`: { which part, how long, how far back, how thick };
-- `tail`: half its width.  `size`: how large it is seen, by how deep it is.
local KINDS = {
  gyarados = { step = 5, sway = 13, wave = 0.42, speed = 26, size = 0.62, tail = 9,
    body = { 5, 8, 9, 8, 8, 9, 9, 9, 9, 9, 9, 9, 8, 8, 8, 8, 7, 7, 6, 6, 5, 5, 4, 3, 2 },
    fins = { { 2, 9, 7, 3 }, { 5, 6, 6, 2 }, { 9, 6, 6, 2 }, { 13, 6, 6, 2 }, { 17, 5, 5, 2 } } },
  dewgong = { step = 4, sway = 4, wave = 0.5, speed = 34, size = 0.86, tail = 8,
    body = { 4, 5, 5, 6, 8, 9, 9, 8, 7, 5, 4, 3, 2 }, fins = { { 5, 8, 9, 3 } } },
  lanturn = { step = 4, sway = 4, wave = 0.6, speed = 20, size = 0.76, tail = 7,
    body = { 6, 9, 11, 11, 10, 8, 5, 3, 3, 2 }, fins = { { 4, 6, 8, 4 } }, lamps = true },
  mantine = { step = 4, sway = 1, wave = 0.3, speed = 24, size = 0.8, wings = 30, tail = 0,
    body = { 4, 7, 9, 9, 8, 6, 4, 2, 1, 1, 1, 1 }, fins = {} },
  magikarp = { step = 3, sway = 2, wave = 0.9, speed = 30, size = 0.92, tail = 4, body = { 2, 4, 4, 3, 2, 1 },
    fins = { { 3, 3, 4, 2 } } },
}

-- { kind, seconds it waits before its first time, seconds between two }
local WHO = {
  { "gyarados", 2, 25 }, { "gyarados", 14, 26 }, { "dewgong", 0, 17 }, { "dewgong", 6, 18 }, { "dewgong", 11, 19 },
  { "lanturn", 4, 27 }, { "lanturn", 19, 28 }, { "mantine", 3, 23 }, { "mantine", 15, 24 },
}
for i = 0, 6 do WHO[#WHO + 1] = { "magikarp", 3 + (i % 3) * 0.8, 17, school = i } end

local MARGIN = 60 -- how far out of the lake they begin and end

-- Where one starts, and which way it goes, in its turn number `at`: the odd
-- ones along the lake, and the others across it.
local function course(lake, which, one, at)
  local seed = one.school and 50 or which
  local isBack, aside = Pixels.chance(seed, at, 3) < 0.5, Pixels.chance(at, seed, 4)
  local angle = (Pixels.chance(seed, at, 5) - 0.5) * 0.7
  local apart = one.school and (one.school * 13) % 34 - 17 or 0
  if seed % 2 == 0 then
    local x = lake.x + lake.w * (0.3 + aside * 0.4) + apart
    local y = isBack and lake.y + lake.h + MARGIN or lake.y - MARGIN
    return x, y, angle + (isBack and -0.5 or 0.5) * math.pi
  end
  local y = lake.y + 20 + aside * (lake.h - 40) + apart
  return isBack and lake.x + lake.w + MARGIN or lake.x - MARGIN, y, isBack and math.pi - angle or angle
end

-- The points of its back, from the head on, and the way it looks at each.
local function spine(kind, x, y, angle, gone, time)
  local out = {}
  local bend = math.sin(gone / 90) * 0.35
  for i = 0, #kind.body - 1 do
    local back = gone - i * kind.step
    local share = i / #kind.body
    local aside = math.sin(time * kind.speed * 0.13 - i * kind.wave) * kind.sway * (0.25 + share)
      + math.sin(back / 70) * 22
    out[i + 1] = { x + math.cos(angle) * back - math.sin(angle) * aside,
      y + math.sin(angle) * back + math.cos(angle) * aside }
  end
  out.angle = angle + bend * 0.3
  return out
end

local function heading(points, i)
  local a, b = points[math.max(1, i - 1)], points[math.min(#points, i + 1)]
  return math.atan2(a[2] - b[2], a[1] - b[1])
end

-- A fin at both sides of a part, that points back.
local function fins(put, points, part, long, back, thick)
  local point, way = points[part], heading(points, part)
  local cos, sin = math.cos(way), math.sin(way)
  for _, side in ipairs({ -1, 1 }) do
    put(point[1] + cos * thick, point[2] + sin * thick, point[1] - cos * thick, point[2] - sin * thick,
      point[1] - cos * back - sin * side * (long + 6), point[2] - sin * back + cos * side * (long + 6))
  end
end

local function wings(put, points, reach, time)
  local flap = 0.82 + 0.18 * math.sin(time * 2.2)
  local point, way = points[3], heading(points, 3)
  local cos, sin = math.cos(way), math.sin(way)
  for _, side in ipairs({ -1, 1 }) do
    put(point[1] + cos * 9, point[2] + sin * 9, point[1] - cos * 15, point[2] - sin * 15,
      point[1] - cos * 9 - sin * side * reach * flap, point[2] - sin * 9 + cos * side * reach * flap)
  end
end

local function tail(put, points, wide)
  local last, way = points[#points], heading(points, #points)
  local cos, sin = math.cos(way), math.sin(way)
  for _, side in ipairs({ -1, 1 }) do
    put(last[1] + cos * 3, last[2] + sin * 3, last[1] - cos * 3, last[2] - sin * 3,
      last[1] - cos * wide - sin * side * wide, last[2] - sin * wide + cos * side * wide)
  end
end

local function shape(view, kind, points, size, time)
  local g = love.graphics
  local function put(ax, ay, bx, by, cx, cy)
    local x1, y1 = view:seen(size, ax, ay)
    local x2, y2 = view:seen(size, bx, by)
    local x3, y3 = view:seen(size, cx, cy)
    g.polygon("fill", x1, y1, x2, y2, x3, y3)
  end
  for i, point in ipairs(points) do
    local x, y = view:seen(size, point[1], point[2])
    g.circle("fill", x, y, math.max(1, kind.body[i] * size))
  end
  for _, fin in ipairs(kind.fins) do fins(put, points, unpack(fin)) end
  if kind.wings then wings(put, points, kind.wings, time) end
  if kind.tail > 0 then tail(put, points, kind.tail) end
end

-- The two lights that a LANTURN carries before it.
local function lamps(view, points, size, time)
  local g, way = love.graphics, points.angle
  local cos, sin = math.cos(way), math.sin(way)
  local glow = 0.8 + 0.2 * math.sin(time * 2.7)
  for _, side in ipairs({ -1, 1 }) do
    local x, y = view:seen(size, points[1][1] + cos * 15 - sin * side * 7, points[1][2] + sin * 15 + cos * side * 7)
    g.setBlendMode("add")
    for i, half in ipairs({ 22, 14, 8 }) do
      g.setColor(0.16 * glow, 0.15 * glow, 0.05 * glow * i, 1)
      g.circle("fill", x, y, half)
    end
    g.setBlendMode("alpha")
    g.setColor(1, 0.95, 0.6, 1)
    g.rectangle("fill", x - 2, y - 1, 4, 3)
    g.rectangle("fill", x - 1, y - 2, 2, 5)
  end
end

-- Those deeper than others are first, and paler, for the water over them.
local ORDER = {}
for i, one in ipairs(WHO) do ORDER[i] = { which = i, one = one, kind = KINDS[one[1]] } end
table.sort(ORDER, function(a, b)
  if a.kind.size ~= b.kind.size then return a.kind.size < b.kind.size end
  return a.which < b.which
end)

-- `lake`: x, y, w and h.
function LakeSwimmers.draw(view, lake, time)
  local g = love.graphics
  for _, swimmer in ipairs(ORDER) do
    local one, kind = swimmer.one, swimmer.kind
    local turn = (time + one[2] + 8) / one[3]
    local x, y, angle = course(lake, swimmer.which, one, math.floor(turn))
    local gone = turn % 1 * one[3] * kind.speed
    local points = spine(kind, x, y, angle, gone, time)
    local deep = 1 - kind.size
    g.setColor(0.01 + deep * 0.06, 0.04 + deep * 0.17, 0.13 + deep * 0.36, 1)
    shape(view, kind, points, kind.size, time)
    if kind.lamps then lamps(view, points, kind.size, time) end
  end
end

return LakeSwimmers
