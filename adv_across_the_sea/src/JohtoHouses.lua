-- Johto's own buildings, each a picture to stand on a map (src/MapThings.lua).
-- Their shapes follow HeartGold and SoulSilver, and every line is drawn anew.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local RoofSkins = require(folder .. "RoofSkins")
local SolidParts = require(folder .. "SolidParts")

local JohtoHouses = {}

-- Plaster and a roof of the sea's blue, for a port; canes under straw, for an
-- island; and boards under red, for a farm.
local PLASTER = { { 247, 247, 239 }, { 222, 214, 206 }, { 231, 231, 222 }, { 165, 156, 165 } }
local SEA = { { 173, 214, 255 }, { 115, 173, 239 }, { 82, 132, 214 }, { 57, 99, 173 }, { 41, 66, 132 } }
local CANES = { { 231, 206, 140 }, { 189, 148, 90 }, { 206, 173, 107 }, { 140, 99, 57 } }
local STRAW = { { 255, 247, 198 }, { 239, 222, 148 },
  { 222, 198, 123 }, { 189, 156, 82 }, { 148, 115, 57 }, { 107, 82, 49 } }
local FARM = { { 255, 173, 140 }, { 239, 123, 90 }, { 206, 82, 66 }, { 165, 57, 57 }, { 115, 41, 49 } }

-- The town of the ninja: dark tiles over boards of mahogany.
local TILES = { { 189, 148, 181 }, { 140, 99, 140 }, { 107, 74, 115 }, { 82, 49, 90 }, { 49, 33, 66 } }
local MAHOGANY = { { 206, 140, 107 }, { 156, 82, 66 }, { 181, 115, 82 }, { 115, 57, 49 } }
local CLOTH = { { 90, 123, 189 }, { 57, 82, 148 }, { 41, 57, 107 } }

-- Blackthorn's, among the mountains: walls of stone under slate.
local SLATE = { { 189, 206, 230 }, { 140, 156, 198 }, { 107, 123, 173 }, { 74, 82, 132 }, { 49, 57, 99 } }
local BLOCKS = { { 239, 239, 247 }, { 189, 189, 206 }, { 214, 214, 222 }, { 132, 132, 156 } }

local INK, GRAY, WHITE = Parts.INK, Parts.GRAY, Parts.WHITE
local WOOD = { { 247, 222, 173 }, { 206, 165, 107 }, { 230, 197, 140 }, { 165, 123, 82 } }
local LOGS = { { 239, 206, 148 }, { 214, 173, 115 }, { 181, 132, 82 }, { 140, 99, 66 } }
local SIDING = { { 239, 247, 230 }, { 181, 197, 181 }, { 214, 222, 206 }, { 140, 156, 148 } }
local GREEN = { { 156, 230, 181 }, { 99, 197, 148 }, { 58, 156, 115 }, { 41, 123, 99 }, { 24, 90, 82 } }
local TEAL = { { 165, 239, 222 }, { 99, 206, 189 }, { 66, 165, 156 }, { 41, 132, 132 }, { 24, 90, 99 } }
local BLUE = { { 165, 222, 247 }, { 99, 181, 230 }, { 66, 140, 206 }, { 49, 107, 173 } }
local RED = { { 255, 165, 132 }, { 222, 99, 74 }, { 189, 66, 58 } }
local NAVY = { { 156, 206, 239 }, { 66, 140, 189 }, { 41, 99, 148 } }
local PINK = { { 255, 206, 197 }, { 239, 156, 156 }, { 214, 115, 123 }, { 173, 82, 99 }, { 132, 58, 82 } }
local OCHRE = { { 255, 222, 148 }, { 239, 181, 90 }, { 214, 140, 58 }, { 173, 99, 41 }, { 132, 66, 41 } }
local BRICK, STONE = { { 189, 123, 99 }, { 165, 90, 74 }, { 140, 66, 58 } }, { 189, 197, 222 }
local CLAY = { 222, 206, 173 }

local CABIN_WALL = { x = 5, w = 69, top = 44, foot = 70, side = 7, rise = 4, skirt = 4, shadow = 9 }
local CABIN_ROOF = { x = 0, w = 79, ridge = 4, eave = 50, side = 13, rise = 8, top = 17, bend = 1, thick = 5,
  layers = 3, base = 2 }

