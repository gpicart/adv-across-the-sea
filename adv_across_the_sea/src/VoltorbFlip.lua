-- The rules of VOLTORB FLIP, HeartGold's game of cards: twenty-five of them
-- face down, with the sum and the VOLTORB of each line written beside it.
-- Each card multiplies the coins of the round, and a VOLTORB takes them all.
-- How it is played is in src/VoltorbFlipScreen.lua.
local VoltorbFlip = {}
VoltorbFlip.__index = VoltorbFlip

VoltorbFlip.SIDE, VoltorbFlip.LAST = 5, 8 -- cards in a line, and levels

-- For each level what a board may have: cards of 2, cards of 3 and VOLTORB.
local BOARDS = {
  { { 3, 1, 6 }, { 0, 3, 6 }, { 5, 0, 6 }, { 2, 2, 6 }, { 4, 1, 6 } },
  { { 1, 3, 7 }, { 6, 0, 7 }, { 3, 2, 7 }, { 0, 4, 7 }, { 5, 1, 7 } },
  { { 2, 3, 8 }, { 7, 0, 8 }, { 4, 2, 8 }, { 1, 4, 8 }, { 6, 1, 8 } },
  { { 3, 3, 8 }, { 0, 5, 8 }, { 8, 0, 10 }, { 5, 2, 10 }, { 2, 4, 10 } },
  { { 7, 1, 10 }, { 4, 3, 10 }, { 1, 5, 10 }, { 9, 0, 10 }, { 6, 2, 10 } },
  { { 3, 4, 10 }, { 0, 6, 10 }, { 8, 1, 10 }, { 5, 3, 10 }, { 2, 5, 10 } },
  { { 7, 2, 10 }, { 4, 4, 10 }, { 1, 6, 13 }, { 9, 1, 13 }, { 6, 3, 10 } },
  { { 0, 7, 10 }, { 8, 2, 10 }, { 5, 4, 10 }, { 2, 6, 10 }, { 7, 3, 10 } },
}
VoltorbFlip.BOARDS = BOARDS

local SIDE, VOLTORB = VoltorbFlip.SIDE, 0
local CARDS = SIDE * SIDE
local FIVE_IN_A_ROW, MANY = 5, 8 -- rounds won with so many cards lead to the last level

-- `random(n)`: from 1 to n.
function VoltorbFlip.new(random)
  local self = setmetatable({ random = random, level = 1, streak = 0 }, VoltorbFlip)
  self:deal()
  return self
end

local function shuffled(values, random)
  for i = #values, 2, -1 do
    local j = random(i)
    values[i], values[j] = values[j], values[i]
  end
  return values
end

function VoltorbFlip:deal()
  local board, values = BOARDS[self.level][self.random(#BOARDS[self.level])], {}
  for value, count in pairs({ [2] = board[1], [3] = board[2], [VOLTORB] = board[3] }) do
    for _ = 1, count do values[#values + 1] = value end
  end
  table.sort(values)
  while #values < CARDS do values[#values + 1] = 1 end
  self.cards, self.left = {}, board[1] + board[2]
  for i, value in ipairs(shuffled(values, self.random)) do self.cards[i] = { value = value, notes = {} } end
  self.coins, self.found, self.state = 0, 0, "playing"
end

-- Cells are counted from 0.
function VoltorbFlip:cardAt(x, y) return self.cards[y * SIDE + x + 1] end

-- The sum of a line and how many VOLTORB are in it.
local function tally(self, cardOf)
  local sum, voltorb = 0, 0
  for i = 0, SIDE - 1 do
    local value = cardOf(self, i).value
    sum, voltorb = sum + value, voltorb + (value == VOLTORB and 1 or 0)
  end
  return sum, voltorb
end

function VoltorbFlip:row(y) return tally(self, function(_, x) return self:cardAt(x, y) end) end

function VoltorbFlip:column(x) return tally(self, function(_, y) return self:cardAt(x, y) end) end

-- Whoever does it five times over, with many cards each, plays the last level.
function VoltorbFlip:win()
  self.streak = self.found >= MANY and self.streak + 1 or 0
  self.state = "won"
  self.next = self.streak >= FIVE_IN_A_ROW and VoltorbFlip.LAST or math.min(self.level + 1, VoltorbFlip.LAST - 1)
  self.next = math.max(self.next, self.level)
end

-- With fewer cards than the level, down to as many as there were.
function VoltorbFlip:fall()
  self.streak = 0
  self.next = math.max(1, math.min(self.level, self.found))
end

-- The value it had, or nil when it was already seen.
function VoltorbFlip:flip(x, y)
  local card = self:cardAt(x, y)
  if card.seen or self.state ~= "playing" then return nil end
  card.seen = true
  if card.value == VOLTORB then
    self.coins, self.state = 0, "lost"
    self:fall()
    return VOLTORB
  end
  self.coins, self.found = math.max(self.coins, 1) * card.value, self.found + 1
  if card.value > 1 then self.left = self.left - 1 end
  if self.left == 0 then self:win() end
  return card.value
end

-- What the player thinks there is under a card: written, or rubbed out.
function VoltorbFlip:note(x, y, value)
  local card = self:cardAt(x, y)
  if card.seen then return false end
  card.notes[value] = not card.notes[value] or nil
  return true
end

-- The coins so far are kept.
function VoltorbFlip:leave()
  self.state = "left"
  self:fall()
end

function VoltorbFlip:nextRound()
  self.level = self.next
  self:deal()
end

return VoltorbFlip
