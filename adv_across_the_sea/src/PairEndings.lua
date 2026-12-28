-- What comes after a battle against two who have a scene of their own each
-- (src/KantoPairs.lua and src/JohtoPairs.lua, `ending`): one scene for both, put together from the
-- rows of the game's two.  A piece is { trainer, first, last }, rows of the
-- scene that trainer has after losing; -1 is the last one.
local PairEndings = {}

local KEY = "kanto:pair_ending"

-- The rows a trainer's scene has, by the number they have here.
local function sceneOf(scripts, person)
  for _, row in ipairs(scripts[person.scriptKey or person.def.scriptKey]) do
    if row.op == "trainerbattle" then return tonumber(row.trainer), scripts[row.eventScript] end
  end
end

-- Leaves the scene in `bundle` and answers its key.  `ending`: `pieces`, and
-- `id(number)`, a trainer's here from its game's.
function PairEndings.write(bundle, ending, people)
  local scenes, rows = {}, {}
  for _, person in ipairs(people) do
    local id, scene = sceneOf(bundle.scripts, person)
    scenes[id] = scene
  end
  for _, piece in ipairs(ending.pieces) do
    local from, last = scenes[ending.id(piece[1])], piece[3]
    for i = piece[2], last < 0 and #from + 1 + last or last do rows[#rows + 1] = from[i] end
  end
  bundle.scripts[KEY] = rows
  return KEY
end

return PairEndings
