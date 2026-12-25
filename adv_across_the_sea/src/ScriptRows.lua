-- The steps of a script that this mod writes, as the engine keeps them.
local ScriptRows = {}

ScriptRows.MESSAGE, ScriptRows.YES_NO = 4, 5 -- Emerald's standard scripts
ScriptRows.RESULT = 0x800D
local EQUAL = 1

function ScriptRows.say(key, std)
  return { op = "loadword", dest = 0, value = key, [1] = 0, [2] = key }, { op = "callstd", std = std, [1] = std }
end

-- To another script when the last answer is `value`.
function ScriptRows.when(value, target)
  local var = ScriptRows.RESULT
  return { op = "compare_var_to_value", var = var, value = value, [1] = var, [2] = value },
    { op = "goto_if", cond = EQUAL, target = target, [1] = EQUAL, [2] = target }
end

function ScriptRows.jump(target) return { op = "goto", target = target, [1] = target } end

-- One script out of steps and of lists of steps.
function ScriptRows.join(...)
  local out = {}
  for _, row in ipairs({ ... }) do
    for _, one in ipairs(row.op and { row } or row) do out[#out + 1] = one end
  end
  return out
end

return ScriptRows
