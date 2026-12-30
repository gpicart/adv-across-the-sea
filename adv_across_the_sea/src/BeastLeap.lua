-- RAIKOU, ENTEI and SUICUNE leap two cells in the time that others walk one,
-- as in Crystal, and lower than who hops off a ledge: the engine's own jump of
-- two cells takes twice as long, and with it they seem to float.
local BeastLeap = {}

local WHO = { "OBJ_EVENT_GFX_RAIKOU", "OBJ_EVENT_GFX_ENTEI", "OBJ_EVENT_GFX_SUICUNE" }
local CELLS, FRAMES = 2, 16

-- `objects`: the engine's; `pictures`: the numbers of FireRed's people by
-- name; `first`: what they are moved by here.
function BeastLeap.install(objects, pictures, first)
  local beasts, jump = {}, objects.scriptJump
  for _, name in ipairs(WHO) do beasts[assert(pictures[name], name) + first] = true end
  function objects.scriptJump(person, way, distance, opts)
    local jumps = jump(person, way, distance, opts)
    local arc = jumps and distance == CELLS and person.jumpArc
    if arc and beasts[tonumber(person.graphicsId)] then
      person.stepFrames = FRAMES
      arc.frames, arc.shift, arc.table = FRAMES, 0, objects.JUMP_Y.normal
    end
    return jumps
  end
end

return BeastLeap
