-- The POKéPAD's cover as large as the screen, for the map: a region is 224
-- by 120 pixels and the usual paper has no room for it.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local MapCover = {
  MAP = { x = 8, y = 20, width = 224, height = 120 },
  FOOT = 140, -- where the line of the words starts
}

local WIDTH, HEIGHT = 240, 160
local C, round = PadPainter.COLORS, PadPainter.round
local INSIDE = { x = 8, y = 6, width = 224, height = 148 }
local WHITE, WOOD, NORTH = "fff4dc", "4c3424", "d8503c"
local CURSOR = { size = 21, arm = 4, dark = C.brown, light = "fff4c0" }
local ROSE = { size = 27, ring = 9, arm = 12 }

local function leather(on)
  round(on, C.edge, 0, 0, WIDTH, HEIGHT, 6)
  round(on, C.navy, 1, 1, WIDTH - 2, HEIGHT - 2, 5)
  on:rect(C.light, 6, 1, WIDTH - 12, 1)
  for x = 12, WIDTH - 15, 5 do
    on:rect(C.seam, x, 3, 3, 1)
    on:rect(C.shade, x, HEIGHT - 3, 3, 1)
  end
  for _, side in ipairs({ { -1, -1, 1, 1 }, { WIDTH, -1, -1, 1 }, { -1, HEIGHT, 1, -1 }, { WIDTH, HEIGHT, -1, -1 } }) do
    PadPainter.corner(on, unpack(side))
  end
end

function MapCover.paint()
  local on, map = PassPainter.new(WIDTH, HEIGHT), MapCover.MAP
  leather(on)
  on:rect(C.edge, INSIDE.x - 2, INSIDE.y - 1, INSIDE.width + 4, INSIDE.height + 2)
  on:rect(C.deep, INSIDE.x, INSIDE.y, INSIDE.width, map.y - INSIDE.y - 1)
  on:rect(C.brass, INSIDE.x, map.y - 1, INSIDE.width, 1)
  on:rect(C.band, INSIDE.x, MapCover.FOOT, INSIDE.width, INSIDE.y + INSIDE.height - MapCover.FOOT)
  return on:image()
end

-- Four corners, `reach` pixels from the middle of the picture.
function MapCover.cursor(reach)
  local on, middle = PassPainter.new(CURSOR.size, CURSOR.size), math.floor(CURSOR.size / 2)
  for _, more in ipairs({ 1, 0 }) do
    for corner = 0, 3 do
      local sx, sy = corner % 2 * 2 - 1, math.floor(corner / 2) * 2 - 1
      local x, y, arm = middle + sx * reach, middle + sy * reach, CURSOR.arm
      local hex = more == 1 and CURSOR.dark or CURSOR.light
      on:rect(hex, math.min(x, x - sx * arm) - more, y - more, arm + 1 + more * 2, 1 + more * 2)
      on:rect(hex, x - more, math.min(y, y - sy * arm) - more, 1 + more * 2, arm + 1 + more * 2)
    end
  end
  return on:image()
end

-- One of the points of the rose, a line at a time away from the middle.
local function point(on, middle, dx, dy)
  local hex = dy < 0 and NORTH or WHITE
  for away = 0, ROSE.arm do
    local half = math.floor((ROSE.arm - away) / 4)
    for side = -half - 1, half + 1 do
      local isEdge = math.abs(side) > half
      if away < ROSE.arm or not isEdge then
        on:rect((isEdge or away == ROSE.arm) and WOOD or hex, middle + dx * away + dy * side,
          middle + dy * away + dx * side, 1, 1)
      end
    end
  end
end

-- The rose of the winds, on a sea with room for it.
function MapCover.rose()
  local on, middle = PassPainter.new(ROSE.size, ROSE.size), math.floor(ROSE.size / 2)
  for turn = 0, 71 do
    local angle = turn * math.pi / 36
    on:rect("f4fbff", math.floor(middle + math.cos(angle) * ROSE.ring + 0.5),
      math.floor(middle + math.sin(angle) * ROSE.ring + 0.5), 1, 1)
  end
  point(on, middle, 1, 0)
  point(on, middle, -1, 0)
  point(on, middle, 0, 1)
  point(on, middle, 0, -1)
  return on:image()
end

return MapCover