-- The board along the ridge, round, over the slope it darkens.
local function ridge(c, tones, x, y, w)
  c:box(tones[4], x + 2, y + 6, w - 4, 1)
  c:box(INK, x, y, w, 6)
  c:box(tones[1], x + 1, y + 1, w - 2, 2)
  c:box(tones[2], x + 1, y + 3, w - 2, 1)
  c:box(tones[4], x + 1, y + 4, w - 2, 1)
end

-- A home like most of them, its door on the second cell: `tones` are those
-- of its roof, `trim` that of its lower edge, `door` those of its door, `skin`
-- what its roof is covered with, and `walls` those of its walls; `more` draws
-- over it.
local function cabin(tones, trim, door, skin, walls, more)
  walls = walls or WOOD
  local skins, roof = SolidParts.skins(walls, trim), setmetatable({ skin = skin }, { __index = CABIN_ROOF })
  return Picture.draw(80, 72, function(c)
    SolidParts.wall(c, skins, CABIN_WALL)
    SolidParts.post(c, { walls[1], walls[2], walls[4] }, 11, 46, 4, 25)
    SolidParts.post(c, { walls[1], walls[2], walls[4] }, 64, 46, 4, 25)
    Parts.door(c, door, 17, 55, 16)
    c:box(STONE, 16, 70, 18, 1)
    Parts.window(c, 39, 55, 2, 9, 9)
    c:box(INK, 38, 64, 25, 3)
    c:box(walls[1], 39, 65, 23, 1)
    SolidParts.hipped(c, tones, roof)
    ridge(c, tones, 14, 1, 51)
    if more then more(c) end
  end)
end

function JohtoHouses.cabin() return cabin(GREEN, BLUE[3], NAVY, RoofSkins.boards) end
function JohtoHouses.pinkCabin() return cabin(PINK, BRICK[2], RED, RoofSkins.boards) end
function JohtoHouses.ochreCabin() return cabin(OCHRE, BRICK[2], RED, RoofSkins.boards) end
function JohtoHouses.portCabin() return cabin(SEA, NAVY[2], RED, RoofSkins.tiles, PLASTER) end
function JohtoHouses.islandCabin() return cabin(STRAW, CANES[4], NAVY, nil, CANES) end
function JohtoHouses.farmCabin() return cabin(FARM, BRICK[2], NAVY, RoofSkins.boards, PLASTER) end

function JohtoHouses.ninjaCabin() return cabin(TILES, MAHOGANY[4], NAVY, RoofSkins.tiles, MAHOGANY) end

-- A cloth over a door, and a paper lantern on each side.
local function shopFront(c)
  c:box(INK, 14, 51, 21, 9)
  for i = 0, 3 do
    c:box(CLOTH[i % 2 + 1], 15 + i * 5, 52, 4, 7)
    c:box(CLOTH[3], 15 + i * 5, 58, 4, 1)
  end
  c:box(WHITE, 21, 54, 7, 3)
  for _, x in ipairs({ 8, 35 }) do
    c:box(INK, x, 51, 5, 8)
    c:box(RED[2], x + 1, 52, 3, 6)
    c:box(RED[1], x + 1, 53, 1, 4)
    c:light("small", x + 1, 52, 3, 6)
  end
end

function JohtoHouses.souvenirs() return cabin(TILES, MAHOGANY[4], NAVY, RoofSkins.tiles, MAHOGANY, shopFront) end

-- The mouth of a dragon in gold over the eaves.
local MARK = { "#######", "#G###G#", "#GGGGG#", "#gGgGg#", ".#ggg#.", "..###.." }
local function mountain(c)
  c:stamp(MARK, { ["#"] = INK, G = { 255, 222, 115 }, g = { 222, 165, 57 } }, 36, 43)
end

function JohtoHouses.mountainCabin()
  return cabin(SLATE, BLOCKS[4], NAVY, RoofSkins.slates, BLOCKS, mountain)
end

