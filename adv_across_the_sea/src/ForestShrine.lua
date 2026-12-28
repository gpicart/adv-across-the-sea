-- The shrine of ILEX FOREST: a small house of old wood on four legs, higher
-- than a person, under a deep red roof whose ridge comes towards us, with
-- moss on it and on its stones, and a rope of straw over its doors.
--
-- It is drawn in the middle of four cells; those at its sides are walked, and
-- there only the ends of its eaves and its shadow are seen.
local folder = (...):gsub("[^.]+$", "")
local DeepRoof = require(folder .. "DeepRoof")
local OldParts = require(folder .. "OldParts")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local ForestShrine = {}

local INK, WHITE = Parts.INK, Parts.WHITE
local STONE, TIMBER, GOLD = OldParts.STONE, OldParts.TIMBER, OldParts.GOLD
-- From the light to the shade.
local RED = { { 222, 115, 82 }, { 181, 66, 57 }, { 148, 49, 49 }, { 115, 33, 49 }, { 82, 24, 41 } }
local OLD = { { 214, 198, 173 }, { 173, 156, 140 }, { 123, 107, 107 } } -- wood that the rain has washed
local MOSS = { { 132, 181, 82 }, { 82, 132, 66 } }
local STRAW = { { 239, 222, 156 }, { 189, 156, 90 } }
local DARK = { 41, 33, 49 }
local SHADOW = { 57, 148, 115 } -- the grass in the shade

local WIDE, HIGH, MIDDLE = 64, 78, 32
local ROOF = { x = 11, y = 5, w = 42, flat = 0, high = 16, deep = 31, thick = 4, base = 3 }
local BODY = { x = 18, w = 28, top = 34, foot = 66 } -- its walls
local DOOR = { x = 24, w = 16, top = 47 }

-- Planks from the ridge down to the eaves, a few of them paler or darker.
local function planks(across, along)
  if across % 5 == 4 then return 1 end
  local odd = Pixels.chance(math.floor(across / 5), math.floor((along + across % 3) / 9), 7)
  return odd > 0.82 and 1 or odd < 0.12 and -1 or 0
end
ROOF.skin = planks

local function shadow(c)
  c:box(SHADOW, 15, 71, 36, 6)
  c:box(SHADOW, 46, 54, 9, 20)
  c:box(SHADOW, 17, 77, 32, 1)
end

-- The stones it stands on, each with its own light, and the step before it.
local function stones(c)
  for _, stone in ipairs({ { 17, 7 }, { 24, 16 }, { 40, 7 } }) do
    local x, w = stone[1], stone[2]
    local y = w > 7 and 71 or 70
    c:box(INK, x, y, w, 6)
    c:box(STONE[2], x + 1, y + 1, w - 2, 4)
    c:box(STONE[1], x + 1, y + 1, w - 2, 2)
  end
  for _, tuft in ipairs({ { 18, 73, 3 }, { 25, 74, 4 }, { 35, 75, 4 }, { 43, 74, 3 } }) do
    c:box(MOSS[1], tuft[1], tuft[2], tuft[3], 1)
    c:box(MOSS[2], tuft[1], tuft[2] + 1, tuft[3] - 1, 1)
  end
end

-- What is under its floor: the dark, and the legs in front.
local function legs(c)
  c:box(DARK, BODY.x + 3, BODY.foot, BODY.w - 6, 5)
  for _, x in ipairs({ BODY.x, BODY.x + BODY.w - 6 }) do
    c:box(INK, x, BODY.foot, 6, 6)
    c:box(OLD[2], x + 1, BODY.foot, 4, 5)
    c:box(OLD[1], x + 1, BODY.foot, 1, 5)
    c:box(OLD[3], x + 4, BODY.foot, 1, 5)
  end
end

local function post(c, x)
  c:box(INK, x, BODY.top, 6, BODY.foot - BODY.top)
  c:box(OLD[2], x + 1, BODY.top, 4, BODY.foot - BODY.top)
  c:box(OLD[1], x + 1, BODY.top, 2, BODY.foot - BODY.top)
end

-- The boards of the gable, its two posts and the beam its floor rests on.
local function walls(c)
  c:box(TIMBER[2], BODY.x, BODY.top, BODY.w, BODY.foot - BODY.top)
  for x = BODY.x + 7, BODY.x + BODY.w - 7, 4 do c:box(TIMBER[3], x, BODY.top, 1, 10) end
  post(c, BODY.x)
  post(c, BODY.x + BODY.w - 6)
  c:box(INK, BODY.x - 2, BODY.foot - 4, BODY.w + 4, 5)
  c:box(OLD[1], BODY.x - 1, BODY.foot - 3, BODY.w + 2, 1)
  c:box(OLD[2], BODY.x - 1, BODY.foot - 2, BODY.w + 2, 2)
