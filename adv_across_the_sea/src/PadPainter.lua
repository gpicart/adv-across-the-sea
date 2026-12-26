-- The still parts of the POKéPAD, each painted once on a picture of its own:
-- the cover with its paper, the tiles, the cursor and an empty place.
local folder = (...):gsub("[^.]+$", "")
local PassPainter = require(folder .. "PassPainter")
local PadIcons = require(folder .. "PadIcons")
local PadTiles = require(folder .. "PadTiles")

local PadPainter = {}

local WIDTH, HEIGHT = 240, 160
local COVER = { x = 5, y = 4, width = 230, height = 152 }
-- The paper, inside the cover.
PadPainter.SCREEN = { x = 13, y = 12, width = 214, height = 136, top = 16, bottom = 17 }
PadPainter.TILE = { width = 30, height = 31 }
PadPainter.RING = { width = 38, height = 38, margin = 4 }
PadPainter.COLORS = {
  edge = "080a1a", drop = "080c18", navy = "1c2c5c", deep = "121c40", light = "344e8c", seam = "607cbe",
  shade = "0e1636", paper = "f8eed2", wave = "ece0be", band = "e2d4ac", rule = "c4b488",
  brass = "daa640", bright = "f8dc82", bronze = "a06c28", brown = "543614", pocket = "efe3c0", hem = "d6c69a",
}
local C = PadPainter.COLORS
local CHIP = { width = 8, height = 9 }
local SHADOW = { 0, 0, 0, 0.28 }

-- How far each line of a corner of radius `r` is cut.
local function cut(r, line)
  local down = r - line - 0.5
  return math.max(0, math.floor(r - math.sqrt(r * r - down * down) + 0.5))
end

-- A box with round corners, on a PassPainter.
function PadPainter.round(on, hex, x, y, width, height, r)
  for line = 0, height - 1 do
    local fromEdge = math.min(line, height - 1 - line)
    local inset = fromEdge < r and cut(r, fromEdge) or 0
    on:rect(hex, x + inset, y + line, width - inset * 2, 1)
  end
end

local round = PadPainter.round

-- A brass corner; `sx` and `sy` are 1 or -1, towards the inside.
local function corner(on, x, y, sx, sy)
  for down = 2, 11 do
    local first, last = math.max(2, 7 - down), 13 - down
    for across = first, last do
      local rim = across == first or across == last or down == 2 or down == 11
      on:rect(rim and C.brown or (across + down < 9 and C.bright or C.brass), x + sx * across, y + sy * down, 1, 1)
    end
  end
end

PadPainter.corner = corner

local function clasp(on, x, y)
  round(on, C.brown, x, y, 7, 19, 2)
  round(on, C.brass, x + 1, y + 1, 5, 17, 1)
  on:rect(C.bright, x + 2, y + 3, 1, 13)
  on:rect(C.bronze, x + 5, y + 3, 1, 13)
end

local function leather(on)
  local x, y, width, height = COVER.x, COVER.y, COVER.width, COVER.height
  round(on, C.drop, x + 2, y + 3, width, height, 9)
  round(on, C.edge, x, y, width, height, 9)
  round(on, C.navy, x + 1, y + 1, width - 2, height - 2, 8)
  on:rect(C.light, x + 9, y + 1, width - 18, 2)
  for at = x + 12, x + width - 14, 5 do
    on:rect(C.seam, at, y + 4, 3, 1)
    on:rect(C.shade, at, y + height - 5, 3, 1)
  end
  local right, bottom = x + width - 1, y + height - 1
  corner(on, x, y, 1, 1)
  corner(on, right, y, -1, 1)
  corner(on, x, bottom, 1, -1)
  corner(on, right, bottom, -1, -1)
  clasp(on, right - 3, math.floor((y + bottom) / 2) - 9)
end

-- The page: a dark bar on top, waves as a map's sea, and the band of the
-- words, `band` high.
local function paper(on, band)
  local s = PadPainter.SCREEN
  local bottom = s.y + s.height
  on:rect(C.edge, s.x - 2, s.y - 2, s.width + 4, s.height + 4)
  on:rect(C.paper, s.x, s.y, s.width, s.height)
  for y = s.y + 24, bottom - band - 3, 9 do
    for x = s.x + 3, s.x + s.width - 10, 16 do
      on:rect(C.wave, x, y, 2, 1)
      on:rect(C.wave, x + 2, y - 1, 5, 1)
      on:rect(C.wave, x + 7, y, 2, 1)
    end
  end
  on:rect(C.deep, s.x, s.y, s.width, s.top)
  on:rect(C.brass, s.x, s.y + s.top, s.width, 1)
  on:rect(C.bronze, s.x, s.y + s.top + 1, s.width, 1)
  on:rect(C.rule, s.x, bottom - band - 1, s.width, 1)
  on:rect(C.band, s.x, bottom - band, s.width, band)
end

-- `band`: how high the band of the words is, one line unless told.
function PadPainter.cover(band)
  local on = PassPainter.new(WIDTH, HEIGHT)
  leather(on)
  paper(on, band or PadPainter.SCREEN.bottom)
  return on:image()
