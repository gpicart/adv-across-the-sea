-- The back of the stage of Ecruteak's DANCE THEATER: a plain screen of gold,
-- with the striped curtain of the theatres open at its two sides, and a
-- lantern at each side of the stage.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local HallWall = require(folder .. "HallWall")

local TheatreWall = {}

local WALL, LEFT, WIDE = HallWall.HIGH, 32, 208 -- the two last, the stage's
local INK, RED, GOLD = HallWall.INK, HallWall.RED, GymRoom.GOLD
local LEAF = { { 255, 239, 165 }, { 247, 222, 123 }, { 222, 181, 90 } } -- of gold, on the screen
local WOOD = { { 206, 148, 107 }, { 165, 107, 74 }, { 115, 74, 66 } }
local PANEL, PANELS = 22, 6 -- how wide each is, and how many
local STRIPES = {
  { { 74, 66, 99 }, { 57, 49, 74 }, { 41, 33, 57 } },
  { { 239, 148, 90 }, { 214, 107, 66 }, { 165, 74, 57 } },
  { { 90, 156, 115 }, { 57, 115, 90 }, { 41, 82, 74 } },
}

-- Panels in a frame of wood, all alike, the light on the left of each.
local function screen(c)
  local left = LEFT + 38
  c:box(INK, left - 1, 8, PANEL * PANELS + 2, WALL - 8)
  for i = 0, PANELS - 1 do
    c:boxes({ { WOOD[2], 0, 9, PANEL, 38 }, { WOOD[1], 0, 9, 1, 38 }, { WOOD[3], PANEL - 1, 9, 1, 38 },
      { LEAF[2], 2, 11, PANEL - 4, 33 }, { LEAF[1], 2, 11, 7, 33 }, { LEAF[3], 2, 11, PANEL - 4, 1 },
      { LEAF[3], 2, 27, PANEL - 4, 1 }, { WOOD[3], 0, 46, PANEL, 1 } }, left + i * PANEL)
  end
end

-- The curtain of three colours, gathered at one side.
local function curtain(c, x)
  c:box(INK, x, 8, 31, WALL - 9)
  for column = 0, 29 do
    local tones, fold = STRIPES[math.floor(column / 5) % 3 + 1], column % 5
    c:box(tones[fold == 0 and 1 or fold < 3 and 2 or 3], x + column, 9, 1, WALL - (fold == 4 and 12 or 11))
  end
end

-- One of red paper that hangs from the beam.
local function lantern(c, x)
  c:boxes({ { INK, 7, 8, 1, 5 }, { INK, 4, 12, 7, 3 }, { GOLD[2], 5, 13, 5, 1 }, { INK, 1, 15, 13, 14 },
    { INK, 0, 17, 15, 10 }, { RED[2], 2, 15, 11, 13 }, { RED[2], 1, 17, 13, 9 }, { RED[1], 3, 15, 4, 13 },
    { RED[1], 2, 17, 2, 9 }, { RED[3], 11, 17, 2, 9 }, { INK, 4, 28, 7, 3 }, { GOLD[2], 5, 29, 5, 1 } }, x)
  for y = 18, 26, 3 do c:box(RED[3], x + 2, y, 11, 1) end
  c:boxes({ { GOLD[1], 6, 19, 3, 5 }, { GOLD[1], 5, 20, 5, 3 }, { RED[2], 7, 21, 1, 1 } }, x)
end

function TheatreWall.draw(c)
  HallWall.plaster(c)
  screen(c)
  curtain(c, LEFT + 7)
  curtain(c, LEFT + WIDE - 37)
  HallWall.beam(c)
  for x = LEFT + 12, LEFT + WIDE - 14, 26 do c:boxes({ { GOLD[3], 0, 3, 4, 3 }, { GOLD[1], 0, 3, 3, 2 } }, x) end
  HallWall.post(c, LEFT, 8)
  HallWall.post(c, LEFT + WIDE - 8, 8)
  lantern(c, 8)
  lantern(c, c.width - 23)
end

return TheatreWall
