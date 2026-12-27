-- What the insides of Johto's old houses share: their colours, and the things
-- of a carpenter, each with its top, its front and the shadow it throws.  The
-- light comes from the upper left.
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local Joinery = {}

Joinery.INK = { 66, 58, 82 }
Joinery.SOFT = { 107, 90, 99 } -- a line inside of a thing
-- From the light to the shade.
Joinery.BEAM = { { 181, 132, 90 }, { 148, 99, 74 }, { 115, 74, 66 }, { 82, 49, 57 } }
Joinery.BOARD = { { 247, 214, 156 }, { 231, 189, 123 }, { 206, 156, 99 }, { 173, 123, 82 } }
Joinery.CHEST = { { 239, 181, 115 }, { 206, 140, 82 }, { 165, 99, 66 }, { 123, 74, 66 } }
Joinery.STRAW = { { 206, 222, 140 }, { 189, 206, 123 }, { 156, 173, 99 } }
Joinery.PAPER = { { 255, 255, 239 }, { 239, 239, 214 }, { 214, 206, 189 } }
Joinery.STONE = { { 222, 222, 222 }, { 189, 189, 198 }, { 148, 148, 165 }, { 107, 107, 132 } }
Joinery.IRON = { { 132, 132, 156 }, { 82, 82, 107 }, { 49, 49, 74 } }
Joinery.CLAY = { { 247, 222, 181 }, { 222, 181, 140 }, { 181, 140, 115 } }
Joinery.FIRE = { { 255, 247, 165 }, { 255, 189, 66 }, { 239, 107, 49 }, { 165, 49, 49 } }
Joinery.LEAF = { { 156, 222, 99 }, { 82, 173, 82 }, { 41, 107, 74 } }
Joinery.CHINA = { { 255, 255, 255 }, { 206, 222, 239 }, { 99, 132, 198 } }
Joinery.RED = { { 239, 115, 90 }, { 206, 66, 66 }, { 140, 41, 58 } }
Joinery.INDIGO = { { 132, 156, 222 }, { 82, 99, 173 }, { 57, 66, 123 } }
Joinery.PLUM = { { 206, 148, 206 }, { 156, 99, 165 }, { 107, 66, 123 } }
Joinery.GOLD = { { 255, 239, 156 }, { 239, 198, 82 }, { 189, 140, 57 } }

local INK = Joinery.INK

-- A colour, `share` of it.
local darker = {}
function Joinery.shade(rgb, share)
  local key = rgb[1] .. "," .. rgb[2] .. "," .. rgb[3] .. "," .. share
  darker[key] = darker[key] or { math.floor(rgb[1] * share), math.floor(rgb[2] * share),
    math.floor(rgb[3] * share) }
  return darker[key]
end

-- A flat face with its edges: the light on two of them, the shade on the rest.
function Joinery.face(c, tones, x, y, w, h)
  c:box(tones[2], x, y, w, h)
  c:box(tones[1], x, y, w, 1)
  c:box(tones[1], x, y, 1, h)
  c:box(tones[3], x + w - 1, y, 1, h)
end

-- A box seen from the front and a little from above: `deep` lines of its top
-- and `high` of its front, inside an outline.
function Joinery.crate(c, tones, x, y, w, deep, high)
  c:box(INK, x + 1, y, w - 2, 1)
  c:box(INK, x, y + 1, w, deep + high + 2)
  c:box(tones[1], x + 1, y + 1, w - 2, deep)
  c:box(Joinery.GLOSS, x + 2, y + 2, w - 5, 1)
  c:box(tones[2], x + 1, y + deep, w - 2, 1)
  c:box(tones[3], x + 1, y + deep + 1, w - 2, high)
  c:box(tones[2], x + 1, y + deep + 1, w - 3, high - 1)
end
Joinery.GLOSS = { 255, 222, 165 }

-- What a thing darkens at its right and below, whatever is there.
Joinery.SHADOW = Picture.SHADOW
function Joinery.shadow(c, x, y, w, h)
  c:box(Joinery.SHADOW, x + w, y + 3, 2, h - 3)
  c:box(Joinery.SHADOW, x + 2, y + h, w, 2)
end

-- A drawer or a small door with its iron.
function Joinery.drawer(c, tones, x, y, w, h)
  c:box(tones[4], x, y, w, h)
  Joinery.face(c, tones, x + 1, y + 1, w - 2, h - 2)
  local middle = x + math.floor(w / 2)
  c:box(Joinery.IRON[3], middle - 2, y + math.floor(h / 2), 4, 1)
  c:box(Joinery.IRON[1], middle - 1, y + math.floor(h / 2) - 1, 2, 1)
end

-- An oval, by rows: `tones` from the light to the shade across it.
function Joinery.disc(c, tones, x, y, rx, ry, edge)
  for dy = -ry, ry do
    for dx = -rx, rx do
      local far = (dx / (rx + 0.3)) ^ 2 + (dy / (ry + 0.3)) ^ 2
      if far <= 1 then
        local out = ((math.abs(dx) + 1) / (rx + 0.3)) ^ 2 + (dy / (ry + 0.3)) ^ 2 > 1
          or (dx / (rx + 0.3)) ^ 2 + ((math.abs(dy) + 1) / (ry + 0.3)) ^ 2 > 1
        local light = (dx / rx + dy / ry) / 2.8 + 0.5
        local tone = tones[math.max(1, math.min(#tones, math.floor(light * #tones) + 1))]
        c:dot(edge and out and edge or tone, x + dx, y + dy)
      end
    end
  end
end

return Joinery
