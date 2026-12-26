-- The puzzle of a chamber of the RUINS OF ALPH: a picture in sixteen pieces,
-- which lie around the square they belong in.  One is held at a time, and put
-- where there is room or in exchange for another.  How it is seen and played
-- is in src/RuinPuzzleScreen.lua.
local RuinPuzzle = {}
RuinPuzzle.__index = RuinPuzzle

local SIDE, PIECES = 6, 16 -- cells of the whole, with the edge around it
RuinPuzzle.SIDE = SIDE

local function at(x, y) return y * SIDE + x end

local function isInside(x, y) return x > 0 and y > 0 and x < SIDE - 1 and y < SIDE - 1 end
RuinPuzzle.isInside = isInside

-- The cell of a piece in the whole picture, and the piece of a cell.
function RuinPuzzle.homeOf(piece) return (piece - 1) % 4 + 1, math.floor((piece - 1) / 4) + 1 end

local function edge()
  local out = {}
  for y = 0, SIDE - 1 do
    for x = 0, SIDE - 1 do
      if not isInside(x, y) then out[#out + 1] = at(x, y) end
    end
  end
  return out
end

-- `random(a, b)`: as math.random.
function RuinPuzzle.new(random)
  local self, places = setmetatable({ cells = {}, x = 1, y = 1 }, RuinPuzzle), edge()
  for piece = 1, PIECES do self.cells[table.remove(places, random(1, #places))] = piece end
  return self
end

function RuinPuzzle:pieceAt(x, y) return self.cells[at(x, y)] end

-- Whether there was where to go.
function RuinPuzzle:move(dx, dy)
  local x, y = self.x + dx, self.y + dy
  if x < 0 or y < 0 or x >= SIDE or y >= SIDE then return false end
  self.x, self.y = x, y
  return true
end

-- Takes the piece under the hand, and leaves the one it held.  Whether there
-- was any.
function RuinPuzzle:touch()
  local here = at(self.x, self.y)
  if not self.held and not self.cells[here] then return false end
  self.held, self.cells[here] = self.cells[here], self.held
  return true
end

function RuinPuzzle:isDone()
  if self.held then return false end
  for piece = 1, PIECES do
    if self:pieceAt(RuinPuzzle.homeOf(piece)) ~= piece then return false end
  end
  return true
end

return RuinPuzzle
