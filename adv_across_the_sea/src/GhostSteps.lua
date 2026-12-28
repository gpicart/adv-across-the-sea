-- Ecruteak's GYM: the way over the dark is not seen, but each of its tiles
-- lights up under who steps on it, and goes out behind in a few steps, as the
-- games of the Game Boy Advance blend one thing into another.  Where it goes
-- is told by the sparks: one shines now and then on each of its tiles, and
-- nowhere else.
local folder = (...):gsub("[^.]+$", "")
local GhostFloor = require(folder .. "GhostFloor")
local Pixels = require(folder .. "Pixels")

local GhostSteps = {}

local CELL = 16
local WAY, HIDDEN, FLOORS = "p", "pq", "Ix" -- letters of src/GhostFloor.lua
local FRONT = 8 -- lines of a floor's front, which hangs over the cell below

local TONES = { k = { 74, 41, 123 }, l = { 165, 222, 255 }, a = { 140, 90, 214 }, b = { 115, 66, 189 },
  c = { 206, 148, 247 }, w = { 255, 239, 255 }, d = { 90, 49, 156 } }
-- The same when it has just been stepped on.
local BRIGHT = { k = { 115, 74, 189 }, l = { 255, 255, 255 }, a = { 206, 165, 255 }, b = { 181, 132, 247 },
  c = { 239, 214, 255 }, w = { 255, 255, 255 }, d = { 140, 90, 214 } }
local TILE = {
  "................", ".kkkkkkkkkkkkkk.", ".kllllllllllllk.", ".klaaaaaaaaaadk.", ".klaaaaccaaaadk.",
  ".klaaaccccaaadk.", ".klaaccbbccaadk.", ".klaccbwwbccadk.", ".klaccbwwbccadk.", ".klbbccbbccbbdk.",
  ".klbbbccccbbbdk.", ".klbbbbccbbbbdk.", ".klbbbbbbbbbbdk.", ".kddddddddddddk.", ".kkkkkkkkkkkkkk.",
  "................" }

-- Until when each is seen, in seconds, and how much of it.
local FADE = { { 0.1, 1, isBright = true }, { 1.1, 1 }, { 1.4, 13 / 16 }, { 1.7, 10 / 16 }, { 2, 7 / 16 },
  { 2.3, 4 / 16 }, { 2.6, 2 / 16 } }

local GOLD = { w = { 255, 255, 255 }, g = { 255, 239, 148 }, o = { 239, 173, 82 } }
local SPARKS = {
  { ".......", ".......", "...o...", "..ogo..", "...o...", ".......", "......." },
  { ".......", "...o...", "...g...", ".ogwgo.", "...g...", "...o...", "......." },
  { "...o...", "...g...", "..ogo..", "oggwggo", "..ogo..", "...g...", "...o..." },
}
local TWINKLE = { 1, 2, 3, 3, 2, 3, 2, 1 } -- a spark's pictures, one after another
local BEAT, REST = 0.12, 3.2 -- seconds of each, and from one spark to the next
local SPREAD = 1.13 -- how much later the next tile's is, in seconds

-- How a tile is seen so long after the step; nil when it has gone out.
function GhostSteps.stage(since)
  for _, stage in ipairs(FADE) do
    if since < stage[1] then return stage end
  end
end

-- Which of its pictures the spark of the way's tile number `i` shows, if any.
function GhostSteps.spark(i, time) return TWINKLE[math.floor((time + i * SPREAD) % REST / BEAT) + 1] end

-- The tiles of the way, from the first row down.
function GhostSteps.way()
  local out = {}
  GhostFloor.FLOOR:cells(function(x, y, letter)
    if letter == WAY then out[#out + 1] = { x = x, y = y, key = x .. "," .. y } end
  end)
  return out
end

local function picture(rows, tones)
  return Pixels.image(#rows[1], #rows, function(c) c:stamp(rows, tones, 0, 0) end)
end

local art

local function load()
  art = { tile = picture(TILE, TONES), bright = picture(TILE, BRIGHT), sparks = {},
    whole = love.graphics.newQuad(0, 0, CELL, CELL, CELL, CELL),
    under = love.graphics.newQuad(0, FRONT, CELL, CELL - FRONT, CELL, CELL) }
  for i, rows in ipairs(SPARKS) do art.sparks[i] = picture(rows, GOLD) end
end

local function isUnderFloor(cell)
  local above = GhostFloor.FLOOR:letter(cell.x, cell.y - 1)
  return above ~= "" and FLOORS:find(above, 1, true) ~= nil
end

local function drawTile(step, stage, camX, camY)
  local isUnder = isUnderFloor(step)
  love.graphics.setColor(1, 1, 1, stage[2])
  love.graphics.draw(stage.isBright and art.bright or art.tile, isUnder and art.under or art.whole,
    step.x * CELL - camX, step.y * CELL + (isUnder and FRONT or 0) - camY)
end

-- The sparks of the tiles that are not lit.
local function drawSparks(way, lit, time, camX, camY)
  love.graphics.setColor(1, 1, 1, 1)
  for i, cell in ipairs(way) do
    local frame = not lit[cell.key] and GhostSteps.spark(i, time)
    if frame then
      local top = isUnderFloor(cell) and FRONT or 4
      love.graphics.draw(art.sparks[frame], cell.x * CELL + 4 - camX, cell.y * CELL + top - camY)
    end
  end
end

-- What is lit: by cell, { x, y, at (when it was stepped on), left (when it was
-- last stood on) }.
local Trail = {}
Trail.__index = Trail

function GhostSteps.trail() return setmetatable({ steps = {} }, Trail) end

-- The player is at a cell of the room.
function Trail:look(x, y, time)
  local key = x .. "," .. y
  if key ~= self.last then self.last, self.since = key, time end
  local letter = GhostFloor.FLOOR:letter(x, y)
  if letter == "" or not HIDDEN:find(letter, 1, true) then return end
  self.steps[key] = { x = x, y = y, at = self.since, left = time }
end

-- Calls `each(step, stage)` for the tiles that are seen, and forgets the rest.
function Trail:lit(time, each)
  for key, step in pairs(self.steps) do
    local isNew = time - step.at < FADE[1][1]
    local stage = isNew and FADE[1] or GhostSteps.stage(time - step.left + FADE[1][1])
    if stage then each(step, stage) else self.steps[key] = nil end
  end
end

-- `engine`: FieldSheets, whose things are drawn on the ground and under the
-- people, Map and Player.
function GhostSteps.install(engine, map)
  local behind, trail, way = engine.FieldSheets.drawBehind, GhostSteps.trail(), GhostSteps.way()
  function engine.FieldSheets.drawBehind(camX, camY)
    if engine.Map.current == map then
      if not art then load() end
      local time = love.timer.getTime()
      trail:look(engine.Player.cellX, engine.Player.cellY, time)
      trail:lit(time, function(step, stage) drawTile(step, stage, camX or 0, camY or 0) end)
      drawSparks(way, trail.steps, time, camX or 0, camY or 0)
    end
    return behind(camX, camY)
  end
end

return GhostSteps