-- The scholars' at the RUINS OF ALPH: an eye of UNOWN over the door, more
-- glass than in a home, and a dish on the roof that listens to the walls.
local GLASS = { { 206, 247, 255 }, { 140, 222, 247 }, { 90, 181, 230 }, { 57, 132, 198 }, { 41, 82, 148 } }
local EYE = { ".#####.", "#WWWWW#", "#WW#WW#", "#WWWWW#", ".#####.", "...#...", "..###.." }
local DISH = { "..####....", ".#LLMM##..", "#LLMMMMM#.", "#LMMMMMD#.", "#LMMMMDD#r", ".#MMMDD##.", "..#####...",
  "....#.....", "...###....", "..#####..." }

local function research(c)
  c:stamp(DISH, { ["#"] = INK, L = WHITE, M = { 214, 222, 239 }, D = { 156, 173, 206 }, r = RED[2] }, 49, 9)
  c:box(INK, 33, 40, 14, 9)
  c:box(GLASS[1], 34, 41, 12, 7)
  c:stamp(EYE, { ["#"] = INK, W = WHITE }, 37, 41)
  Parts.window(c, 37, 53, 3, 7, 10)
end

function JohtoHouses.researchCabin() return cabin(GLASS, GLASS[4], NAVY, RoofSkins.sheets, PLASTER, research) end

local HOME = { w = 80, middle = 39.5, high = 26, front = 38, slope = 36, foot = 91 }

local function awayFrom(column) return math.abs(column - HOME.middle) end
local function gable(column) return math.floor(HOME.slope * awayFrom(column) / HOME.middle + 0.5) end

local function bigRoofTone(left, away)
  local board = math.floor(away / 8)
  if math.floor(away) == 0 then return BLUE[3] end
  if math.floor(away) % 8 == 7 then
    return left and (board < 3 and BLUE[2] or BLUE[3]) or board < 2 and BLUE[3] or BLUE[4]
  end
  return left and (board < 3 and BLUE[1] or BLUE[2]) or board < 2 and BLUE[2] or BLUE[3]
end

local function bigRoof(c)
  for column = 0, HOME.w - 1 do
    local left, away = column < HOME.w / 2, awayFrom(column)
    local top = math.floor(HOME.high * (away / HOME.middle) ^ 0.9 + 0.5)
    for line = 0, 49 do
      local tone = bigRoofTone(left, away)
      if line == 0 or column == 0 or column == HOME.w - 1 then tone = left and line < 44 and GRAY or INK end
      c:dot(tone, column, top + line)
    end
  end
end

-- The wall of logs under the roof in front.
local function front(c)
  for column = 5, HOME.w - 7 do
    for line = HOME.front + gable(column) + 6, HOME.foot do
      local log = (HOME.foot - line) % 5
      local tone = log == 0 and LOGS[3] or log == 4 and LOGS[1] or LOGS[2]
      if column == 5 or column == HOME.w - 7 or line == HOME.foot then tone = INK end
      c:dot(tone, column, line)
    end
  end
  c:box(GRAY, HOME.w - 6, 72, 2, 21)
  c:box(GRAY, 6, HOME.foot + 1, HOME.w - 12, 1)
end

-- The roof in front, line by line down from its ridge.
local function porchTone(line, left, away)
  if line == 0 or line == 12 then return INK elseif line > 12 then return GRAY end
  if line == 9 then return WHITE elseif line > 9 then return left and { 206, 222, 239 } or STONE end
  local seam = math.floor(away) % 8 == 7
  return left and (seam and BLUE[3] or BLUE[2]) or seam and BLUE[4] or BLUE[3]
end

local function porch(c)
  for column = 0, HOME.w - 1 do
    local side = column == 0 or column == HOME.w - 1
    local inside = column > 6 and column < HOME.w - 8
    for line = 0, inside and 14 or 12 do
      local tone = side and INK or porchTone(line, column < HOME.w / 2, awayFrom(column))
      c:dot(tone, column, HOME.front - 8 + gable(column) + line)
    end
  end
end

