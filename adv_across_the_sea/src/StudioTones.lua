-- The colours of Goldenrod's RADIO TOWER inside, and what its things share: a
-- modern house of cream and soft blue, with the gold of its city.  Each row
-- goes from the light to the shade.
local folder = (...):gsub("[^.]+$", "")
local Joinery = require(folder .. "Joinery")

local Tones = {}

Tones.INK = { 58, 58, 90 }
Tones.SOFT = { 99, 99, 132 } -- a line inside of a thing
Tones.WHITE = { 255, 255, 255 }
Tones.CREAM = { { 255, 251, 239 }, { 239, 231, 214 }, { 214, 202, 185 }, { 173, 160, 156 } }
Tones.BLUE = { { 219, 230, 246 }, { 198, 213, 235 }, { 165, 183, 216 }, { 115, 134, 181 }, { 82, 97, 148 } }
Tones.GOLD = { { 255, 231, 148 }, { 236, 193, 86 }, { 184, 137, 66 } }
Tones.MAPLE = { { 246, 217, 170 }, { 230, 190, 137 }, { 196, 147, 100 }, { 143, 100, 82 } }
Tones.WALNUT = { { 189, 132, 99 }, { 156, 102, 82 }, { 119, 74, 69 }, { 84, 53, 62 } }
Tones.STEEL = { { 240, 243, 250 }, { 206, 212, 228 }, { 160, 168, 193 }, { 112, 119, 152 }, { 74, 79, 115 } }
Tones.ROSE = { { 255, 206, 214 }, { 232, 127, 151 }, { 178, 74, 113 } }
Tones.TEAL = { { 156, 219, 209 }, { 86, 170, 168 }, { 52, 118, 132 } }
Tones.WINE = { { 193, 104, 106 }, { 165, 82, 90 }, { 128, 60, 78 } }
Tones.LEAF = { { 165, 222, 123 }, { 90, 176, 99 }, { 49, 124, 90 }, { 36, 82, 74 } }
Tones.GLASS = { { 232, 247, 255 }, { 186, 222, 246 }, { 143, 190, 230 }, { 101, 148, 204 } }
Tones.NIGHT = { { 74, 82, 123 }, { 49, 54, 90 }, { 33, 35, 63 } }
Tones.LAMPS = { { 255, 99, 90 }, { 255, 214, 82 }, { 115, 222, 132 }, { 99, 198, 247 } }

-- A box with its light on the upper left: `tones` light, face and shade.
function Tones.box(c, tones, x, y, w, h)
  c:box(Tones.INK, x, y, w, h)
  c:box(tones[2], x + 1, y + 1, w - 2, h - 2)
  c:box(tones[1], x + 1, y + 1, w - 2, 1)
  c:box(tones[1], x + 1, y + 1, 1, h - 2)
  c:box(tones[3], x + w - 2, y + 2, 1, h - 3)
end

-- The same without its corners.
function Tones.round(c, tones, x, y, w, h)
  c:box(Tones.INK, x + 1, y, w - 2, h)
  c:box(Tones.INK, x, y + 1, w, h - 2)
  c:box(tones[2], x + 1, y + 1, w - 2, h - 2)
  c:box(tones[1], x + 2, y + 1, w - 4, 1)
  c:box(tones[1], x + 1, y + 2, 1, h - 4)
  c:box(tones[3], x + 2, y + h - 2, w - 4, 1)
end

Tones.SHADOW = Joinery.SHADOW
Tones.shadow = Joinery.shadow
Tones.disc = Joinery.disc
Tones.shade = Joinery.shade

-- A picture written with letters, each a colour of `colors`; the others are
-- see-through.
function Tones.stamp(c, rows, colors, x, y)
  for line, row in ipairs(rows) do
    for column = 1, #row do
      local tone = colors[row:sub(column, column)]
      if tone then c:dot(tone, x + column - 1, y + line - 1) end
    end
  end
end

-- Letters three dots wide and five high.
local LETTERS = { ["1"] = "26227", ["2"] = "71747", ["3"] = "71717", ["4"] = "55711", ["5"] = "74717",
  F = "74644", O = "75557", N = "57755", A = "25755", I = "72227", R = "65655", B = "65656", L = "44447",
  T = "72222", M = "57755", S = "74717", E = "74647", C = "74447", D = "65556", G = "74557", U = "55557",
  K = "55655", Y = "55222", P = "75744", H = "55755", V = "55552", X = "55255", W = "55775",
  Z = "71247", [":"] = "02020" }

function Tones.write(c, words, tone, x, y)
  for i = 1, #words do
    local rows = LETTERS[words:sub(i, i)]
    for line = 1, rows and 5 or 0 do
      local bits = tonumber(rows:sub(line, line))
      for dot = 0, 2 do
        if math.floor(bits / 2 ^ (2 - dot)) % 2 == 1 then c:dot(tone, x + i * 4 - 4 + dot, y + line - 1) end
      end
    end
  end
end

return Tones
