-- Roofs seen as FireRed's are: from above, as long towards the back as the
-- house is deep, and as wide there as in front.  Their middle is level and
-- their two sides fall; one without a middle is a gable whose ridge comes
-- towards us.  The light comes from the left.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Pixels = require(folder .. "Pixels")

local DeepRoof = {}

local INK, GRAY = Parts.INK, Parts.GRAY

local function toneAt(tones, at) return tones[math.max(1, math.min(#tones, at))] end

-- The tones of a roof with one more between the two lightest, for its left side.
function DeepRoof.tones(tones)
  local between, out = {}, { tones[1] }
  for i = 1, 3 do between[i] = math.floor(tones[1][i] * 0.45 + tones[2][i] * 0.55 + 0.5) end
  out[2] = between
  for i = 2, #tones do out[i + 1] = tones[i] end
  return out
end

-- How far out on one of the sides a column is, from 0 at its fold to 1 at the
-- edge, and which side it is: -1, 0 or 1.
local function sideOf(roof, column)
  local side = (roof.w - roof.flat) / 2
  if column < side then return (side - column) / side, -1 end
  if column >= roof.w - side then return (column - (roof.w - side - 1)) / side, 1 end
  return 0, 0
end

-- How much lower than its middle a roof is at a column.
function DeepRoof.fall(roof, column)
  return math.floor(roof.high * sideOf(roof, column) ^ (roof.bend or 1) + 0.5)
end

-- Straw, in layers `LAYER` long: a stroke is lighter or darker than its
-- neighbours, and each layer ends over the shadow it throws.
local LAYER = 15
function DeepRoof.straw(across, along)
  local strand = math.floor(across / 2)
  local at = along % LAYER
  if at == LAYER - 1 then return 2 elseif at == LAYER - 2 and across % 5 < 3 then return 1 end
  if at == 0 then return -1 end
  local pick = Pixels.chance(strand, math.floor((along + strand * 5) / 8), 11)
  return pick > 0.8 and 1 or pick < 0.16 and -1 or 0
end

-- The edge towards us, `up` lines from its underside.
local function edgeTone(roof, tones, column, up, side)
  if up == 0 then return INK end
  if up == roof.thick then return toneAt(tones, 1 + math.max(0, side)) end
  if roof.straw then return toneAt(tones, #tones - (column % 3 == 0 and 0 or 1) + (up < 3 and 1 or 0)) end
  return up < 3 and tones[#tones] or toneAt(tones, #tones - 1)
end

local function coverTone(roof, tones, column, line)
  local share, side = sideOf(roof, column)
  if side == 0 then
    local across = column - math.floor(roof.w / 2)
    return toneAt(tones, roof.base + roof.skin(across, line))
  end
  local away = math.floor(share * (roof.w - roof.flat) / 2)
  if away == 0 then return toneAt(tones, side < 0 and 1 or roof.base + 2) end
  return toneAt(tones, roof.base + side + roof.skin(line, away))
end

-- `roof`: { x, y, w, flat, high, deep, thick, base, skin, bend, straw }: `flat`
-- the width of its middle, `high` how much lower its edges are, `deep` how long
-- it is seen, `thick` its edge towards us, `skin` one of src/RoofSkins.lua and
-- `base` the tone of its middle.
function DeepRoof.draw(c, tones, roof)
  for column = 0, roof.w - 1 do
    local _, side = sideOf(roof, column)
    local top = roof.y + DeepRoof.fall(roof, column)
    local border = column == 0 or column == roof.w - 1
    for line = 0, roof.deep - 1 do
      local up = roof.deep - 1 - line
      local tone = up <= roof.thick and edgeTone(roof, tones, column, up, side) or coverTone(roof, tones, column, line)
      if border or line == 0 then tone = side < 0 and up > roof.thick and GRAY or INK end
      c:dot(tone, roof.x + column, top + line)
    end
  end
end

-- What a roof darkens of the wall under it, from `left` to `right`: `deep`
-- lines, the first ones more.
function DeepRoof.shade(c, tones, roof, left, right, deep)
  for column = left, right do
    local foot = roof.y + roof.deep + DeepRoof.fall(roof, column - roof.x)
    c:box(tones[1], column, foot, 1, deep)
    c:box(tones[2], column, foot, 1, 2)
  end
end

return DeepRoof
