-- The blocks of a room of ours: one for each of its cells, and a black one
-- for what is seen around it and far from its floors.  It answers as src/MapBlocks.lua does.
--
-- An inside is a place with a `room` in place of a grid of letters:
--
--   room    { walls = <in src/Furniture.lua>, width, height }, in cells: the
--           first two rows are wall; `tint` changes the colours of its walls
--           and its floor (src/RoomPainter.lua)
--   room    { plan = <rows of letters>, walls = <in Furniture.plans> } is one
--           of several rooms (src/PlanWalls.lua)
--   gates   what closes a way for a time (src/RoomGates.lua)
--   things  its furniture: { "<name in src/Furniture.lua>", x, y }, the cell
--           of its upper left corner, counted from 0
--
-- A row more below shows the end of the mat.
local folder = (...):gsub("[^.]+$", "")
local Doorways = require(folder .. "Doorways")
local Furniture = require(folder .. "Furniture")
local PlanWalls = require(folder .. "PlanWalls")
local RoomGates = require(folder .. "RoomGates")
local RoomPainter = require(folder .. "RoomPainter")

local RoomBlocks = {}
RoomBlocks.__index = RoomBlocks

local WALK, SOLID, LAND = 0, 7, 3 -- as in src/MapGrid.lua
local COUNTER = 0x90 -- collision_std.lua: who is behind it is talked to
local WALL = 2 -- rows of cells that are not walked
local BORDER = 2
local DARK = 3 -- cells from a floor to where nothing is seen
-- What a letter of a piece's `solid` makes of a cell.
local SOLIDS = { ["#"] = true, c = "counter", p = "pc", i = 0x23, -- MB_ICE
  v = "v", ["<"] = "<", [">"] = ">" }
-- Those to hop over, as the letters of src/MapGrid.lua.
local LEDGES = { v = { coll = 0xA3, behavior = 0x3B, elev = 0 }, ["<"] = { coll = 0xA1, behavior = 0x39, elev = 0 },
  [">"] = { coll = 0xA0, behavior = 0x38, elev = 0 } }
local PC = { coll = SOLID, behavior = 0x83, elev = LAND } -- MB_PC

-- Whether nobody walks a cell before there is any furniture.
local function isWall(room, x, y)
  if room.plan then return not PlanWalls.isFloor(room.plan, x, y) end
  return y < WALL or y == room.height
end

function RoomBlocks.new(place)
  local width, height = RoomGates.size(place.room)
  local self = setmetatable({ place = place, grid = { place = place, width = width, height = height },
    list = {}, numbers = {}, solids = {}, gates = RoomGates.of(place) }, RoomBlocks)
  for y = 0, height - 1 do
    for x = 0, width - 1 do
      if isWall(place.room, x, y) then self.solids[y * width + x] = true end
    end
  end
  for _, row in ipairs(place.things) do self:stand(assert(Furniture.pieces[row[1]], row[1]), row[2], row[3]) end
  Doorways.put(place, width, self.solids)
  self:number(width, height)
  return self
end

-- Which cells are far from any floor of a plan: the engine has room for 1024
-- blocks, so the dark ones share the last.
local function isDark(room, x, y)
  if not room.plan then return false end
  for line = y - DARK, y + DARK do
    for column = x - DARK, x + DARK do
      if PlanWalls.isInside(room.plan, column, line) then return false end
    end
  end
  return true
end

-- The blocks, in the order of the cells, and then those of the gates.
function RoomBlocks:number(width, height)
  local list, numbers = self.list, self.numbers
  for at = 0, width * height - 1 do
    local x, y = at % width, math.floor(at / width)
    if not isDark(self.place.room, x, y) then
      list[#list + 1] = { behavior = self:cell(x, y).behavior, cell = { x = x, y = y } }
      numbers[at + 1] = #list
    end
  end
  for _, gate in ipairs(self.gates) do
    for _, cell in ipairs(gate.cells) do
      list[#list + 1] = { behavior = 0, cell = { x = cell[1], y = cell[2] }, shut = true }
      cell.shut, cell.open = #list, numbers[cell[2] * width + cell[1] + 1]
    end
  end
  list[#list + 1] = { behavior = 0 }
  self.black = #list
  for at = 1, width * height do numbers[at] = numbers[at] or self.black end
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
  if LEDGES[taken] then return LEDGES[taken] end
  if taken == "pc" then return PC end
  local coll = taken == true and SOLID or taken == "counter" and COUNTER or WALK
  return { coll = coll, elev = LAND, behavior = tonumber(taken) or 0 }
end

-- As the engine keeps a map's blocks once read (native_pack.lua,
-- decodeMidLayout).
function RoomBlocks:layout()
  local width, height, cells = self.grid.width, self.grid.height, {}
  for at = 0, width * height - 1 do
    local cell = self:cell(at % width, math.floor(at / width))
    cells[at + 1] = { mid = self.numbers[at + 1], coll = cell.coll, elev = cell.elev }
  end
  local black = self.black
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
