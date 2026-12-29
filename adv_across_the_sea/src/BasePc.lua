-- HIRE in the PC of the player's SECRET BASE, before the line that leaves it.
-- Its menu is a script of the game's, with one list of lines when there is a
-- registry and another when there is none: each gets a list of ours, and the
-- answers after the new line are counted one more.
local ScriptRows = require((...):gsub("[^.]+$", "") .. "ScriptRows")

local BasePc = { NAMES = { "baseHire" } }
BasePc.__index = BasePc

local FIRST, KEY, LABEL = "SecretBase_EventScript_PC", "homes:base:hire", "HIRE"
local LIST, CANCEL = 3, 127 -- which operand says the list; the answer of B

-- `engine`: Natives and Runtime; `open(session, done)`: src/HirePage.lua's.
function BasePc.new(engine, open) return setmetatable({ engine = engine, open = open }, BasePc) end

function BasePc:handlers()
  return { baseHire = function(ctx, adapters)
    return self.engine.Natives.yieldHost(ctx, adapters, function(done)
      self.open(self.engine.Runtime.getSession(), done)
    end)
  end }
end

-- The scripts that begin with a list, from the first one on, and the one that
-- shows them.
function BasePc.menus(scripts)
  local seen, menus, root = {}, {}, nil
  local function walk(key)
    if seen[key] or not scripts[key] then return end
    seen[key] = true
    local rows = scripts[key]
    if rows[1] and rows[1].op == "multichoice" then menus[#menus + 1] = key end
    for _, row in ipairs(rows) do
      if row.target then walk(row.target) end
      if #menus > 0 and not root then root = key end
    end
  end
  walk(FIRST)
  return menus, root
end

local function counted(row, from)
  if row.op ~= "compare_var_to_value" or row.value < from or row.value == CANCEL then return row end
  local out = {}
  for name, value in pairs(row) do out[name] = value end
  out.value, out[2] = row.value + 1, row.value + 1
  return out
end

-- The rows of a menu with `list` in the place of its own; `at`: the answer of
-- the new line, which goes to `target`.
function BasePc.withLine(rows, list, at, target)
  local out, isAdded = {}, false
  for i, row in ipairs(rows) do
    if row.op == "compare_var_to_value" and not isAdded then
      isAdded = true
      local compare = { op = row.op, var = row.var, value = at, [1] = row.var, [2] = at }
      local _, go = ScriptRows.when(at, target)
      out[#out + 1], out[#out + 2] = compare, go
    end
    out[#out + 1] = i == 1 and { op = row.op, row[1], row[2], list, row[4] } or counted(row, at)
  end
  return out
end

-- `lists`: the engine's by number, and `first` the first free one; `special`:
-- the number of `baseHire`.
function BasePc.add(scripts, lists, first, special)
  local menus, root = BasePc.menus(scripts)
  rawset(scripts, KEY, { { op = "closemessage" }, { op = "special", special }, ScriptRows.jump(root) })
  for i, key in ipairs(menus) do
    local rows, labels = scripts[key], {}
    for j, label in ipairs(lists[rows[1][LIST]].labels) do labels[j] = label end
    table.insert(labels, #labels, LABEL)
    lists[first + i - 1] = { labels = labels }
    rawset(scripts, key, BasePc.withLine(rows, first + i - 1, #labels - 2, KEY))
  end
end

return BasePc
