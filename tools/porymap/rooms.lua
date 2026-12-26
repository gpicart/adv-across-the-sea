-- What tools/porymap/dump.lua says of Johto's insides (src/RoomBlocks.lua):
-- each room's walls and floor as blocks of a set of its own, and its furniture
-- as things to move.
--
-- Porymap draws what stands lower on a map over the rest.  A piece that lies
-- on the floor and would hide what is on it, as a floor drawn whole or mats
-- with somebody on them, is `fixed`: it is painted with the floor.
local Rooms = {}

local CELL, SIZE = 16, 256
local LAND = 3

-- `mod(name)` gives a file of the mod's, `tiles` is src/HostTiles.lua, and
-- `rgba` turns a colour of theirs into bytes.
function Rooms.new(mod, tiles, rgba)
  return setmetatable({ pieces = mod("Furniture").pieces, RoomBlocks = mod("RoomBlocks"),
    RoomPainter = mod("RoomPainter"), tiles = tiles, rgba = rgba, sets = {}, order = {} }, { __index = Rooms })
end

local function sizeOf(piece)
  if piece.draw then return math.ceil(piece.draw().width / CELL), piece.high end
  return #piece.rows[1], #piece.rows
end

local function capital(name) return name:sub(1, 1):upper() .. name:sub(2) end

-- The furniture's names are told apart from the buildings'.
local function nameOf(piece) return "in" .. capital(piece) end

-- A piece by itself, with a row more above if it is put higher than its cells.
function Rooms:picture(name)
  local piece = self.pieces[name]
  local width, high = sizeOf(piece)
  local above = piece.lift and 1 or 0
  local painter = setmetatable({ under = {}, over = {}, width = width * CELL, height = (high + above) * CELL,
    tiles = self.tiles }, self.RoomPainter)
  painter:piece(setmetatable({ shade = false }, { __index = piece }), 0, above)
  return width, high + above, function(x, y)
    local at = y * painter.width + x
    return painter.over[at] or painter.under[at]
  end
end

function Rooms:furniture(write)
  local out = {}
  for name in pairs(self.pieces) do
    local width, high, at = self:picture(name)
    write(nameOf(name), width, high, at)
    out[#out + 1] = { name = nameOf(name), piece = name, room = true, width = width, high = high,
      deep = select(2, sizeOf(self.pieces[name])) }
  end
  return out
end

-- The cells a thing is seen on, and those of the people and signs.  A door is
-- left out: it goes with its mat.
local function boxes(self, place)
  local out = {}
  for i, row in ipairs(place.things) do
    local width, high = sizeOf(self.pieces[row[1]])
    out[i] = { x = row[2], y = row[3], width = width, high = high }
  end
  for _, list in ipairs({ place.people or {}, place.signs or {} }) do
    for _, row in ipairs(list) do
      local at = type(row[1]) == "number" and 1 or 2
      out[#out + 1] = { x = row[at], y = row[at + 1], width = 1, high = 1 }
    end
  end
  return out
end

local function hides(one, other)
  return other.x < one.x + one.width and one.x < other.x + other.width and other.y < one.y + one.high
    and one.y < other.y + other.high and other.y + other.high < one.y + one.high
end

function Rooms:isFixed(place, index, all)
  local piece = self.pieces[place.things[index][1]]
  if not (piece.flat or piece.whole and not piece.solid) then return false end
  for other = index + 1, #all do
    if hides(all[index], all[other]) then return true end
  end
  return false
end

-- Whether a room cannot have another size: its floor is drawn whole.
local function isWhole(self, room, fixed)
  if room.plan then return true end
  for _, row in ipairs(fixed) do
    if sizeOf(self.pieces[row[1]]) >= room.width then return true end
  end
  return false
end

-- The things to move, and those that are painted with the floor.
function Rooms:split(place)
  local loose, fixed, order, all = {}, {}, {}, boxes(self, place)
  for i, row in ipairs(place.things) do
    local isFixed = self:isFixed(place, i, all)
    if isFixed then
      fixed[#fixed + 1] = { row[1], row[2], row[3] }
    else
      loose[#loose + 1] = { nameOf(row[1]), row[2], row[3] + all[i].high - 1 }
    end
    order[i] = isFixed and { row[1], row[2], row[3] } or #loose
  end
  return loose, fixed, order
end

-- A room with something painted on its floor has a set for itself; the others
-- share that of their walls.
local function setOf(place, fixed)
  if #fixed > 0 then return capital(place.id:lower():gsub("^jo_", ""):gsub("_(%w)", string.upper)) end
  return capital(place.room.walls) .. capital(place.room.tint or "")
end

-- The number of a block in a set, which keeps each one once.
function Rooms:note(set, under, over)
  local out = {}
  for _, layer in ipairs({ under, over }) do
    for at = 0, SIZE - 1 do out[#out + 1] = self.rgba(layer[at]) end
  end
  local blocks, bytes = self.sets[set], table.concat(out)
  if not blocks then
    blocks = { numbers = {}, bytes = {} }
    self.sets[set], self.order[#self.order + 1] = blocks, set
  end
  if not blocks.numbers[bytes] then
    blocks.bytes[#blocks.bytes + 1] = bytes
    blocks.numbers[bytes] = #blocks.bytes - 1
  end
  return blocks.numbers[bytes]
end

function Rooms:map(place, events)
  local loose, fixed, order = self:split(place)
  local set = setOf(place, fixed)
  local blocks = self.RoomBlocks.new({ id = place.id, room = place.room, things = fixed })
  local painter, cells, width = blocks:painter(self.tiles), {}, blocks.grid.width
  for at = 0, width * blocks.grid.height - 1 do
    local cell = blocks:cell(at % width, math.floor(at / width))
    cells[at + 1] = { self:note(set, painter:paint(blocks.list[blocks.numbers[at + 1]])), cell.coll, LAND, 0 }
  end
  local black = self:note(set, painter:paint(blocks.list[#blocks.list]))
  return { id = place.id, width = width, height = blocks.grid.height, mapType = place.mapType, tileset = set,
    border = { black, black, black, black }, cells = cells, things = loose, order = order,
    isWhole = isWhole(self, place.room, fixed), connections = {}, events = events }
end

-- The pictures of the sets' blocks, once the rooms are done.
function Rooms:write(write)
  for _, set in ipairs(self.order) do write("room-" .. set .. ".rgba", table.concat(self.sets[set].bytes)) end
  return self.order
end

return Rooms