end

-- `hex` with its light multiplied, as "rrggbb".
function PadPainter.shaded(hex, by, plus)
  return (hex:gsub("%x%x", function(pair)
    return ("%02x"):format(math.min(255, math.floor(tonumber(pair, 16) * by) + (plus or 0)))
  end))
end

-- A drawing of src/PadIcons.lua: "s" darkens what is under it.
local function stamp(on, icon, x, y)
  for line, row in ipairs(icon.rows) do
    for column = 1, #row do
      local letter = row:sub(column, column)
      local px, py = x + column - 1, y + line - 1
      if px < 0 or py < 0 or px >= on.width or py >= on.height then
        letter = "." -- cut by the edge
      end
      if letter == "s" then
        local r, g, b, a = on.data:getPixel(px, py)
        local keep = 1 - SHADOW[4]
        if a > 0 then on.data:setPixel(px, py, r * keep, g * keep, b * keep, a) end
      elseif letter ~= "." then
        on:rect(icon.colors[letter], px, py, 1, 1)
      end
    end
  end
end

PadPainter.stamp = stamp

-- A tile's colour, small.
function PadPainter.chip(hex)
  local on = PassPainter.new(CHIP.width, CHIP.height)
  round(on, PadPainter.shaded(hex, 0.55), 0, 0, CHIP.width, CHIP.height, 2)
  on:rect(hex, 1, 1, CHIP.width - 2, CHIP.height - 2)
  on:rect(PadPainter.shaded(hex, 1.12, 12), 2, 1, CHIP.width - 4, 1)
  return on:image()
end

-- How a font writes: its colour, its shadow's and whether it is the small one.
function PadPainter.ink(hex, shadow, small)
  local clear = { 0, 0, 0, 0 }
  return { small = small, colors = { fg = PassPainter.color(hex), bg = clear,
    shadow = shadow and PassPainter.color(shadow) or clear } }
end

-- A small drawing alone: { colors, rows }, as those of src/PadIcons.lua.
function PadPainter.picture(icon)
  local on = PassPainter.new(#icon.rows[1], #icon.rows)
  stamp(on, icon, 0, 0)
  return on:image()
end

-- A tile lit from above, with its thing on it: `drawing`, or the one of
-- src/PadIcons.lua that `icon` says.
function PadPainter.tile(tile)
  local size, base = PadPainter.TILE, tile.color
  local on = PassPainter.new(size.width, size.height)
  round(on, PadPainter.shaded(base, 0.55), 0, 0, size.width, size.height, 6)
  round(on, base, 1, 1, size.width - 2, size.height - 4, 5)
  round(on, PadPainter.shaded(base, 1.12, 12), 1, 1, size.width - 2, 18, 5)
  on:rect(base, 1, 14, size.width - 2, 7)
  on:rect("ffffff", 5, 2, size.width - 10, 1)
  stamp(on, tile.drawing or PadIcons[tile.icon], 1, 0)
  return on:image()
end

-- The frame round the tile under the cursor; `lit` when it shines.
function PadPainter.ring(lit)
  local size = PadPainter.RING
  local on = PassPainter.new(size.width, size.height)
  round(on, C.brown, 0, 0, size.width, size.height, 8)
  round(on, lit and "fff4c0" or C.bright, 1, 1, size.width - 2, size.height - 2, 7)
  round(on, lit and C.bright or C.brass, 2, 2, size.width - 4, size.height - 4, 6)
  return on:image()
end

-- A place with no tile yet: a pocket in the paper with its seam.
function PadPainter.pocket()
  local size = PadPainter.TILE
  local on = PassPainter.new(size.width, size.height)
  round(on, C.hem, 0, 0, size.width, size.height, 6)
  round(on, C.pocket, 1, 1, size.width - 2, size.height - 2, 5)
  for at = 7, size.width - 9, 4 do
    on:rect(C.hem, at, 3, 2, 1)
    on:rect(C.hem, at, size.height - 4, 2, 1)
  end
  for at = 7, size.height - 9, 4 do
    on:rect(C.hem, 3, at, 1, 2)
    on:rect(C.hem, size.width - 4, at, 1, 2)
  end
  return on:image()
end

-- The sky of the top bar, by its name.
function PadPainter.skies()
  local out = {}
  for _, name in ipairs({ "sun", "dusk", "moon" }) do out[name] = PadPainter.picture(PadIcons[name]) end
  return out
end

-- Everything PadScreen draws, by name.  `groups`: lists of tiles, START's
-- unless told.
function PadPainter.all(groups)
  local out = {
    pocket = PadPainter.pocket(), tiles = {},
    rings = { PadPainter.ring(false), PadPainter.ring(true) },
  }
  for _, group in ipairs(groups or { PadTiles.PLACES, PadTiles.OTHERS, { PadTiles.PLAIN } }) do
    for _, tile in pairs(group) do out.tiles[tile.icon] = PadPainter.tile(tile) end
  end
  return out
end

return PadPainter
