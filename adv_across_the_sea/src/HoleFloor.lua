-- A room without a ground below what is walked, written in rows of letters.
-- Its empty cells have a colour of their own, which src/DeepMaps.lua makes
-- see-through to draw there what is behind.  Who steps on one falls
-- (src/DeepFall.lua).
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")

local HoleFloor = {}
HoleFloor.__index = HoleFloor

local CELL = 16
local NEAR = { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }

-- What a pixel with nothing is painted with, a black no other thing has: the
-- engine keeps no see-through ones.
HoleFloor.COLOR = 1024
HoleFloor.RGB = { 0, 0, 8 }
HoleFloor.EMPTY = "o" -- the letter of a cell with nothing

-- `walked`: the letters one can stand on; `except`: the cells with nothing
-- that nobody can step on, as "x,y", or "all".
function HoleFloor.new(rows, walked, except)
  local isWalked, isShut = {}, {}
  for letter in walked:gmatch(".") do isWalked[letter] = true end
  for _, cell in ipairs(except ~= "all" and except or {}) do isShut[cell] = true end
  return setmetatable({ rows = rows, isWalked = isWalked, isShut = isShut,
    isSafe = except == "all", wide = #rows[1] * CELL,
    high = #rows * CELL }, HoleFloor)
end

function HoleFloor:letter(x, y)
  local row = self.rows[y + 1]
  return row and x >= 0 and row:sub(x + 1, x + 1) or ""
end

function HoleFloor:isHole(x, y)
  if self.isSafe or self:letter(x, y) ~= HoleFloor.EMPTY or self.isShut[x .. "," .. y] then return false end
  for _, way in ipairs(NEAR) do
    if self.isWalked[self:letter(x + way[1], y + way[2])] then return true end
  end
  return false
end

-- Calls `each(x, y, letter)` for every cell.
function HoleFloor:cells(each)
  for y, row in ipairs(self.rows) do
    for x = 0, #row - 1 do each(x, y - 1, row:sub(x + 1, x + 1)) end
  end
end

-- Every cell with nothing that is one step from where one walks: there the
-- player falls.
function HoleFloor:falls()
  local out = {}
  self:cells(function(x, y)
    if self:isHole(x, y) then out[#out + 1] = { x, y } end
  end)
  return out
end

-- As src/Furniture.lua wants them.
function HoleFloor:solids()
  local out = {}
  self:cells(function(x, y, letter)
    local isOpen = self.isWalked[letter] or self:isHole(x, y)
    out[y + 1] = (out[y + 1] or "") .. (isOpen and "." or "#")
  end)
  return out
end

-- One picture of the whole room, by `draw(canvas)`.
function HoleFloor:picture(draw)
  local picture = Picture.draw(self.wide, self.high, draw)
  for spot = 0, self.wide * self.high - 1 do
    picture.pixels[spot] = picture.pixels[spot] or HoleFloor.COLOR
  end
  return picture
end

function HoleFloor:piece(draw)
  return { draw = function() return self:picture(draw) end, high = #self.rows, flat = true, worn = true,
    solid = self:solids() }
end

return HoleFloor