end

-- A door of two leaves, shut, with bars above and a board below.
local function leaf(c, x)
  c:box(TIMBER[1], x, DOOR.top + 1, 6, 14)
  c:box(DARK, x + 1, DOOR.top + 2, 4, 7)
  c:box(TIMBER[1], x + 2, DOOR.top + 2, 1, 7)
  c:box(TIMBER[1], x + 1, DOOR.top + 5, 4, 1)
  c:box(TIMBER[2], x + 1, DOOR.top + 10, 4, 4)
end

local function doors(c)
  c:box(INK, DOOR.x, DOOR.top, DOOR.w, 15)
  leaf(c, DOOR.x + 1)
  leaf(c, DOOR.x + 9)
  c:box(GOLD[2], MIDDLE - 1, DOOR.top + 9, 2, 3)
  c:box(GOLD[1], MIDDLE - 1, DOOR.top + 9, 1, 2)
end

-- The rope from post to post, lower in its middle, and its folded papers.
local function rope(c)
  for x = BODY.x + 1, BODY.x + BODY.w - 2 do
    local out = math.abs(x + 0.5 - MIDDLE) / (BODY.w / 2)
    local y = 46 - math.floor(3 * out * out + 0.5)
    c:box((x + y) % 3 == 0 and STRAW[2] or STRAW[1], x, y - 1, 1, 2)
    c:box(STRAW[2], x, y + 1, 1, 1)
  end
  for _, x in ipairs({ 24, 31, 38 }) do
    local y = x == 31 and 48 or 47
    c:box(WHITE, x, y, 2, 2)
    c:box(WHITE, x + 1, y + 2, 2, 2)
  end
end

-- The boards along the edge of the roof, over the gable: lit on the left.
local function edge(c)
  for column = 1, ROOF.w - 2 do
    local foot = ROOF.y + ROOF.deep - 1 + DeepRoof.fall(ROOF, column)
    local side = column < ROOF.w / 2 and 1 or 2
    c:box(RED[side], ROOF.x + column, foot - 4, 1, 1)
    c:box(RED[side + 1], ROOF.x + column, foot - 3, 1, 2)
    c:box(RED[side + 2], ROOF.x + column, foot - 1, 1, 1)
    c:box(RED[5], ROOF.x + column, foot - 5, 1, 1)
  end
end

-- The ridge, a beam that comes towards us, and the logs crossed at its ends.
local function ridge(c)
  c:box(INK, MIDDLE - 3, 3, 6, 34)
  c:box(RED[2], MIDDLE - 2, 4, 4, 32)
  c:box(RED[1], MIDDLE - 2, 4, 2, 32)
  for y = 13, 27, 7 do c:box(RED[4], MIDDLE - 2, y, 4, 1) end
end

local LOGS = {
  "kk.......kk",
  "k1k.....k2k",
  "k11k...k22k",
  ".k11k.k22k.",
  "..k11k22k..",
  "...k1122k..",
  "...kk22kk..",
  "..k22k11k..",
  "..k2kkk1k..",
  "..kkk.kkk..",
}
local LOG = { k = INK, ["1"] = RED[1], ["2"] = RED[3] }

-- Moss, where the trees drip.  "1" is in the light.
local TUFTS = { { "..11..", ".11122", "112222", ".2222." }, { ".11.", "1122", ".22." }, { ".1112.", "112222" } }
local GREEN = { ["1"] = MOSS[1], ["2"] = MOSS[2] }
local MOSSY = { { 2, 13, 31 }, { 3, 12, 42 }, { 2, 20, 19 }, { 1, 43, 25 }, { 2, 38, 17 },
  { 3, 46, 43 }, { 3, 38, 33 } }

local function moss(c)
  for _, at in ipairs(MOSSY) do c:stamp(TUFTS[at[1]], GREEN, at[2], at[3]) end
end

function ForestShrine.draw()
  return Picture.draw(WIDE, HIGH, function(c)
    shadow(c)
    stones(c)
    legs(c)
    walls(c)
    doors(c)
    DeepRoof.shade(c, { TIMBER[3], DARK }, ROOF, BODY.x + 1, BODY.x + BODY.w - 2, 3)
    rope(c)
    DeepRoof.draw(c, DeepRoof.tones(RED), ROOF)
    edge(c)
    moss(c)
    ridge(c)
    c:stamp(LOGS, LOG, MIDDLE - 6, 0)
    c:stamp(LOGS, LOG, MIDDLE - 6, 29)
  end)
end

return ForestShrine
