-- CONTEST HOUR, of Hoenn's RADIO: for one kind of CONTEST at a time, the
-- POKéBLOCKs that raise it, the BERRIES they are made of, a move that is worth
-- it and two that go together.  All of it is read from the game's own tables.
local ContestHour = {}
ContestHour.__index = ContestHour

local KINDS = {
  { name = "COOL", flavor = "spicy", block = "RED" }, { name = "BEAUTY", flavor = "dry", block = "BLUE" },
  { name = "CUTE", flavor = "sweet", block = "PINK" }, { name = "SMART", flavor = "bitter", block = "GREEN" },
  { name = "TOUGH", flavor = "sour", block = "YELLOW" },
}
local HEART, FINE = 10, 4 -- how much a heart is, and how many make a move worth telling
ContestHour.KINDS = KINDS

-- `random(n)` as math.random.
function ContestHour.new(engine, random)
  return setmetatable({ engine = engine, random = random or math.random, last = 0 }, ContestHour)
end

function ContestHour:oneOf(list) return list[self.random(#list)] end

-- The names of the BERRIES that taste more of `flavor` than of anything else.
function ContestHour:berries(flavor)
  local out = {}
  for _, berry in pairs(self.engine.BerryTrees.berries()) do
    local isIts = (berry[flavor] or 0) > 0
    for _, kind in ipairs(KINDS) do
      isIts = isIts and (kind.flavor == flavor or berry[kind.flavor] < berry[flavor])
    end
    if isIts then out[#out + 1] = berry.name end
  end
  table.sort(out)
  return out
end

function ContestHour:hearts(move) return math.floor(self.data.effects[move.effect].appeal / HEART) end

-- The moves of a kind that are worth telling: { id, hearts }.
function ContestHour:moves(category)
  local out = {}
  for id, move in pairs(self.data.moves) do
    if id > 0 and move.category == category and self:hearts(move) >= FINE then
      out[#out + 1] = { id = id, hearts = self:hearts(move) }
    end
  end
  table.sort(out, function(a, b) return a.id < b.id end)
  return out
end

-- Those that go together: { the first, the second }, the second of that kind.
function ContestHour:pairsOf(category)
  local starters, out = {}, {}
  for id, move in pairs(self.data.moves) do
    local which = move.comboStarterId
    if id > 0 and which ~= 0 then
      starters[which] = starters[which] or {}
      table.insert(starters[which], id)
    end
  end
  for id, move in pairs(self.data.moves) do
    for _, which in ipairs(id > 0 and move.category == category and move.comboMoves or {}) do
      for _, first in ipairs(starters[which] or {}) do out[#out + 1] = { first, id } end
    end
  end
  table.sort(out, function(a, b) return a[1] * 1000 + a[2] < b[1] * 1000 + b[2] end)
  return out
end

-- What is said of the next kind.
function ContestHour:round()
  self.data = self.data or self.engine.ContestRules.data()
  self.last = self.last % #KINDS + 1
  local kind, category, nameOf = KINDS[self.last], self.last - 1, self.engine.Pokemon.moveName
  local berries, move, two = self:berries(kind.flavor), self:oneOf(self:moves(category)),
    self:oneOf(self:pairsOf(category))
  local at = self.random(#berries)
  return {
    "LADY: Welcome to CONTEST HOUR!", ("LADY: Today, the %s CONTEST!"):format(kind.name),
    ("LADY: What it takes is %s POKéBLOCKs. They're %s!"):format(kind.flavor:upper(), kind.block),
    ("LADY: Blend %s or %s BERRIES, and there you are."):format(berries[at], berries[at % #berries + 1]),
    ("LADY: %s is worth %d hearts!"):format(nameOf(move.id), move.hearts),
    ("LADY: First %s, and then %s."):format(nameOf(two[1]), nameOf(two[2])),
    "LADY: The JUDGE loves those two together!",
    "LADY: But never the same move two times in a row! Good luck!",
  }
end

return ContestHour
