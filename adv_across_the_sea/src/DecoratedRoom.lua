-- The floor and the walls of a room of ours with the player's decorations on
-- them.  Emerald's are blocks of its SECRET BASES, with their floor of rock:
-- here a cell with something on it is one more block of the room, painted with
-- the cell as it is and the piece over it.
--
-- `decor`, in the place, says where they go, a letter for each cell:
--
--   f  floor      w  wall, for posters and what stands against it
--   k  floor to be kept free: before a door or the PC
local folder = (...):gsub("[^.]+$", "")
local RoomPainter = require(folder .. "RoomPainter")

local DecoratedRoom = {}
DecoratedRoom.__index = DecoratedRoom

local CELL = 16
local WHAT = { f = "NORMAL", w = "SECRET_BASE_NORTH_WALL", k = "SECRET_BASE_TRAINER_SPOT",
  ["."] = "SECRET_BASE_IMPASSABLE" }
-- What a balloon, a ball of mud and a door turn into: the pictures after
-- theirs, ready from the start.
local CHANGES = { SECRET_BASE_BALLOON = { 1, 2, 3 } }

-- Blocks that are there from the start, blank, for what will be put: these for
-- each cell, as a balloon is four.  SuperVoxel69 keeps paint of its own after a
-- room's last block, and looks for it there later on.
local SPARE = 2

-- `blocks`: src/RoomBlocks.lua, of `place`; `pair`: its name in the engine;
-- `pieces`: src/PieceSheet.lua; `engine`: Behaviors, Decorations,
-- Interactions and Tiles; `forget()`: what was painted is painted again.
-- `partOf()`: the part of the day (src/HomeHours.lua), nil for always day.
function DecoratedRoom.new(place, blocks, pair, pieces, engine, forget, partOf)
  local self = setmetatable({ place = place, blocks = blocks, pair = pair, pieces = pieces, engine = engine,
    forget = forget, partOf = partOf or function() end, settles = true, own = #blocks.list,
    tiles = {}, numbers = {}, free = {} }, DecoratedRoom)
  self:mark()
  self:spare()
  function blocks.painter(_, tiles)
    self.room = self.room or RoomPainter.new(blocks, tiles)
    return self
  end
  return self
end

-- The first ones are used first.
function DecoratedRoom:spare()
  local room = self.place.room
  for id = self.own + SPARE * room.width * room.height, self.own + 1, -1 do
    self.blocks.list[id] = { behavior = 0, isSpare = true }
    self.free[#self.free + 1] = id
  end
end

local function key(x, y) return y * 256 + x end

function DecoratedRoom:letter(x, y)
  local row = self.place.decor[y + 1] or ""
  return row:sub(x + 1, x + 1)
end

-- What each cell tells Emerald's rules.
function DecoratedRoom:mark()
  for _, block in ipairs(self.blocks.list) do
    local what = block.cell and block.behavior == 0 and WHAT[self:letter(block.cell.x, block.cell.y)]
    if what then block.behavior = self.engine.Behaviors.id(what) end
  end
end

-- The number of a new block of the room, or of one that nothing uses.
function DecoratedRoom:add(x, y, tile, behavior)
  local id = table.remove(self.free) or #self.blocks.list + 1
  self.blocks.list[id] = { behavior = behavior, cell = { x = x, y = y }, tile = tile }
  self.engine.Interactions.behaviors[self.pair][id] = behavior
  if self.engine.Interactions.layers then self.engine.Interactions.layers[self.pair][id] = 0 end
  self.numbers[key(x, y)][tile] = id
  self.isOld = true
end

-- Against a wall the engine asks for the same picture with a wall of rock
-- behind, which is the block after it.
function DecoratedRoom:bare(x, y, tile)
  local decor = self.engine.Decorations
  local isTop = self:letter(x, y) == "w" and decor.layerType(tile) == 0
  return isTop and tile - 1 or tile
end

-- The number of the cell's block with a piece's `tile` on it.
function DecoratedRoom:put(x, y, tile)
  tile = self:bare(x, y, tile)
  local at, decor = key(x, y), self.engine.Decorations
  self.tiles[at], self.numbers[at] = tile, self.numbers[at] or {}
  if self.numbers[at][tile] then return self.numbers[at][tile] end
  self:add(x, y, tile, decor.tileBehavior(tile))
  for name, more in pairs(CHANGES) do
    if decor.isBeh(decor.tileBehavior(tile), name) then
      for _, step in ipairs(more) do self:add(x, y, tile + step, decor.tileBehavior(tile + step)) end
    end
  end
  return self.numbers[at][tile]
end

function DecoratedRoom:clear(x, y)
  local at = key(x, y)
  for _, id in pairs(self.numbers[at] or {}) do self.free[#self.free + 1] = id end
  self.tiles[at], self.numbers[at] = nil, nil
end

function DecoratedRoom:empty()
  for at in pairs(self.numbers) do self:clear(at % 256, math.floor(at / 256)) end
end

-- What stands there, as the engine counts it.
function DecoratedRoom:tileAt(x, y) return self.tiles[key(x, y)] end

-- Before its pictures are used: in another part of the day, they are others.
function DecoratedRoom:watch()
  local part = self.partOf()
  if part == self.blocks.part then return end
  self.blocks.part, self.room, self.isOld = part, nil, true
  self:refresh()
end

-- The engine's pictures of the room, when there is something new on them.
function DecoratedRoom:refresh()
  if not self.isOld then return end
  self.isOld = false
  self.forget()
  self.engine.Tiles._pairs[self.pair] = nil
end

local function over(below, piece)
  for at, color in pairs(piece) do below[at] = color end
end

function DecoratedRoom:paint(block)
  if block.isSpare then return {}, {} end
  local under, top = self.room:paint(block)
  if block.tile then
    local low, high = self.pieces:layers(block.tile)
    local lit = self.room.lit
    if lit then
      local left, down = block.cell.x * CELL, block.cell.y * CELL
      low, high = lit:on(low, left, down), lit:on(high, left, down)
    end
    over(under, low)
    over(top, high)
  end
  return under, top
end

-- Nothing sways in these rooms (src/BlockFiles.lua asks).
function DecoratedRoom.frames() return 0 end
function DecoratedRoom.sways() return false end

return DecoratedRoom
