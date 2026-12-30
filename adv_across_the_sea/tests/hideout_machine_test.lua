-- The room of the transmitter in TEAM ROCKET's hideout: the machine that
-- moves and the one that stopped take the same cells, and LANCE and the
-- player walk where they can, each one on their side.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Furniture, Johto = Kit.module("Furniture"), Kit.module("Johto")
local RoomBlocks, RoomGates = Kit.module("RoomBlocks"), Kit.module("RoomGates")
local Transmitter = Kit.module("Transmitter")

local place
for _, one in ipairs(Johto.places) do if one.id == "JO_ROCKET_HIDEOUT_B2F" then place = one end end
local room = RoomBlocks.new(place)

for on, off in pairs({ transmitter = "transmitterOff", leftCable = "leftCableOff", rightCable = "rightCableOff" }) do
  local moves, still = Furniture.pieces[on], Furniture.pieces[off]
  t.equal(table.concat(moves.solid, "/"), table.concat(still.solid, "/"), on .. " takes the same cells once off")
  t.equal(moves.frames, Transmitter.FRAMES, on .. " moves")
  t.equal(still.frames, nil, off .. " does not")
end

-- The blocks a gate has with its flag set, and without it.
local gates = {}
for i, step in ipairs(RoomGates.steps(room)) do
  gates[#gates + 1] = { flag = step[2], after = place.gates[i].after, yes = step.yes[1][4], no = step.no[1][4] }
end
t.equal(#gates, 8, "the door, the machine and six cables")
for i, gate in ipairs(gates) do
  local cell = room.gates[i].cells[1]
  t.equal(gate.after and gate.yes or gate.no, cell.shut, gate.flag .. ": what is put")
  t.equal(gate.after and gate.no or gate.yes, cell.open, gate.flag .. ": and what is there without it")
end

local WAYS = { left = { -1, 0 }, right = { 1, 0 }, up = { 0, -1 }, down = { 0, 1 } }
local function walks(x, y, step, what)
  for i = 3, #step do
    local way = WAYS[step[i]]
    if way then
      x, y = x + way[1], y + way[2]
      t.equal(room:cell(x, y).coll, 0, ("%s: %d,%d is floor"):format(what, x, y))
    end
  end
  return x, y
end

-- He goes from beside the player to the first of his ELECTRODE.
local function lastWalk(steps, who)
  local out
  for _, step in ipairs(steps) do if step[1] == "walk" and step[2] == who then out = step end end
  return out
end

local ELECTRODE_COLUMN = 22
for _, scene in ipairs(place.scenes) do
  if scene.var == "ROCKETS" and scene.is == 6 then
    local x, y = walks(14, 18, lastWalk(scene.steps, "lance"), "LANCE")
    t.equal(x .. "," .. y, ELECTRODE_COLUMN - 1 .. ",15", "LANCE stops before his ELECTRODE")
  elseif scene.var == "ROCKETS" and scene.is == 7 then
    for _, cell in ipairs(scene.cells) do
      t.equal(room:cell(cell[1], cell[2]).coll, 0, "his side begins where one walks")
      walks(cell[1], cell[2], lastWalk(scene.steps, "player"), "back from his side")
    end
  end
end

-- Nobody gets to his side without a word from him.
local function reached(stops)
  local seen, todo = {}, { { 8, 12 } }
  while #todo > 0 do
    local cell = table.remove(todo)
    local at = cell[1] .. "," .. cell[2]
    if not seen[at] and room:cell(cell[1], cell[2]).coll == 0 then
      seen[at] = true
      for _, way in pairs(stops[at] and {} or WAYS) do todo[#todo + 1] = { cell[1] + way[1], cell[2] + way[2] } end
    end
  end
  return seen
end

local stops = { ["14,19"] = true, ["15,19"] = true }
t.check(reached(stops)["21,12"], "there is a way to his ELECTRODE")
for _, scene in ipairs(place.scenes) do
  if scene.is == 7 then for _, cell in ipairs(scene.cells) do stops[cell[1] .. "," .. cell[2]] = true end end
end
t.check(not reached(stops)["21,12"], "and he is always in it")

t.finish()
