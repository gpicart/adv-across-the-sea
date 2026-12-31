-- What closes a way in a room of ours until something happens: a shutter, or
-- crates in front of a wall.  In a place:
--
--   gates   { flag, "<piece of src/Furniture.lua>", x, y }: the piece is
--           there until the flag is set.  Its `solid` says how wide it is,
--           and "=" that it is a bridge, walked where there is none without it;
--           `after = true`: it is there once the flag is set, and not before
--
-- Each cell of one has two blocks, with it and without it, and a script puts
-- those that are seen: when the map is entered, and when the step `gates` of
-- src/OwnScripts.lua asks for it.
local folder = (...):gsub("[^.]+$", "")
local Furniture = require(folder .. "Furniture")

local RoomGates = {}

RoomGates.SCRIPT = "gates" -- the name of that script in its place

-- The size of a room in cells, with the row below it.
function RoomGates.size(room)
  local plan = room.plan
  return plan and #plan[1] or room.width, (plan and #plan or room.height) + 1
end

-- { flag, cells = { { x, y, solid } } } for each of them.  src/RoomBlocks.lua
-- gives each cell its two blocks, `shut` and `open`.
function RoomGates.of(place)
  local out = {}
  for i, row in ipairs(place.gates or {}) do
    local piece, cells = Furniture.pieces[row[2]], {}
    for line, letters in ipairs(piece.solid) do
      for column = 1, #letters do
        cells[#cells + 1] = { row[3] + column - 1, row[4] + line - 1, solid = letters:sub(column, column) == "#",
          bridge = letters:sub(column, column) == "=" }
      end
    end
    out[i] = { row[1], cells = cells, after = row.after }
  end
  return out
end

local function blocks(cells, name)
  local out = {}
  for i, cell in ipairs(cells) do
    local isShut = name == "shut"
    local solid = isShut and cell.solid or cell.wall and not (isShut and cell.bridge)
    out[i] = { "block", cell[1], cell[2], cell[name], solid }
  end
  return out
end

-- The steps that put them all as they are now, by the blocks of their room.
function RoomGates.steps(room)
  local out = {}
  for i, gate in ipairs(room.gates) do
    for _, cell in ipairs(gate.cells) do cell.wall = room:cell(cell[1], cell[2]).coll ~= 0 end
    local open, shut = blocks(gate.cells, "open"), blocks(gate.cells, "shut")
    out[i] = { "ifSet", gate[1], yes = gate.after and shut or open, no = gate.after and open or shut }
  end
  return out
end

return RoomGates
