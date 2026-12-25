-- The moves of a trainer's Pokemon that went up some levels.  One that was
-- given moves keeps them and learns at most two of those met on the way, the
-- newest first: in a free slot, or an attack instead of a weaker one.  The
-- rule of Advance Scaling (gpicart/adv-challenge, src/Scaling.lua).
local LearnedMoves = {}

local MOST, SLOTS = 2, 4

-- Those `species` learns in (from, to], newest first, each once.
local function onTheWay(learnset, from, to)
  local rows = {}
  for i, row in ipairs(learnset or {}) do
    local level, move = tonumber(row.level or row[1]), tonumber(row.move or row[2])
    if level and move and move > 0 and level > from and level <= to then
      rows[#rows + 1] = { level = level, move = move, at = i }
    end
  end
  table.sort(rows, function(a, b)
    if a.level ~= b.level then return a.level > b.level end
    return a.at > b.at
  end)
  return rows
end

-- The slot of the weakest attack that was there from the start, if this one
-- is stronger.  Moves without a power of their own (0 or 1) are never taken.
local function weaker(moves, isNew, power, strength)
  local slot, least = nil, strength
  for i, move in ipairs(moves) do
    local own = power(move)
    if own > 1 and own < least and not isNew[i] then slot, least = i, own end
  end
  return slot
end

local function has(moves, move)
  for _, own in ipairs(moves) do
    if own == move then return true end
  end
  return false
end

-- `moves` is changed in place.  `power(move)`: 0 for one that does no damage.
function LearnedMoves.learn(moves, learnset, power, from, to)
  local isNew, count = {}, 0
  for _, row in ipairs(onTheWay(learnset, from, to)) do
    if count == MOST then return end
    local slot = not has(moves, row.move)
      and (#moves < SLOTS and #moves + 1 or weaker(moves, isNew, power, power(row.move)))
    if slot then
      moves[slot], isNew[slot], count = row.move, true, count + 1
    end
  end
end

return LearnedMoves
