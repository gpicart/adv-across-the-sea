-- The plans of Olivine City's lighthouse inside (src/LighthouseWalls.lua draws
-- them), and the stairs of stone that some other houses have too.  A floor is
-- written with letters, from its first row below the wall:
--
--   .  floor   #  an inner wall   O  a hole   x  floor under a thing
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local TowerFloor = {}

local CELL, TOP = 16, 2 -- pixels, and rows of wall
local INK = Parts.INK
local EDGE = { { 247, 247, 255 }, { 165, 165, 198 } } -- of the way in the wall
local LID = { 173, 181, 206 }
local DARK = { { 24, 24, 49 }, { 49, 49, 82 } }
local TREADS = { { 239, 239, 247 }, { 214, 214, 231 }, { 181, 181, 206 }, { 148, 148, 181 }, { 107, 107, 148 },
  { 74, 74, 115 } }

-- A cell of the floor with steps up into the light, or down into the dark.
local function steps(up)
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 0, 0, CELL, CELL)
    c:box(LID, 1, 1, CELL - 2, CELL - 2)
    for i = 0, 3 do
      c:box(TREADS[up and 4 - i or i * 2 < 5 and i * 2 + 1 or 6], 2, 2 + i * 3, CELL - 4, 2)
      c:box(DARK[2], 2, 4 + i * 3, CELL - 4, 1)
    end
  end)
end

-- A way in the wall, two cells wide, with steps up or down.
local function stairs(up)
  return Picture.draw(32, 32, function(c)
    c:box(INK, 1, 3, 30, 29)
    c:box(DARK[up and 2 or 1], 2, 4, 28, 28)
    for i = 0, 5 do
      local tone = TREADS[up and 6 - i or i + 1]
      local inset = up and 5 - i or 0
      c:box(tone, 3 + inset, 6 + i * 4 + 1, 26 - inset * 2, 4)
      c:box(DARK[2], 3 + inset, 6 + i * 4 + 4, 26 - inset * 2, 1)
    end
    c:box(EDGE[1], 0, 3, 1, 27)
    c:box(EDGE[2], 31, 3, 1, 27)
  end)
end

TowerFloor.ROWS = {
  lighthouse1 = {
    "##............##", "##............##", "....######......", "....######......", "..##########....",
    "..##########....", "..##########....", "..##########....", "..##########....", "..##########....",
    "##########......", "##########......", "########......##", "########......##", "########..######",
    "########..######",
  },
  lighthouse2 = {
    "##............##", "##............##", "##########......", "##########......", "############....",
    "############....", "############....", "############....", "..##########....", "..##########....",
    "....######......", "....######....OO", "##............##", "##............##",
  },
  lighthouse3 = {
    "##..##..##....##", "##..##..##....##", "....##..##......", "....##..##......", "..##########....",
    "..##########....", "..##########....", "..##########....", "..##########....", "..##########..OO",
    "....######......", "....######......", "##............##", "##............##",
  },
  lighthouse4 = {
    "##..##........##", "##..##OO......##", "....##..##......", "....##..##......", "..####..####....",
    "..####..####....", "..##########....", "..##########..OO", "..##########....", "..##########....",
    "....######......", "....######......", "##............##", "##............##",
  },
  lighthouse5 = {
    "##............##", "##............##", "....######......", "....######......", "..####..####....",
    "..####..####..OO", "..##......##....", "..##......##....", "..##......##....", "..##......##....",
    "..##......##....", "..##......##....", "####......##..##", "####......##..##",
  },
  lighthouse6 = {
    "##............##", "##............##", "..####..####....", "..####..####..OO", "..##.....###....",
    "..##.....###....", "................", "....xx..........", "..#xxx....##....", "..#xxx....##....",
    "..####..####....", "..####..####....", "##............##", "##............##",
  },
}

-- The cells of the holes, for a scene.
function TowerFloor.holes(name)
  local out = {}
  for line, row in ipairs(TowerFloor.ROWS[name]) do
    for x = 0, #row - 1 do
      if row:sub(x + 1, x + 1) == "O" then out[#out + 1] = { x, TOP + line - 1 } end
    end
  end
  return out
end

-- As a plan of src/PlanWalls.lua: what is inside of an inner wall is dark.
function TowerFloor.plan(name)
  local rows = TowerFloor.ROWS[name]
  local out = {}
  for _, at in ipairs({ 1, TOP, TOP + #rows + 1 }) do -- the last one, for its lower edge
    out[at] = (" "):rep(#rows[1])
  end
  for i, row in ipairs(rows) do out[TOP + i] = row:gsub("#", " "):gsub("O", ".") end
  return out
end

-- `pieces`: those of src/Furniture.lua.
function TowerFloor.add(pieces)
  pieces.towerUp = { draw = function() return stairs(true) end, high = 2, flat = true }
  pieces.towerDown = { draw = function() return stairs(false) end, high = 2, flat = true }
  pieces.stoneUp = { draw = function() return steps(true) end, high = 1, flat = true }
  pieces.stoneDown = { draw = function() return steps(false) end, high = 1, flat = true }
  return pieces
end

return TowerFloor
