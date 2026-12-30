-- FREE HM: with the HM in the bag, its move works on the map though nobody
-- in the party knows it.  The badge is still the game's to ask for, that of
-- the region the player is in.
--
-- Two places of the engine answer "who knows this move":
--   * the public hook `fieldmove.eligibility`: A on the water, the party menu
--     and MAP;
--   * the script command `checkpartymove`, which the games' own scripts run
--     (trees, rocks, boulders, waterfalls, DIVE, Emerald's SURF).  It reads
--     the party by itself, so its answer is changed after it.
--
-- And an HM's move can be forgotten like any other, whatever the option says
-- and with or without its HM: `Pokemon.isHmMove` is what keeps it from being
-- replaced, in every screen that does so and in battle.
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

-- `isOn()`: the option of OPTIONS.  `mapFlies()`: whether the player has the
-- POKéPAD, whose MAP flies (src/MapFlight.lua).
function FreeHm.new(engine, isOn, mapFlies)
  return setmetatable({ engine = engine, isOn = isOn, mapFlies = mapFlies }, FreeHm)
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

function FreeHm:canLearn(mon, move)
  return self.engine.Pokemon.canLearnTmItem(mon.species, FreeHm.HM_OF[move])
end

-- Who is shown using it: the first who could learn it, or else the first who
-- is no Egg.  Its place in the party, nil when there is nobody.
function FreeHm:slotOf(party, move)
  local first
  for slot, mon in ipairs(party or {}) do
    if not (mon.isEgg or mon.egg) then
      if self:canLearn(mon, move) then return slot end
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

-- Whether FLASH would do something here: a dark cave not lit yet, or the
-- chamber that asks for it.
function FreeHm:isDark(mon)
  local engine = self.engine
  local session, map = engine.Runtime.getSession(), engine.Map.currentDef()
  local answer = engine.FieldMoves.fromMenu("FLASH", { party = session.party, mon = mon, session = session,
    store = engine.Space.store, isCave = map ~= nil and (tonumber(map.cave) or 0) ~= 0 })
  return answer ~= nil and answer.ok == true
end

-- Whether the menu of the team that is open gets a row for the move `name`,
-- FLY or FLASH: only where it is of use, and on who could learn it (or the
-- one slotOf picks, when nobody could).  Who it is comes from the menu: the
-- hook hands a view of the Pokemon, with its species by name.
function FreeHm:hasRow(name)
  local menu = self.engine.PartyMenu
  local party, slot = menu._party or {}, menu.cursor
  local mon = party[slot]
  if not mon or not self:hasMove(name) then return false end
  if name == "FLY" and self.mapFlies() then return false end
  if name == "FLASH" and not self:isDark(mon) then return false end
  local move = self.engine.FieldMoves.normalizeMoveId(name)
  return self:canLearn(mon, move) or self:slotOf(party, move) == slot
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

-- Nobody gets stuck: an HM never leaves the bag, so it can teach its move
-- again.
function FreeHm:letForget()
  function self.engine.Pokemon.isHmMove() return false end
end

function FreeHm:install(hooks)
  hooks:wrap("fieldmove.eligibility", function(next, move, context)
    return next(move, context) or self:userOf(context.party, move)
  end)
  hooks:wrap("ui.party.submenu", function(next, game, rows, mon, context)
    return FreeHmRows.add(next(game, rows, mon, context), mon, context, function(name) return self:hasRow(name) end)
  end)
  self:answerScripts()
  self:letForget()
end

return FreeHm
