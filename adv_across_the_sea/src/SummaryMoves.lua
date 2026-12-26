-- The moves of a POKéMON, as the summary's MOVES says them, in battle or in
-- a contest.  src/SummaryMovesPage.lua draws them.
local SummaryMoves = {}
SummaryMoves.__index = SummaryMoves

local CONTEST = "data/generated/gba/pokemon/contest_moves.lua"
local HAS_NO_POWER = 2 -- under it, the damage is not told by a number
local NEVER = 255 -- a contest's effect with nothing of it
local NO_USE = "It has no use in a contest."
local MOST = 4
local COOL = 18 -- the first of the contest's badges, after the types'
SummaryMoves.NEW = 5 -- the place of the one that is being learned

-- `category(move)`: "physical", "special" or "status", or nil with nobody to
-- say it.
function SummaryMoves.new(engine, category)
  return setmetatable({ engine = engine, category = category }, SummaryMoves)
end

function SummaryMoves:idOf(entry)
  local held = type(entry) == "table" and (entry.id or entry.move or entry.moveId) or entry
  local id = tonumber(held) or type(held) == "string" and self.engine.Pokemon.battleMoveId(held)
  return id and id > 0 and id or nil
end

local function oneLine(text) return (tostring(text):gsub("%s*\n%s*", " ")) end

function SummaryMoves:inBattle(move, rec)
  local power, accuracy = tonumber(rec.power) or 0, tonumber(rec.accuracy) or 0
  move.badge = tonumber(rec.type) or 0
  move.power = power >= HAS_NO_POWER and tostring(power) or "---"
  move.accuracy = accuracy > 0 and tostring(accuracy) or "---"
  move.category = self.category(move.id)
  move.words = oneLine(self.engine.SummaryData.moveDescription(move.id, move.name))
end

local function hearts(value) return value and value ~= NEVER and math.floor(value / 10) or 0 end

-- A move that another mod adds may not know about contests.
function SummaryMoves:inContest(move)
  local all = self.engine.Kit.loadLua(CONTEST)
  local own = all.moves[move.id]
  local effect = own and all.effects[own.effect] or {}
  move.badge = own and COOL + own.category or nil
  move.appeal, move.jam = hearts(effect.appeal), hearts(effect.jam)
  move.words = own and oneLine(self.engine.SummaryData.contestEffectDescription(effect)) or NO_USE
end

function SummaryMoves:move(id, isContest, points, most)
  local rec = self.engine.Pokemon.battleMove(id) or {}
  most = tonumber(most) or tonumber(rec.pp) or 0
  local name = self.engine.Pokemon.moveName(id) or ""
  local out = { id = id, name = name, most = most, points = tonumber(points) or most }
  if isContest then self:inContest(out) else self:inBattle(out, rec) end
  return out
end

-- By its place, from 1 to 4, and in the fifth the one it could learn.
function SummaryMoves:list(mon, newMove, isContest)
  local out = {}
  for place = 1, MOST do
    local entry = mon.moves and mon.moves[place]
    local id = self:idOf(entry)
    local points = type(entry) == "table" and entry.pp or mon.pp and mon.pp[place]
    if id then out[place] = self:move(id, isContest, points, mon.maxPp and mon.maxPp[place]) end
  end
  local id = newMove and self:idOf(newMove)
  if id then out[SummaryMoves.NEW] = self:move(id, isContest) end
  return out
end

-- How worried to be: "none" left, "few", or nil.
function SummaryMoves.worry(move)
  if move.points == 0 then return "none" end
  return move.points <= move.most / 4 and "few" or nil
end

return SummaryMoves
