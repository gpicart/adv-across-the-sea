-- The TM that BUGSY gives: U-TURN, as in HeartGold and SoulSilver, when
-- Advance Movesets is there and has the new moves on.  Gen 3 has no TM of a
-- BUG move that hits, so without it he gives SECRET POWER.
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnScripts = require(folder .. "OwnScripts")

local BugsysMachine = {}
BugsysMachine.__index = BugsysMachine

BugsysMachine.NAMES = { "bugsysMachine" } -- 1 when there is one of U-TURN: it is the next `gift`

local MOVESETS, MOVE = "adv_movesets", "U_TURN"

-- `find`: the mod API's mod.find.
function BugsysMachine.new(engine, find) return setmetatable({ engine = engine, find = find }, BugsysMachine) end

-- The item's number, or nil.
function BugsysMachine:item()
  local mod = self.find(MOVESETS)
  local theirs = mod and mod.exports or {}
  if not (theirs.machines and theirs.newMoves and theirs.newMoves()) then return nil end
  for number, machine in pairs(theirs.machines) do
    if machine.id == MOVE then return number end
  end
end

function BugsysMachine:handlers()
  return { bugsysMachine = function(ctx)
    local flags, store, item = self.engine.Flags, self.engine.Space.store, self:item()
    if item then
      flags.setVar(store, ctx, OwnScripts.GIFT, item)
      flags.setVar(store, ctx, OwnScripts.GIFTS, 1)
    end
    flags.setVar(store, ctx, OwnCalendar.RESULT, item and 1 or 0)
    return false
  end }
end

return BugsysMachine
