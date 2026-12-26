-- The blocks of a room of ours: one for each of its cells, and a black one
-- for what is seen around it.  It answers as src/MapBlocks.lua does.
--
-- An inside is a place with a `room` in place of a grid of letters:
--
--   room    { walls = <in src/Furniture.lua>, width, height }, in cells: the
--           first two rows are wall; `tint` changes the colours of its walls
--           and its floor (src/RoomPainter.lua)
--   room    { plan = <rows of letters>, walls = <in Furniture.plans> } is one
--           of several rooms (src/PlanWalls.lua)
--   things  its furniture: { "<name in src/Furniture.lua>", x, y }, the cell
--           of its upper left corner, counted from 0
--
-- A row more below shows the end of the mat.
local folder = (...):gsub("[^.]+$", "")
local Doorways = require(folder .. "Doorways")
local Furniture = require(folder .. "Furniture")
local PlanWalls = require(folder .. "PlanWalls")
local RoomPainter = require(folder .. "RoomPainter")

local RoomBlocks = {}
RoomBlocks.__index = RoomBlocks

local WALK, SOLID, LAND = 0, 7, 3 -- as in src/MapGrid.lua
local WALL = 2 -- rows of cells that are not walked
local BORDER = 2
-- What a letter of a piece's `solid` makes of a cell.
local SOLIDS = { ["#"] = true, i = 0x23 } -- MB_ICE

-- Whether nobody walks a cell before there is any furniture.
local function isWall(room, x, y)
  if room.plan then return not PlanWalls.isFloor(room.plan, x, y) end
  return y < WALL or y == room.height
end

function RoomBlocks.new(place)
  local plan = place.room.plan
  local width = plan and #plan[1] or place.room.width
  local height = (plan and #plan or place.room.height) + 1
  local self = setmetatable({ place = place, grid = { place = place, width = width, height = height },
    list = {}, solids = {} }, RoomBlocks)
  for y = 0, height - 1 do
    for x = 0, width - 1 do
      if isWall(place.room, x, y) then self.solids[y * width + x] = true end
    end
  end
  for _, row in ipairs(place.things) do self:stand(assert(Furniture.pieces[row[1]], row[1]), row[2], row[3]) end
  Doorways.put(place, width, self.solids)
  for at = 0, width * height - 1 do
    local x, y = at % width, math.floor(at / width)
    self.list[at + 1] = { behavior = self:cell(x, y).behavior, cell = { x = x, y = y } }
  end
  self.list[#self.list + 1] = { behavior = 0 }
  return self
end

-- Notes on the cells a piece takes.
function RoomBlocks:stand(piece, x, y)
  for line, letters in ipairs(piece.solid or {}) do
    for column = 1, #letters do
      local taken = SOLIDS[letters:sub(column, column)]
      if taken then self.solids[(y + line - 1) * self.grid.width + x + column - 1] = taken end
    end
  end
end

-- What a cell does: { coll, elev, behavior }.
function RoomBlocks:cell(x, y)
  local taken = self.solids[y * self.grid.width + x]
  return { coll = taken == true and SOLID or WALK, elev = LAND, behavior = tonumber(taken) or 0 }
end

-- As the engine keeps a map's blocks once read (native_pack.lua,
-- decodeMidLayout).
function RoomBlocks:layout()
  local width, height, cells = self.grid.width, self.grid.height, {}
  for at = 0, width * height - 1 do
    local cell = self:cell(at % width, math.floor(at / width))
    cells[at + 1] = { mid = at + 1, coll = cell.coll, elev = cell.elev }
  end
  local black = #self.list
  return { width = width, height = height, trueWidth = width, trueHeight = height, borderWidth = BORDER,
    borderHeight = BORDER, borderMids = { black, black, black, black }, cells = cells }
end

function RoomBlocks:behaviors()
  local out = { [0] = 0 }
  for id, block in ipairs(self.list) do out[id] = block.behavior end
  return out
end

function RoomBlocks:painter(tiles) return RoomPainter.new(self, tiles) end

return RoomBlocks
