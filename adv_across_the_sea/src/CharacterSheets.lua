-- The sheets a character has not got in their own game, painted with pieces
-- of the ones there are: Red and Leaf never did tricks on a bicycle, dived or
-- watered a plant, and Brendan and May never used the Vs. Seeker.
--
-- In a recipe, "own" sheets are the character's and "lent" ones are of whom
-- they take the missing part from: Emerald's of the same gender, and Red for
-- the Vs. Seeker.
local folder = (...):gsub("[^.]+$", "")
local SheetPainter = require(folder .. "SheetPainter")

local CharacterSheets = {}

local WIDE = 32 -- the width of the painted ones, but for walking: as wide as their own
local HEIGHT = 32

-- Dark blue, as whoever is under the water is drawn.
local DEPTHS = {
  { 40, 0, 0, 0 }, { 90, 25, 41, 82 }, { 125, 49, 66, 107 }, { 160, 74, 90, 132 }, { 205, 99, 123, 156 },
  { 256, 132, 165, 197 },
}
local function underwater(r, g, b)
  local light = (math.max(r, g, b) + 0.3 * r + 0.59 * g + 0.11 * b) / 2
  for _, depth in ipairs(DEPTHS) do
    if light < depth[1] then return depth[2], depth[3], depth[4] end
  end
end

-- FireRed keeps the frames of running in another order.
local function walking()
  local frames = {}
  for i, frame in ipairs({ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 12, 15, 10, 11, 13, 14, 16, 17 }) do
    frames[i] = { { from = "own.walk", frame = frame } }
  end
  return frames
end

-- Tricks: the rider and the bicycle move apart, by how the player faces.
local RIDER, WHEEL = { 0, 0, WIDE, 27 }, { 0, 27, WIDE, 5 }
local function raisedFront(frame, trick)
  return {
    { from = "own.bike", frame = frame, area = RIDER, move = { 0, -3 } },
    { from = "lent.acro", frame = trick, area = { 12, 24, 8, 8 } },
  }
end
local function whole(frame, by) return { { from = "own.bike", frame = frame, move = { 0, -by } } } end
local function lowered(frame, by, wheelUp)
  return {
    { from = "own.bike", frame = frame, area = WHEEL, move = { 0, -wheelUp } },
    { from = "own.bike", frame = frame, area = { 0, 0, WIDE, 26 }, move = { 0, by } },
  }
end
-- From the side one wheel leaves the ground: `pivot` is the other one.
local function tilted(frame, pivot, rise, move)
  return {
    { from = "own.bike", frame = frame, area = { 0, 24, WIDE, 8 }, lean = { pivot, rise } },
    { from = "own.bike", frame = frame, area = { 0, 0, WIDE, 25 }, move = move },
  }
end
local REAR, FRONT = 23, 8

local function tricks()
  local frames = {}
  for frame = 0, 8 do frames[#frames + 1] = { { from = "own.bike", frame = frame } } end
  for _, trick in ipairs({
    whole(0, 1), raisedFront(0, 10), lowered(0, 1, 1), lowered(0, 2, 2),
    whole(1, 1), whole(1, 2), lowered(1, 1, 1), lowered(1, 2, 2),
    tilted(2, REAR, 2, { 0, -1 }), tilted(2, REAR, 5, { 1, -2 }),
    tilted(2, FRONT, 2, { -1, -1 }), tilted(2, FRONT, 5, { -2, -2 }),
    raisedFront(3, 21), raisedFront(4, 22), whole(5, 2), whole(6, 2),
    tilted(7, REAR, 5, { 1, -2 }), tilted(8, REAR, 5, { 1, -2 }),
  }) do frames[#frames + 1] = trick end
  return frames
end

-- The head is theirs; the rest is a shadow that is the same for anyone.
local function diving()
  local frames = {}
  for frame = 0, 8 do
    local side = frame == 2 or frame > 6
    local facing = side and 2 or (frame == 1 or frame == 5 or frame == 6) and 1 or 0
    frames[#frames + 1] = {
      { from = "lent.dive", frame = frame },
      { clear = { 0, 0, WIDE, 12 } },
      { clear = { 9, 12, 14, 4 } },
      { from = "own.walk", frame = facing, area = { 0, 12, WIDE, 11 }, move = { 0, -6 }, middle = true,
        colors = underwater },
    }
  end
  return frames
end

-- What is lent is the pail, with the water.
local PAILS = { [0] = { 13, 24, 9, 8 }, { 20, 22, 9, 10 }, { 0, 21, 12, 11 } }
local function watering()
  local frames = {}
  for i, facing in ipairs({ 0, 1, 2, 0, 0, 1, 1, 2, 2 }) do
    frames[i] = {
      { from = "own.walk", frame = facing, middle = true },
      { from = "lent.pail", frame = i - 1, area = PAILS[facing] },
    }
  end
  return frames
end

-- The Vs. Seeker, taken from the hand of who has it, in place of the ball.
local function seeker(frame, ball, area, x, y)
  return {
    { from = "own.throw", frame = frame },
    { clear = ball or { 0, 0, 0, 0 } },
    { from = "lent.seeker", frame = area[1], area = { area[2], area[3], 6, 7 }, move = { x - area[2], y - area[3] } },
  }
end
local function seeking()
  local frames = {}
  for frame = 0, 4 do frames[#frames + 1] = { { from = "own.throw", frame = frame } } end
  frames[6] = seeker(2, nil, { 5, 3, 20 }, 13, 23)
  frames[7] = seeker(3, { 5, 16, 7, 6 }, { 6, 9, 20 }, 6, 16)
  frames[8] = seeker(4, { 3, 15, 7, 6 }, { 7, 10, 16 }, 4, 15)
  frames[9] = seeker(4, { 3, 15, 7, 6 }, { 8, 10, 15 }, 4, 14)
  return frames
end

local function seekingOnBike()
  local standing, frames = seeking(), {}
  for i, frame in ipairs({ 1, 2, 6, 7, 8, 9 }) do
    local pieces = {}
    for _, piece in ipairs(standing[frame]) do pieces[#pieces + 1] = piece end
    pieces[#pieces + 1] = { clear = { 0, 26, WIDE, 6 } }
    pieces[#pieces + 1] = { from = "own.bike", frame = 0, area = { 12, 25, 8, 7 } }
    frames[i] = pieces
  end
  return frames
end

CharacterSheets.RECIPES = {
  walking = { frames = walking() },
  tricks = { width = WIDE, frames = tricks() },
  diving = { width = WIDE, frames = diving() },
  watering = { width = WIDE, frames = watering() },
  seeking = { width = WIDE, frames = seeking() },
  seekingOnBike = { width = WIDE, frames = seekingOnBike() },
}

function CharacterSheets.widthOf(name, sheetOf)
  return CharacterSheets.RECIPES[name].width or sheetOf("own.walk").width
end

-- Paints one; `sheetOf(name)` gives the sheets it takes pieces from.
function CharacterSheets.paint(name, sheetOf)
  local recipe, width = CharacterSheets.RECIPES[name], CharacterSheets.widthOf(name, sheetOf)
  return {
    width = width, height = HEIGHT, frameCount = #recipe.frames,
    pixels = SheetPainter.paint(recipe.frames, width, HEIGHT, sheetOf),
  }
end

return CharacterSheets
