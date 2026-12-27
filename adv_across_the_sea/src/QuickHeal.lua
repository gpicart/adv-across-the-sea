-- QUICK HEAL: the nurse of a CENTER heals at once, with one line.  Each game
-- has one script for all its nurses, which theirs call: with the option on,
-- the call goes to a short one of ours.
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")

local QuickHeal = {}
QuickHeal.__index = QuickHeal

local EMERALD, FIRERED = "g3:0827191e", "kanto:g3:081a6578"
local TELL_OF_POKERUS = "g3:08271a5f"
local START = "sea:quickHeal:"
local WORDS = START .. "words"
QuickHeal.INSTEAD = { [EMERALD] = START .. "emerald", [FIRERED] = START .. "firered" }

local RESULT, HEALS_COUNT, HEAL_PARTY = ScriptRows.RESULT, 15, 0
local POKERUS_TOLD, HAS_POKERUS = 273, 310 -- Emerald's flag, and its question

function QuickHeal.new(engine, isOn)
  return setmetatable({ engine = engine, isOn = isOn }, QuickHeal)
end

local function heal(out)
  out[#out + 1] = { op = "incrementgamestat", [1] = HEALS_COUNT }
  out[#out + 1] = { op = "special", id = HEAL_PARTY, [1] = HEAL_PARTY }
  out[#out + 1] = ScriptRows.healed()
  out[#out + 1] = { op = "message", ptr = WORDS, [1] = WORDS }
  out[#out + 1] = { op = "waitmessage" }
  out[#out + 1] = { op = "waitfanfare" }
  return out
end

-- Emerald's nurses wait for the button by themselves after the call, and tell
-- once of the POKéRUS.
local function emerald()
  local rows, ends = heal({ { op = "lock" }, { op = "faceplayer" } }), START .. "end"
  for _, row in ipairs({
    { op = "checkflag", [1] = POKERUS_TOLD, flag = POKERUS_TOLD },
    { op = "goto_if", cond = 1, target = ends, [1] = 1, [2] = ends },
    { op = "specialvar", [1] = RESULT, [2] = HAS_POKERUS },
    { op = "compare_var_to_value", var = RESULT, value = 0, [1] = RESULT, [2] = 0 },
    { op = "goto_if", cond = 1, target = ends, [1] = 1, [2] = ends },
    { op = "waitbuttonpress" }, ScriptRows.jump(TELL_OF_POKERUS),
  }) do rows[#rows + 1] = row end
  return rows
end

local function firered()
  local rows = heal({})
  rows[#rows + 1] = { op = "waitbuttonpress" }
  rows[#rows + 1] = { op = "return" }
  return rows
end

-- When the game is ready.
function QuickHeal:add(bundle)
  rawset(bundle.scripts, QuickHeal.INSTEAD[EMERALD], emerald())
  rawset(bundle.scripts, QuickHeal.INSTEAD[FIRERED], firered())
  rawset(bundle.scripts, START .. "end", { { op = "return" } })
  bundle.text[WORDS] = self.engine.TextIR.fromAscii("There! Your POKéMON are in\nperfect health.")
end

function QuickHeal:install()
  local Ops = self.engine.Ops
  local dispatch = Ops.dispatch
  function Ops.dispatch(vm, row, ...)
    local ours = row.op == "call" and QuickHeal.INSTEAD[row.target]
    if ours and self.isOn() then row = { op = "call", target = ours, [1] = ours } end
    return dispatch(vm, row, ...)
  end
end

return QuickHeal
