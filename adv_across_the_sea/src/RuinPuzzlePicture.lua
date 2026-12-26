-- How the puzzle of the RUINS OF ALPH looks (src/RuinPuzzleScreen.lua): a wall
-- of yellow bricks with a hollow in it, and sixteen slabs of stone with a
-- POKéMON etched across them.  Its picture is the one the player's own import
-- has, cut in the stone here and kept nowhere.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local RuinLetters = require(folder .. "RuinLetters")
local RuinPuzzle = require(folder .. "RuinPuzzle")

local RuinPuzzlePicture = {}
RuinPuzzlePicture.__index = RuinPuzzlePicture

local WIDTH, HEIGHT, PIECE, FULL = 240, 160, 24, 64
local LEFT, TOP = 48, 8 -- of the square of cells
local WHOLE = PIECE * 4
local INK = { 66, 57, 74 }
local BRICK = { { 247, 231, 148 }, { 222, 206, 107 }, { 189, 165, 74 }, { 148, 123, 57 } }
local FLOOR = { { 132, 115, 90 }, { 107, 90, 74 }, { 82, 66, 66 } }
local STONE = { { 239, 239, 231 }, { 206, 206, 198 }, { 173, 173, 173 }, { 132, 132, 140 }, { 90, 90, 107 } }
local HAND = { { 255, 255, 255 }, { 231, 66, 57 } }
-- What share of a picture is darker than each tone of what is etched, so that
-- a dark POKéMON is seen as well as a light one.
local SHARES = { 0.72, 0.4, 0.14 }
local EDGE = 6 -- pixels of stone around what is etched
local WORDS = { "UNOWN", "ALPH" } -- on both sides

-- The front of a species as { light, seen } by y * FULL + x.
local function read(front)
  local g, canvas = love.graphics, love.graphics.newCanvas(FULL, FULL)
  g.push("all")
  g.reset()
  g.setCanvas(canvas)
  g.clear(0, 0, 0, 0)
  if front then g.draw(front.image, g.newQuad(0, 0, FULL, FULL, front.image:getDimensions()), 0, 0) end
  g.pop()
  local data, out = canvas:newImageData(), {}
  for y = 0, FULL - 1 do
    for x = 0, FULL - 1 do
      local r, green, b, a = data:getPixel(x, y)
      if a > 0.5 then out[y * FULL + x] = r * 0.3 + green * 0.59 + b * 0.11 end
    end
  end
  return out
end

-- The box round what is drawn of it: left, top and the longer side.
local function boxOf(light)
  local left, top, right, bottom = FULL, FULL, 0, 0
  for at in pairs(light) do
    local x, y = at % FULL, math.floor(at / FULL)
    left, right = math.min(left, x), math.max(right, x)
    top, bottom = math.min(top, y), math.max(bottom, y)
  end
  local side = math.max(right - left, bottom - top, 1) + 1
  return (left + right + 1 - side) / 2, (top + bottom + 1 - side) / 2, side
end

-- Grown to fill the slabs, but for `edge` pixels: the light at each of theirs.
local function grown(light, edge)
  local left, top, side = boxOf(light)
  local scale = side / (WHOLE - edge * 2)
  return function(x, y)
    local column, line = math.floor(left + (x - edge + 0.5) * scale), math.floor(top + (y - edge + 0.5) * scale)
    if column < 0 or line < 0 or column >= FULL or line >= FULL then return nil end
    return light[line * FULL + column]
  end
end

