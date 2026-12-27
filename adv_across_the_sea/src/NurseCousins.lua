-- The nurses of all the regions are cousins, and look it.  The first time the
-- player comes to one after being healed in another region, she speaks of the
-- other.  Each game has one script for all its nurses, which theirs call:
-- that call goes, once a region, to a script of ours that calls it in turn.
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")

local NurseCousins = {}
NurseCousins.__index = NurseCousins

local KEY = "sea:nurseCousins:"

-- By region: the script of its nurses, the flag, which no game uses, of who
-- was healed there, and her words.
NurseCousins.REGIONS = {
  kanto = { script = "kanto:g3:081a6578", healed = 0x2F41,
    words = "You've just come from across the sea,\nhaven't you?\\pMy cousin is a nurse there! Everybody\n"
      .. "says that we look alike.\\pI don't see it." },
  hoenn = { script = "g3:0827191e", healed = 0x2F42,
    words = "Your POKéMON were looked after very\nwell. That's my cousin's work!\\p"
      .. "She never writes. If you see her, tell\nher that I'm well!" },
}

-- `here()` is the region the player is in.
function NurseCousins.new(engine, here)
  return setmetatable({ engine = engine, here = here }, NurseCousins)
end

-- When the game is ready.
function NurseCousins:add(bundle)
  for id, region in pairs(NurseCousins.REGIONS) do
    local key = KEY .. id
    rawset(bundle.scripts, key, ScriptRows.join({ op = "lock" }, { op = "faceplayer" },
      { ScriptRows.say(key, ScriptRows.MESSAGE) }, { op = "call", target = region.script, [1] = region.script },
      { op = "return" }))
    bundle.text[key] = self.engine.TextIR.fromAscii(region.words)
  end
end

function NurseCousins:wasHealed(region)
  return self.engine.Flags.getFlag(self.engine.Space.store, nil, region.healed)
end

function NurseCousins:wasHealedElsewhere(id)
  for other, region in pairs(NurseCousins.REGIONS) do
    if other ~= id and self:wasHealed(region) then return true end
  end
  return false
end

-- The script that a call to `target` goes to, if it is not that one.
function NurseCousins:instead(target)
  local id = self.here()
  local region = NurseCousins.REGIONS[id]
  if not region or region.script ~= target or self:wasHealed(region) then return nil end
  self.engine.Flags.setFlag(self.engine.Space.store, nil, region.healed, true)
  return self:wasHealedElsewhere(id) and KEY .. id or nil
end

function NurseCousins:install()
  local Ops = self.engine.Ops
  local dispatch = Ops.dispatch
  function Ops.dispatch(vm, row, ...)
    local ours = row.op == "call" and self:instead(row.target)
    if ours then row = { op = "call", target = ours, [1] = ours } end
    return dispatch(vm, row, ...)
  end
end

return NurseCousins
