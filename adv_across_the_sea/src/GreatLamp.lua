-- The lamp at the top of Olivine City's lighthouse: a lens in rings that
-- turns around the light of AMPHY, between posts of brass, on a round foot.
-- Until AMPHY is well it is dark, and so is the floor around it (`gates` in
-- src/PlaceLighthouse.lua).
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local RoundTower = require(folder .. "RoundTower")
local LighthouseWalls = require(folder .. "LighthouseWalls")
local T = require(folder .. "LighthouseTones")
local TowerFloor = require(folder .. "TowerFloor")

local GreatLamp = { FRAMES = 8, HIGH = 4 }

local WIDTH, HEIGHT, POLE, TILT, MIDDLE = 48, 64, 23.5, 0.3, 27
local SHADE = { y = 6, wide = 10, high = 9 } -- the cells of the floor that it lights
local INK = T.INK
local LIT = { { 255, 255, 239 }, { 255, 247, 181 }, { 255, 222, 107 }, { 239, 173, 66 }, { 206, 128, 58 } }
local OUT = { { 206, 222, 240 }, { 160, 182, 214 }, { 118, 142, 184 }, { 88, 106, 152 }, { 66, 76, 120 } }
local BRASS = { T.GOLD[1], T.GOLD[2], T.GOLD[3], { 132, 92, 66 } }

local function same(radius) return function() return radius end end
local FOOT = { top = 52, foot = 57, edge = true, radiusAt = same(22) }
local BASE = { top = 43, foot = 52, edge = true, radiusAt = same(18) }
local LENS = { top = 11, foot = 42 }
local CROWN = { top = 8, foot = 12, edge = true, radiusAt = same(17) }
local CAP = { top = 1, foot = 8, edge = true }

-- As a barrel: wider in the middle.
function LENS.radiusAt(line)
  local off = (line - MIDDLE) / 17
  return 16.5 - 4 * off * off
end
function CAP.radiusAt(line) return 5 + math.max(0, math.min(1, (line - 1) / 7)) ^ 0.5 * 10 end

local function wrapped(turn) return (turn + math.pi) % (2 * math.pi) - math.pi end

-- Four bull's eyes go around; between two pictures the next takes the place
-- of the last.
local function lensTone(frame, tones)
  return function(turn, line, x, y)
    local step = math.pi / 2
    local at = wrapped(turn - frame / GreatLamp.FRAMES * step) % step - step / 2
    local far = math.sqrt((at * 15) ^ 2 + (line - MIDDLE) ^ 2)
    if math.abs(at) > step / 2 - 0.05 then return BRASS[3] end
    if far < 3 then return tones[1] end
    local ring = math.floor(far) % 4 == 3 and 0.2 or 0
    local edge = 1 - math.cos(turn) * 0.9
    return RoundTower.tone(tones, 1 - far * 0.028 - ring - edge * 0.45, x, y, 0.4)
  end
end

local function metal(tones, more)
  return function(turn, _, x, y) return RoundTower.tone(tones, RoundTower.light(turn) + (more or 0), x, y) end
end

local function shadow(c)
  for y = 50, HEIGHT - 1 do
    for x = 4, WIDTH - 1 do
      local across, down = (x - POLE - 3) / 22, (y - 57) / 7
      if across * across + down * down < 1 then c:dot(Picture.SHADOW, x, y) end
    end
  end
end

local function draw(frame, tones)
  return Picture.draw(WIDTH, HEIGHT, function(c)
    local round = RoundTower.new(c, POLE, TILT, INK)
    if tones == OUT then shadow(c) end -- what moves has none (src/RoomPainter.lua)
    round:part(FOOT, metal(T.LIME))
    round:disc(FOOT.top, 22, function(x) return T.LIME[x > POLE + 8 and 3 or 2] end)
    round:part(BASE, function(turn, line, x, y)
      if line < 45 or line >= 50 then return RoundTower.tone(BRASS, RoundTower.light(turn), x, y) end
      return RoundTower.tone(T.BLUE, RoundTower.light(turn), x, y)
    end)
    round:part(LENS, lensTone(frame, tones))
    round:part(CROWN, metal(BRASS))
    round:part(CAP, metal(T.BLUE, 0.1))
    c:box(INK, 21, 0, 5, 3)
    c:box(BRASS[1], 22, 0, 3, 2)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function GreatLamp.add(pieces)
  local solid = { "...", "...", "###", "###" }
  pieces.greatLamp = { draw = function(frame) return draw(frame or 0, LIT) end, high = GreatLamp.HIGH, solid = solid,
    frames = GreatLamp.FRAMES }
  local shade = {}
  for i = 1, SHADE.high do shade[i] = ("."):rep(SHADE.wide) end
  pieces.lampsShade = { draw = function()
    return LighthouseWalls.unlit(TowerFloor.plan("lighthouse6"), SHADE.y, SHADE.wide, SHADE.high)
  end, high = SHADE.high, flat = true, solid = shade }
  pieces.darkLamp = { draw = function() return draw(0, OUT) end, high = GreatLamp.HIGH, solid = solid }
  return pieces
end

return GreatLamp