-- The light from which on each tone begins.
local function tonesOf(light)
  local all, out = {}, {}
  for _, value in pairs(light) do all[#all + 1] = value end
  table.sort(all)
  for i, share in ipairs(SHARES) do out[i] = all[math.max(1, math.ceil(#all * share))] or 0 end
  return out
end

-- A line cut all around, with a square in each corner: no two of the slabs
-- are alike, even with nothing else on them.
local function isFrame(x, y)
  local far = math.min(x, y, WHOLE - 1 - x, WHOLE - 1 - y)
  local across, down = math.min(x, WHOLE - 1 - x), math.min(y, WHOLE - 1 - y)
  if across < 10 and down < 10 then
    local near, away = math.min(across, down), math.max(across, down)
    return near >= 3 and away <= 8 and (near == 3 or away == 8)
  end
  return far == 3 and (x + y) % 12 ~= 0
end

-- The tone of the stone at a pixel: a groove around what is etched, lit on its
-- far side, and what is in it by its light.
local function etched(lightAt, tones, x, y)
  local here = lightAt(x, y)
  if here then
    local isInside = lightAt(x - 1, y) and lightAt(x + 1, y) and lightAt(x, y - 1) and lightAt(x, y + 1)
    if not isInside then return STONE[5] end
    return here > tones[1] and STONE[1] or here > tones[2] and STONE[3] or here > tones[3] and STONE[4] or STONE[5]
  end
  if lightAt(x - 1, y - 1) or lightAt(x, y - 1) then return STONE[1] end
  if isFrame(x, y) then return STONE[4] end
  return Pixels.chance(x, y, 5) > 0.94 and STONE[3] or STONE[2]
end

-- The light on two sides of a slab, and the shade on the others.
local function bevel(x, y)
  local column, line = x % PIECE, y % PIECE
  if column == 0 or line == 0 or column == PIECE - 1 or line == PIECE - 1 then return INK end
  if line == 1 or column == 1 then return STONE[1] end
  if line == PIECE - 2 or column == PIECE - 2 then return STONE[4] end
end

local function slabs(light)
  local lightAt, tones = grown(light, EDGE), tonesOf(light)
  return Pixels.image(WHOLE, WHOLE, function(c)
    for y = 0, WHOLE - 1 do
      for x = 0, WHOLE - 1 do c:dot(bevel(x, y) or etched(lightAt, tones, x, y), x, y) end
    end
  end)
end

local function brick(c, x, y, wide)
  c:box(BRICK[4], x, y, wide, 16)
  c:box(BRICK[2], x, y, wide - 1, 15)
  c:box(BRICK[1], x, y, wide - 1, 1)
  c:box(BRICK[1], x, y, 1, 15)
  c:box(BRICK[3], x + 1, y + 13, wide - 2, 2)
  for i = 1, 4 do
    local dot = Pixels.chance(x, y, i)
    c:dot(BRICK[3], x + 2 + math.floor(dot * (wide - 4)), y + 2 + i * 2)
  end
end

local function letter(c, name, x, y)
  for line, row in ipairs(RuinLetters[name]) do
    for column = 1, #row do
      if row:sub(column, column) == "#" then
        c:box(BRICK[1], x + column * 2 - 1, y + line * 2 - 1, 2, 2)
      end
    end
  end
  for line, row in ipairs(RuinLetters[name]) do
    for column = 1, #row do
      if row:sub(column, column) == "#" then c:box(BRICK[4], x + column * 2 - 2, y + line * 2 - 2, 2, 2) end
    end
  end
end

-- The hollow, deeper in the middle, where the pieces go.
local function hollow(c)
  local wide = PIECE * RuinPuzzle.SIDE
  c:box(INK, LEFT - 3, TOP - 3, wide + 6, wide + 6)
  c:box(BRICK[3], LEFT - 2, TOP - 2, wide + 4, wide + 4)
  c:box(INK, LEFT - 1, TOP - 1, wide + 2, wide + 2)
  for y = 0, wide - 1 do
    for x = 0, wide - 1 do
      c:dot(Pixels.chance(x, y, 3) > 0.93 and FLOOR[2] or FLOOR[1], LEFT + x, TOP + y)
    end
  end
  local left, top = LEFT + PIECE, TOP + PIECE
  c:box(INK, left - 1, top - 1, WHOLE + 2, WHOLE + 2)
  c:box(FLOOR[3], left, top, WHOLE, WHOLE)
  for step = 1, 3 do
    c:box(FLOOR[2], left + step * PIECE, top, 1, WHOLE)
    c:box(FLOOR[2], left, top + step * PIECE, WHOLE, 1)
  end
end

local function wall()
  return Pixels.image(WIDTH, HEIGHT, function(c)
    for y = 0, HEIGHT - 1, 16 do
      for x = y / 16 % 2 * -16, WIDTH - 1, 32 do brick(c, x, y, 32) end
    end
    for side, word in ipairs(WORDS) do
      local step = math.floor(HEIGHT / #word)
      for i = 1, #word do
        letter(c, word:sub(i, i), side == 1 and 13 or 209, (i - 1) * step + math.floor((step - 18) / 2))
      end
    end
    hollow(c)
  end)
end

function RuinPuzzlePicture.new(engine, species)
  local self = setmetatable({ wall = wall(), slabs = slabs(read(engine.Pokemon.frontPic(species))), quads = {} },
    RuinPuzzlePicture)
  for piece = 1, 16 do
    local x, y = RuinPuzzle.homeOf(piece)
    self.quads[piece] = love.graphics.newQuad((x - 1) * PIECE, (y - 1) * PIECE, PIECE, PIECE, WHOLE, WHOLE)
  end
  return self
end

function RuinPuzzlePicture:piece(piece, x, y, lifted)
  local g = love.graphics
  if lifted then
    g.setColor(0, 0, 0, 0.35)
    g.rectangle("fill", x + 3, y + 4, PIECE, PIECE)
    x, y = x - 1, y - 2
  end
  g.setColor(1, 1, 1, 1)
  g.draw(self.slabs, self.quads[piece], x, y)
end

-- Four corners around the cell of the hand, that open and close.
function RuinPuzzlePicture.hand(x, y, ticks)
  local g, far = love.graphics, ticks % 40 < 20 and 1 or 0
  for tone, by in ipairs({ 1, 0 }) do
    local rgb = HAND[3 - tone]
    g.setColor(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
    for _, corner in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
      local left = x + corner[1] * (PIECE - 2) + (corner[1] * 2 - 1) * (far + by)
      local top = y + corner[2] * (PIECE - 2) + (corner[2] * 2 - 1) * (far + by)
      g.rectangle("fill", left - corner[1] * 5, top, 7, 2)
      g.rectangle("fill", left, top - corner[2] * 5, 2, 7)
    end
  end
end

-- `shine`: the frames since it is done, or 0.
function RuinPuzzlePicture:draw(puzzle, ticks, shine)
  local g = love.graphics
  g.setColor(1, 1, 1, 1)
  g.draw(self.wall, 0, 0)
  for y = 0, RuinPuzzle.SIDE - 1 do
    for x = 0, RuinPuzzle.SIDE - 1 do
      local piece = puzzle:pieceAt(x, y)
      if piece then self:piece(piece, LEFT + x * PIECE, TOP + y * PIECE) end
    end
  end
  if shine > 0 then
    g.setColor(1, 0.96, 0.7, 0.55 * math.max(0, math.sin(shine * math.pi / 36)) * math.max(0, 1 - shine / 110))
    return g.rectangle("fill", LEFT + PIECE, TOP + PIECE, WHOLE, WHOLE)
  end
  local x, y = LEFT + puzzle.x * PIECE, TOP + puzzle.y * PIECE
  if puzzle.held then self:piece(puzzle.held, x, y, true) end
  RuinPuzzlePicture.hand(x, y, ticks)
end

return RuinPuzzlePicture
