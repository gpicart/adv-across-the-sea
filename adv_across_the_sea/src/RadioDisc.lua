-- What is in the studio of the RADIO while there is only music: a record that
-- turns, and notes that go up.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")
local RadioPainter = require(folder .. "RadioPainter")
local TodayPainter = require(folder .. "TodayPainter")

local RadioDisc = {}
RadioDisc.__index = RadioDisc

local PLACE = { x = 33, y = 30, radius = 25, label = 10, hole = 1.5 }
local STEPS, SPEED = 16, 11 -- pictures of a turn, and how many a second
local VINYL = { edge = "0a0a12", groove = "20202e", body = "161622", glow = "4a4a62", soft = "303044" }
local BALL = { top = "e03838", under = "f4f4f4", line = "20202e" }
local CREAM = "f8eed2"

-- The light on the record stays where it is while the record turns.
local function vinyl(distance, angle)
  if distance > PLACE.radius - 1 then return VINYL.edge end
  local light = math.abs(math.cos(angle - math.pi / 4))
  if light > 0.97 then return VINYL.glow end
  if light > 0.9 then return VINYL.soft end
  return math.floor(distance) % 3 == 0 and VINYL.groove or VINYL.body
end

-- `along` and `across` turn with it.
local function ballLabel(distance, _, across)
  if distance > PLACE.label - 1 or math.abs(across) < 1.1 and distance > 3 then return BALL.line end
  if distance < 3 then return BALL.under end
  return across < 0 and BALL.top or BALL.under
end

local function paperLabel(hex)
  local light, dark = PadPainter.shaded(hex, 1.35, 20), PadPainter.shaded(hex, 0.7)
  return function(distance, along, across)
    if distance > PLACE.label - 1 then return dark end
    if math.abs(across) < 1 and along > 3 or math.abs(across + 3) < 0.8 and math.abs(along) < 5 then return CREAM end
    return across < 0 and light or hex
  end
end

local function paint(label, turn)
  local size = RadioPainter.STUDIO
  local on = PassPainter.new(size.width, size.height)
  local sin, cos = math.sin(turn), math.cos(turn)
  for y = -PLACE.radius, PLACE.radius do
    for x = -PLACE.radius, PLACE.radius do
      local distance = math.sqrt(x * x + y * y)
      if distance <= PLACE.radius + 0.3 then
        local hex = vinyl(distance, math.atan2(y, x))
        if distance < PLACE.hole then
          hex = VINYL.edge
        elseif distance <= PLACE.label then
          hex = label(distance, x * cos + y * sin, y * cos - x * sin)
        end
        on:rect(hex, PLACE.x + x, PLACE.y + y, 1, 1)
      end
    end
  end
  return on:image()
end

function RadioDisc.new() return setmetatable({ painted = {} }, RadioDisc) end

-- The record of a region after `time` seconds; BATTLE MUSIC's has a POKé BALL.
function RadioDisc:turned(region, isBattle, time)
  local key = isBattle and "battle" or region
  local pictures = self.painted[key] or {}
  self.painted[key] = pictures
  local step = math.floor(time * SPEED) % STEPS
  if not pictures[step] then
    local label = isBattle and ballLabel or paperLabel(TodayPainter.REGIONS[region].color)
    pictures[step] = paint(label, step * 2 * math.pi / STEPS)
  end
  return pictures[step]
end

local NOTES = { { x = 5, wait = 0, isPair = false }, { x = 55, wait = 1.1, isPair = true },
  { x = 12, wait = 2.1, isPair = true }, { x = 50, wait = 2.9, isPair = false } }
local RISE = { from = 46, high = 40, seconds = 3.6 }

local function drawNote(isPair, x, y, hex, box)
  box(hex, x, y + 6, 3, 2)
  box(hex, x + 2, y, 1, 7)
  if isPair then
    box(hex, x + 3, y, 4, 2)
    box(hex, x + 6, y + 1, 1, 5)
    box(hex, x + 4, y + 5, 3, 2)
  else
    box(hex, x + 3, y + 1, 1, 2)
    box(hex, x + 4, y + 2, 1, 2)
  end
end

-- `box(hex, x, y, width, height)` fills one.
function RadioDisc.drawNotes(left, top, time, box)
  for _, note in ipairs(NOTES) do
    local share = (time + note.wait) % RISE.seconds / RISE.seconds
    local x = left + note.x + math.floor(math.sin(share * 9 + note.wait) * 3 + 0.5)
    local y = top + math.floor(RISE.from - share * RISE.high)
    drawNote(note.isPair, x + 1, y + 1, "101a38", box)
    drawNote(note.isPair, x, y, "fff6d0", box)
  end
end

return RadioDisc
