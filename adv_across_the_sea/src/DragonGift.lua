-- The DRATINI of the DRAGON SHRINE's MASTER, as good as few are: at least three
-- of its IVs are perfect.  With all his questions answered right at the first
-- try it knows EXTREMESPEED too, as in Crystal.  The scene (src/DragonStory.lua)
-- calls this special right before the step `mon`, which makes it.
local folder = (...):gsub("[^.]+$", "")
local OwnScripts = require(folder .. "OwnScripts")

local DragonGift = {}
DragonGift.__index = DragonGift

DragonGift.NAMES = { "dragonGift" }
DragonGift.PLAIN, DragonGift.SWIFT = 1, 2 -- what the special is asked for

local PERFECT, BEST, SLOTS = 3, 31, 4
local STATS = { "hp", "atk", "def", "spa", "spd", "spe" }
local MOVE, FORGOTTEN = "MOVE_EXTREME_SPEED", "MOVE_LEER" -- the one Crystal's goes without

-- `random(n)`: from 1 to n, as math.random gives it.
function DragonGift.new(engine, random)
  return setmetatable({ engine = engine, random = random or math.random }, DragonGift)
end

function DragonGift:perfect(mon)
  local left = { unpack(STATS) }
  for _ = 1, PERFECT do mon.ivs[table.remove(left, self.random(#left))] = BEST end
  self.engine.Pokemon.applyStats(mon)
  mon.hp = mon.maxHp
end

-- Who knows four forgets the first one for a new one: `move` goes there.
function DragonGift:putFirst(mon, move)
  for slot = 2, SLOTS do
    if self.engine.Pokemon.moveIdAt(mon, slot) == move then
      for _, list in ipairs({ mon.moves, mon.pp or {}, mon.maxPp or {} }) do
        table.insert(list, 1, table.remove(list, slot))
      end
    end
  end
end

function DragonGift:teach(mon)
  local moves = self.engine.Constants.of(self.engine.GameVersion.get()).moves.byName
  if (self.engine.Pokemon.moveIdAt(mon, SLOTS) or 0) > 0 then self:putFirst(mon, moves[FORGOTTEN]) end
  self.engine.DayCare.teachMove(mon, moves[MOVE])
end

function DragonGift:finish(mon, kind)
  self:perfect(mon)
  if kind == DragonGift.SWIFT then self:teach(mon) end
end

function DragonGift:install()
  local party = self.engine.Party
  local give = party.giveMonToPlayer
  function party.giveMonToPlayer(...)
    local kind, result = self.next, { give(...) }
    self.next = nil
    if kind and result[2] then self:finish(result[2], kind) end
    return unpack(result, 1, table.maxn(result))
  end
end

function DragonGift:handlers()
  return { dragonGift = function(ctx)
    self.next = self.engine.Flags.getVar(self.engine.Space.store, ctx, OwnScripts.ARGUMENT)
    return false
  end }
end

return DragonGift