-- The player's, of logs: two roofs, a balcony, and a red door on the second
-- cell.
function JohtoHouses.playersHome()
  return Picture.draw(HOME.w, 94, function(c)
    bigRoof(c)
    front(c)
    Parts.window(c, 28, 58, 2, 9, 8)
    c:box(LOGS[1], 20, 68, 40, 3)
    c:box(LOGS[4], 20, 71, 40, 1)
    for x = 23, 53, 6 do c:box(LOGS[4], x, 72, 3, 2) end
    c:box(LOGS[4], 12, 75, 56, 1)
    c:box(STONE, 12, 88, 55, 3)
    Parts.door(c, RED, 16, 77, 14)
    Parts.window(c, 41, 78, 2, 9, 9)
    Parts.post(c, LOGS, 6, 76, 15, LOGS[2])
    Parts.post(c, LOGS, HOME.w - 13, 76, 15, LOGS[2])
    porch(c)
  end)
end

local function chimney(c, x, y)
  c:box(INK, x, y, 13, 18)
  c:box(CLAY, x + 1, y + 1, 11, 9)
  c:box(INK, x + 3, y + 3, 7, 5)
  c:box(BRICK[2], x + 1, y + 10, 11, 7)
  c:box(BRICK[3], x + 1, y + 10, 11, 1)
  c:box(BRICK[3], x + 1, y + 14, 11, 1)
end

-- The stairs, on a column of cells of their own, up to the landing in front of
-- the door of Elm's home, which is in the side of the house.
local STEPS = { WOOD[1], WOOD[3], WOOD[3], WOOD[2], WOOD[4] }
local STAIRS = { x = 94, landing = 24, first = 40, foot = 85 }

local function landing(c, x, y)
  c:box(LOGS[1], x, y, 14, 16)
  for line = y + 3, y + 15, 4 do c:box(LOGS[2], x, line, 14, 1) end
  c:box(LOGS[4], x, y + 15, 14, 1)
  c:box(INK, x, y - 1, 3, 14) -- the doorway, seen from the side
  c:box(RED[2], x + 3, y - 1, 1, 14)
  c:box(RED[3], x + 5, y + 4, 6, 7) -- a mat
  c:box(RED[2], x + 6, y + 5, 4, 5)
end

local function stairs(c)
  local x, top, foot = STAIRS.x, STAIRS.landing - 7, STAIRS.foot
  c:box(GRAY, x - 3, 53, 3, foot - 52)
  c:box(INK, x, top, 18, foot + 1 - top)
  c:box(TEAL[2], x + 1, top + 1, 16, 5)
  c:box(TEAL[1], x + 1, top + 1, 16, 1)
  landing(c, x + 1, STAIRS.landing)
  for line = STAIRS.first, foot - 1 do c:box(STEPS[(line - STAIRS.first) % 5 + 1], x + 1, line, 14, 1) end
  c:box(TEAL[4], x + 14, top + 6, 1, foot - top - 6)
  c:box(TEAL[2], x + 15, top + 6, 2, foot - top - 6)
  c:box(GRAY, x - 4, foot + 1, 22, 1)
end

-- Elm's laboratory, its door on the second cell: he works below and lives
-- upstairs.
function JohtoHouses.lab()
  local roof = { w = 95, flat = 49, high = 11, deep = 42, seam = 6 }
  return Picture.draw(112, 88, function(c)
    Parts.wall(c, SIDING, 5, 0, { w = 84, inset = 5, foot = 85, roof = roof })
    c:box(BRICK[1], 6, 82, 82, 3)
    Parts.post(c, SIDING, 6, 54, 31, BRICK[1])
    Parts.post(c, SIDING, 82, 54, 31, BRICK[1])
    Parts.window(c, 16, 50, 3, 6, 9)
    Parts.window(c, 54, 50, 3, 6, 9)
    c:box(WHITE, 12, 62, 69, 2)
    c:box(GRAY, 12, 64, 69, 1)
    Parts.door(c, RED, 17, 70, 15, true)
    Parts.window(c, 50, 72, 2, 10, 10)
    Parts.awning(c, TEAL, 14, 66, 22)
    Parts.awning(c, TEAL, 47, 66, 30)
    Parts.roof(c, TEAL, 0, 0, roof)
    chimney(c, 5, 2)
    chimney(c, 5, 20)
    stairs(c)
  end)
end

return JohtoHouses
