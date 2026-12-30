-- Olivine City's GYM: walks of steel around the great gear of a foundry, and
-- the platform where JASMINE waits.
--
--   P  her platform    F  its front    s  its steps    g  a grating
--   .  plates    W  the wall (src/FoundryWall.lua)    R  pipes beside the room
--   o  the pit, where gears turn (src/FoundryWorks.lua)
local folder = (...):gsub("[^.]+$", "")
local FoundryWall = require(folder .. "FoundryWall")
local GymGears = require(folder .. "GymGears")
local GymRoom = require(folder .. "GymRoom")
local HoleFloor = require(folder .. "HoleFloor")

local FoundryFloor = {}

local CELL = 16
FoundryFloor.FLOOR = HoleFloor.new({
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "WWWWWWWWWWWWWWWWWWWWWWWWWWW",
  "RRooooooooPPPPPPPooooooooRR",
  "RRooooooooPPPPPPPooooooooRR",
  "RRooooooooPPPPPPPooooooooRR",
  "RRooooooooFFsssFFooooooooRR",
  "RRoooooogggggggggggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRooooooggoooooooggooooooRR",
  "RRoooooo...........ooooooRR",
  "RRoooooo...........ooooooRR",
  "RRoooooo...........ooooooRR",
  "RRooooooooo.....oooooooooRR",
  "RRooooooooo.....oooooooooRR",
}, "Psg.", "all")

local INK, GLOSS = { 49, 49, 74 }, { 255, 255, 255 }
local STEEL = { { 222, 231, 239 }, { 198, 206, 222 }, { 165, 173, 198 }, { 123, 132, 165 } }
local PIT = { { 74, 82, 115 }, { 66, 74, 107 }, { 57, 66, 90 } }
local MINT = { { 214, 247, 231 }, { 132, 222, 189 }, { 82, 181, 156 } }
local STRIPE = { 239, 198, 82 }

local function pit(x, y)
  local column, line = x % 32, y % 32
  return PIT[(column == 0 or line == 0) and 3 or (column == 1 or line == 1) and 1 or 2]
end

local STUDS = { ["3,3"] = true, ["12,3"] = true, ["3,12"] = true, ["12,12"] = true, ["3,5"] = true, ["5,3"] = true,
  ["10,12"] = true, ["12,10"] = true, ["10,4"] = true, ["12,6"] = true, ["3,10"] = true, ["5,12"] = true }

local function plates(x, y)
  local column, line = x % CELL, y % CELL
  if column == 15 or line == 15 or STUDS[column .. "," .. line] then return STEEL[3] end
  return (column == 0 or line == 0) and STEEL[1] or STEEL[2]
end

local function grating(x, y)
  local column, line = x % 8, y % 8
  if column < 2 or line < 2 then return STEEL[2] end
  return (column == 2 or line == 2) and { 90, 99, 132 } or PIT[2]
end

-- The edge of the walks, with yellow stripes.
local function front(c)
  local plain = c:front({ { STEEL[4], 0, 8 } }, INK, 8, 5, GymRoom.DEEP_SHADE)
  return function(left, top, isFirst, isLast)
    plain(left, top, isFirst, isLast)
    for line = 0, 2 do
      for x = 0, 15 do c:dot((x + line) % 8 < 4 and INK or STRIPE, left + x, top + 2 + line) end
    end
    c:boxes({ { INK, 0, 0, CELL, 1 }, { INK, 0, 7, CELL, 1 } }, left, top)
    if isFirst then c:box(INK, left, top, 1, 8) end
    if isLast then c:box(INK, left + 15, top, 1, 8) end
  end
end

-- Those at one side of the pit, each turned by another; `at(x)` is where a
-- column of the left side is.
local function train(at, metals)
  local great = GymGears.first(at(72), 190, 40, 16, "steel")
  local low = GymGears.with(great, at(92), 258, 24, 10, "brass")
  return { great, low, GymGears.with(great, at(82), 123, 21, 9, metals[1]),
    GymGears.with(low, at(62), 304, 24, 10, metals[2]) }
end

