-- FREE HM: with the HM in the bag, its move works on the map though nobody
-- in the party knows it.  The badge is still the game's to ask for, that of
-- the region the player is in.
--
-- Three places of the engine answer "who knows this move":
--   * the public hook `fieldmove.eligibility`: A on the water, the party menu
--     and MAP;
--   * the script command `checkpartymove`, which the games' own scripts run
--     (trees, rocks, boulders, waterfalls, DIVE, Emerald's SURF).  It reads
--     the party by itself, so its answer is changed after it;
--   * `Pokemon.isHmMove`, which keeps an HM's move from being replaced: with
--     the option on nobody needs to know it, so it can go.
local folder = (...):gsub("[^.]+$", "")
local FreeHmRows = require(folder .. "FreeHmRows")

local FreeHm = {}
FreeHm.__index = FreeHm

-- Move number -> its HM's item number, the same in the five games.
FreeHm.HM_OF = {
  [15] = 339, -- CUT
  [19] = 340, -- FLY
  [57] = 341, -- SURF
  [70] = 342, -- STRENGTH
  [148] = 343, -- FLASH
  [249] = 344, -- ROCK SMASH
  [127] = 345, -- WATERFALL
  [291] = 346, -- DIVE
}

local NOBODY = 6 -- checkpartymove's answer when no one knows the move
local VAR_SPECIES = 0x8004 -- where it leaves the species of the one who does

-- `isOn()`: the option of OPTIONS.
function FreeHm.new(engine, isOn)
  return setmetatable({ engine = engine, isOn = isOn }, FreeHm)
end

-- Whether the option is on and the HM of `move` (a number) is in the bag.
function FreeHm:hasHm(move)
  local session = self.engine.Runtime.getSession()
  local item = FreeHm.HM_OF[move]
  return item ~= nil and session ~= nil and self.isOn() and self.engine.Bag.has(session.bag, item, 1) == true
end

-- The same for a move by name, with the badge too.
function FreeHm:hasMove(name)
  local moves = self.engine.FieldMoves
  return self:hasHm(moves.normalizeMoveId(name)) and moves.hasBadge({ store = self.engine.Space.store }, name)
end

-- Who is shown using it: the first who could learn it, or else the first who
-- is no Egg.  Its place in the party, nil when there is nobody.
function FreeHm:slotOf(party, move)
  local first
  for slot, mon in ipairs(party or {}) do
    if not (mon.isEgg or mon.egg) then
      if self.engine.Pokemon.canLearnTmItem(mon.species, FreeHm.HM_OF[move]) then return slot end
      first = first or slot
    end
  end
  return first
end

-- The Pokemon that uses `move`, nil without the HM.
function FreeHm:userOf(party, move)
  move = self.engine.FieldMoves.normalizeMoveId(move)
  if not self:hasHm(move) then return nil end
  return party[self:slotOf(party, move) or 0]
end

-- After a script asked for `move` and nobody knew it.
function FreeHm:answer(vm, move)
  local Flags, store = self.engine.Flags, self.engine.Space.store
  local result = self.engine.Ctx.VAR_RESULT
  if Flags.getVar(store, vm.ctx, result) ~= NOBODY then return end
  local party = self.engine.Runtime.getSession().party
  local slot = self:slotOf(party, move)
  if not slot then return end
  Flags.setVar(store, vm.ctx, result, slot - 1)
  Flags.setVar(store, vm.ctx, VAR_SPECIES, party[slot].species)
end

function FreeHm:answerScripts()
  local Ops = self.engine.Ops
  local dispatch = Ops.dispatch
  function Ops.dispatch(vm, row, ...)
    local move = row.op == "checkpartymove" and tonumber(row[1])
    if not move then return dispatch(vm, row, ...) end
    local wait = dispatch(vm, row, ...)
    if self:hasHm(move) then self:answer(vm, move) end
    return wait
  end
end

-- Only while its HM is in the bag: it can always be taught again.
function FreeHm:letForget()
  local Pokemon = self.engine.Pokemon
  local isHmMove = Pokemon.isHmMove
  function Pokemon.isHmMove(move, ...)
    return isHmMove(move, ...) and not self:hasHm(tonumber(move))
  end
end

function FreeHm:install(hooks)
  hooks:wrap("fieldmove.eligibility", function(next, move, context)
    return next(move, context) or self:userOf(context.party, move)
  end)
  hooks:wrap("ui.party.submenu", function(next, game, rows, mon, context)
    return FreeHmRows.add(next(game, rows, mon, context), mon, context, function(name) return self:hasMove(name) end)
  end)
  self:answerScripts()
  self:letForget()
end

return FreeHm
