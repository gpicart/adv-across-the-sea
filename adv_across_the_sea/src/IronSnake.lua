-- A STEELIX that goes around between the gears of Olivine City's GYM, seen
-- from above.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local IronSnake = {}

local TAU = 2 * math.pi
local SIZE = 0.8 -- how large it is seen
local PARTS, GAP = 15, 0.0165 -- how many, and how much of a turn between two
local TURN = 46 -- seconds
local TONES = { { 57, 66, 99 }, { 82, 90, 132 }, { 115, 123, 165 }, { 156, 165, 198 }, { 206, 214, 239 } }
local INK = { 33, 33, 57 }

-- Its way around the room, an eight that passes under the great gear.
local function wayAt(turn)
  local angle = turn * TAU
  return 216 + math.sin(angle) * 150, 208 + math.sin(angle * 2) * 92
end

-- A part of its body: a ball, which keeps its light when it turns.
local function part(half)
  return Pixels.image(half * 2 + 1, half * 2 + 1, function(c)
    c:balls(TONES, { { half, half, half } }, { edge = INK, soft = 0.25 })
  end)
end

local SPIKE = 7 -- how much of one is seen

-- The spikes at both sides of a part.
local function spikes(half)
  local reach = half + SPIKE
  return Pixels.image(reach * 2 + 1, reach * 2 + 1, function(c)
    for i = 0, SPIKE do
      local thick = 2 - math.floor(i / 3)
      for _, side in ipairs({ -1, 1 }) do
        c:box(INK, reach - thick - 1, reach + side * (half - 1 + i), thick * 2 + 3, 1)
        c:box(TONES[i < 3 and 3 or 5], reach - thick, reach + side * (half - 2 + i), thick * 2 + 1, 1)
      end
    end
  end)
end

-- Its head to the right: the wide jaw, the eyes, and the crest.
local HEAD = {
  "......#######...........",
  "....##MMMMMMM####.......",
  "..##MMLLLLLLMMMMM###....",
  ".#SMMLLLLLLLLLLMMMMM##..",
  "#SSMMLLL##rrLLLLLLLMMM#.",
  "#SSMMMMMMM##RrLLLLLLLMM#",
  "#SSSMMLLLLLMMMMMLLLLLMM#",
  "##SSMLWWWWWWLLLLLLWWLLM#",
  "#SSSMMLLLLLMMMMMLLLLLMM#",
  "#SSMMMMMMM##RrLLLLLLLMM#",
  "#SSMMMMM##rrLLLLLMMMMM#.",
  ".#SSMMMMMMMMMMMMMMMM##..",
  "..##SSSMMMMMMMMMM###....",
  "....##SSSSSSS####.......",
  "......#######...........",
}

local art

local function load()
  art = { parts = {}, spikes = {} }
  for i = 1, PARTS do
    local half = math.floor(10.5 - math.max(0, i - 5) * 0.6)
    art.parts[i] = part(half)
    if i % 3 == 2 then art.spikes[i] = spikes(half) end
  end
  art.head = Pixels.image(24, 15, function(c)
    c:stamp(HEAD, { ["#"] = INK, L = TONES[4], W = TONES[5], M = TONES[3], S = TONES[2], r = { 189, 41, 57 },
      R = { 255, 214, 214 } }, 0, 0)
  end)
end

local function place(view, turn)
  local x, y = view:seen(SIZE, wayAt(turn))
  local nextX, nextY = wayAt(turn + 0.004)
  local hereX, hereY = wayAt(turn)
  return x, y, math.atan2(nextY - hereY, nextX - hereX)
end

-- A picture by its middle, over its shadow.
local function put(image, x, y, angle, light)
  local g = love.graphics
  local half, tall = image:getWidth() / 2, image:getHeight() / 2
  g.setColor(0.05, 0.05, 0.14, 0.4)
  g.draw(image, x + 6, y + 9, angle, 1, 1, half, tall)
  g.setColor(light[1], light[2], light[3], 1)
  g.draw(image, x, y, angle, 1, 1, half, tall)
end

function IronSnake.draw(view, time, light)
  if not art then load() end
  local turn = time / TURN
  for i = PARTS, 1, -1 do
    local x, y, angle = place(view, turn - i * GAP - 0.004)
    if art.spikes[i] then put(art.spikes[i], x, y, angle, light) end
    put(art.parts[i], x, y, 0, light)
  end
  local x, y, angle = place(view, turn)
  put(art.head, x, y, angle, light)
end

return IronSnake