local PIT_GEARS = { GymGears.first(216, 216, 36, 14, "brass") }
for _, side in ipairs({ train(function(x) return x end, { "copper", "green" }),
  train(function(x) return FoundryFloor.FLOOR.wide - x end, { "green", "copper" }) }) do
  for _, gear in ipairs(side) do PIT_GEARS[#PIT_GEARS + 1] = gear end
end

-- All the gears of the room.
FoundryFloor.GEARS = {}
for _, list in ipairs({ PIT_GEARS, FoundryWall.GEARS }) do
  for _, gear in ipairs(list) do FoundryFloor.GEARS[#FoundryFloor.GEARS + 1] = gear end
end

local function walks(c, drawGear)
  c:tiles("WRoPFsg.", pit)
  for _, gear in ipairs(PIT_GEARS) do drawGear(c, gear) end
  c:tiles(".", plates)
  c:tiles("g", grating)
  c:rims(".gPFs", INK, STEEL[1], front(c))
end

-- JASMINE's glass, with a gem in its middle.
local function platform(c)
  c:boxes({ { INK, 0, 0, 112, 49 }, { STEEL[2], 1, 1, 110, 46 }, { STEEL[1], 1, 1, 110, 2 }, { MINT[3], 6, 6, 100, 36 },
    { STEEL[1], 8, 8, 96, 32 }, { STEEL[2], 8, 24, 96, 1 } }, 160, 96)
  for i = 1, 6 do c:box(STEEL[2], 167 + i * 16, 104, 1, 32) end
  for line = 0, 23 do
    for x = 0, 23 do
      local dx, dy = math.abs(x - 11.5), math.abs(line - 11.5)
      local far = math.max(dx, dy, (dx + dy) * 0.72)
      local tone = far > 10 and MINT[3] or far > 7 and MINT[2] or far > 5.6 and STEEL[1] or MINT[1]
      if far < 11.6 then c:dot(tone, 204 + x, 108 + line) end
    end
  end
  for i = 0, 11 do
    for _, x in ipairs({ 176, 240 }) do
      c:box(GLOSS, x + i, 134 - i, 3, 1)
      c:dot(GLOSS, x + i + 6, 134 - i)
    end
  end
end

local function steps(c)
  c:boxes({ { STEEL[3], 0, 0, 112, 16 }, { STEEL[2], 0, 0, 112, 3 }, { INK, 0, -1, 112, 1 }, { INK, 0, 15, 112, 1 } },
    160, 144)
  for x = 160, 256, CELL do
    c:boxes({ { STEEL[4], 15, 1, 1, 14 }, { STEEL[4], 4, 8, 1, 1 }, { STEEL[4], 11, 8, 1, 1 } }, x, 144)
  end
  for i = 0, 3 do
    c:boxes({ { STEEL[1], 0, 0, 48, 2 }, { STEEL[3], 0, 2, 48, 1 }, { STEEL[4], 0, 3, 48, 1 } }, 192, 144 + i * 4)
  end
  c:box(INK, 191, 144, 1, CELL)
  c:box(INK, 240, 144, 1, CELL)
end

-- The way in, shown on the floor.
local function arrows(c)
  for _, top in ipairs({ 256, 288 }) do
    for i = 0, 7 do
      c:box(MINT[3], 208 + i, top + 11 - i, 1, 2)
      c:box(MINT[3], 223 - i, top + 11 - i, 1, 2)
    end
  end
end

-- The middle of each lamp.
local LAMPS = { { 132, 158 }, { 300, 158 }, { 132, 254 }, { 300, 254 }, { 164, 98 }, { 267, 98 } }

local function lamps(c)
  for _, lamp in ipairs(LAMPS) do
    local x, y = lamp[1], lamp[2]
    c:box(INK, x - 3, y + 3, 7, 6)
    c:box(STEEL[3], x - 2, y + 4, 5, 4)
    c:oval(INK, x + 0.5, y, 4.5, 4.5)
    c:oval({ 255, 214, 99 }, x + 0.5, y, 3.6, 3.6)
    c:box({ 255, 247, 206 }, x - 1, y - 2, 2, 2)
  end
end

local function drawRoom(c, drawGear)
  walks(c, drawGear)
  platform(c)
  steps(c)
  arrows(c)
  FoundryWall.draw(c, drawGear)
  lamps(c)
end

local function draw(c) drawRoom(c, GymGears.draw) end

-- The packed colours of the room, with `drawGear(canvas, gear)` for its gears.
function FoundryFloor.pixels(drawGear)
  local room = GymRoom.new(FoundryFloor.FLOOR)
  drawRoom(room, drawGear)
  return room.pixels
end

-- `pieces`: those of src/Furniture.lua.
function FoundryFloor.add(pieces)
  pieces.foundry = GymRoom.piece(FoundryFloor.FLOOR, draw)
  return pieces
end

return FoundryFloor
