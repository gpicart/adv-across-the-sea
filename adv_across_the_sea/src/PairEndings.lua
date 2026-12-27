-- What comes after a battle against two who have a scene of their own each
-- (src/KantoPairs.lua and src/JohtoPairs.lua, `ending`): one scene for both, put together from the
-- rows of the game's two.  A piece is { trainer, first, last }, rows of the
-- scene that trainer has after losing (-1 is the last one), or "leave": both
-- walk out of the map.
local PairEndings = {}

local KEY = "kanto:pair_ending"
local STEP = { down = 0x10, up = 0x11, left = 0x12, right = 0x13 }
local WAIT, STOP = 0x1C, 0xFE

-- The rows a trainer's scene has, by the number they have here.
local function sceneOf(scripts, person)
  for _, row in ipairs(scripts[person.scriptKey or person.def.scriptKey]) do
    if row.op == "trainerbattle" then return tonumber(row.trainer), scripts[row.eventScript] end
  end
end

local function walk(person, steps, waits)
  local bytes = waits and { WAIT } or {}
  for _, step in ipairs(steps) do bytes[#bytes + 1] = STEP[step.dir] end
  bytes[#bytes + 1] = STOP
  return { op = "applymovement", localId = person.localId, movement = bytes, [1] = person.localId, [2] = bytes }
end

-- At once, the nearer one ahead: both take the shortest way, so they are
-- never on one cell.
local function leave(people, wayOut)
  local near, far = people[1], people[2]
  local short, long = wayOut(near), wayOut(far)
  if #long < #short then near, far, short, long = far, near, long, short end
  local rows = { walk(near, short), walk(far, long, true) }
  for _, person in ipairs({ near, far }) do
    rows[#rows + 1] = { op = "waitmovement", [1] = person.localId }
    rows[#rows + 1] = { op = "removeobject", [1] = person.localId }
  end
  rows[#rows + 1], rows[#rows + 2] = { op = "release" }, { op = "end" }
  return rows
end

-- Leaves the scene in `bundle` and answers its key.  `ending`: `pieces`, and
-- `id(number)`, a trainer's here from its game's; `wayOut(person)`: steps.
function PairEndings.write(bundle, ending, people, wayOut)
  local scenes, rows = {}, {}
  for _, person in ipairs(people) do
    local id, scene = sceneOf(bundle.scripts, person)
    scenes[id] = scene
  end
  for _, piece in ipairs(ending.pieces) do
    local isLeaving = piece == "leave"
    local from = isLeaving and leave(people, wayOut) or scenes[ending.id(piece[1])]
    local last = isLeaving and #from or piece[3]
    for i = isLeaving and 1 or piece[2], last < 0 and #from + 1 + last or last do rows[#rows + 1] = from[i] end
  end
  bundle.scripts[KEY] = rows
  return KEY
end

return PairEndings
