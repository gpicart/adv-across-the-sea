-- How a door drawn here opens, in the three pictures FireRed has for one:
-- ajar, further open, and open.  Behind it there is a dark room, and the light
-- of the street on its floor.  Its leaves are those of the closed door, in
-- perspective or pushed aside.
--
-- A picture says where its door is while it is drawn (Pixels:door), by kind:
--
--   swing   one leaf, whose hinges are on its right
--   pair    two, each with its hinges at its side
--   slide   one that goes into the wall on its right
--   glass   two that slide, one to each side
--   open    none: a way in that is always open
--
-- One that is seen from the inside of a room says what is `behind` it instead.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local DoorLeaves = { FRAMES = 3 }

local SEEN = { [0] = 0.7, 0.4, 0 } -- how much of a leaf is seen, by frame
local LEAN = 0.35 -- lines its lower edge goes up for each column, once it is open
local FLOOR = 0.6 -- how far up the light on the floor goes
local DARK, LIT = Picture.color(Parts.INK), Picture.color(Parts.GRAY)

local TWO = { pair = true, glass = true }
local SLIDES = { slide = true, glass = true }

-- The room behind, on a column and a line of a door `w` wide and `h` high.
local function room(w, h, column, line)
  local up = h - 1 - line
  if up >= math.floor(math.min(h, w + 2) * FLOOR) then return DARK end
  return column >= math.floor(up * 0.6) + 1 and column < w - 1 and LIT or DARK
end

-- A leaf that slides: what is left of it, as it was.
local function slid(leaf, seen, away, line)
  if away == seen - 1 then return DARK end
  return leaf(away + leaf.w - seen, line)
end

-- A leaf that turned on its hinges: narrower, and shorter at its free edge.
local function turned(leaf, seen, away, line)
  local foot = leaf.h - 1 - math.floor(away * LEAN + 0.5)
  if line > foot then return nil elseif line == foot or away == seen - 1 then return DARK end
  return leaf(math.floor(away * leaf.w / seen), math.floor(line * leaf.h / (foot + 1)))
end

-- One leaf of the closed door, read from its hinges.
local function leafOf(door, isLeft)
  local w = TWO[door.kind] and door.w / 2 or door.w
  return setmetatable({ w = w, h = door.h }, { __call = function(_, away, line)
    return door.seen[line * door.w + (isLeft and away or door.w - 1 - away)]
  end })
end

local function leafTone(door, frame, column, line)
  local isLeft = TWO[door.kind] and column < door.w / 2
  local leaf, away = leafOf(door, isLeft), isLeft and column or door.w - 1 - column
  local seen = math.floor(leaf.w * SEEN[frame] + 0.5)
  if away >= seen then return nil end
  return (SLIDES[door.kind] and slid or turned)(leaf, seen, away, line)
end

-- The colours of a frame, from 0, by line * w + column.  `door` is a row of
-- a picture's `doors`; what was drawn over it since stays as it is.
function DoorLeaves.frame(picture, door, frame)
  local out = {}
  for line = 0, door.h - 1 do
    for column = 0, door.w - 1 do
      local at = line * door.w + column
      local now = picture.pixels[(door.y + line) * picture.width + door.x + column]
      local isCovered = door.kind == "open" or now ~= door.seen[at]
      out[at] = isCovered and now or leafTone(door, frame, column, line)
        or door.behind and door.behind[at] or room(door.w, door.h, column, line)
    end
  end
  return out
end

return DoorLeaves
