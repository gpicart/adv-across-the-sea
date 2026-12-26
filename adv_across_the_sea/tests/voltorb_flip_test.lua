-- The rules of VOLTORB FLIP: its boards, the coins, and the levels.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local VoltorbFlip = Kit.module("VoltorbFlip")
local SIDE = VoltorbFlip.SIDE

local seed = 7
local function random(n)
  seed = (seed * 1103 + 12345) % 65521
  return seed % n + 1
end

-- Turns so many cards of a kind.
local function turn(game, isWanted, count)
  for y = 0, SIDE - 1 do
    for x = 0, SIDE - 1 do
      local card = game:cardAt(x, y)
      if count > 0 and not card.seen and isWanted(card.value) then
        game:flip(x, y)
        count = count - 1
      end
    end
  end
end
local function high(value) return value > 1 end
local function one(value) return value == 1 end
local function voltorb(value) return value == 0 end

for level, boards in ipairs(VoltorbFlip.BOARDS) do
  t.equal(#boards, 5, "five boards for level " .. level)
  local game = VoltorbFlip.new(random)
  game.level = level
  for _ = 1, 20 do
    game:deal()
    local sums, voltorbs = 0, 0
    for i = 0, SIDE - 1 do
      local sum, count = game:row(i)
      local down, under = game:column(i)
      sums, voltorbs = sums + sum - down, voltorbs + count - under
    end
    t.check(sums == 0 and voltorbs == 0, "rows and columns say the same")
    turn(game, high, 25)
    t.equal(game.state, "won", "every 2 and 3 is enough")
    local twos, threes = 0, 0
    for _, card in ipairs(game.cards) do
      twos, threes = twos + (card.value == 2 and 1 or 0), threes + (card.value == 3 and 1 or 0)
    end
    t.equal(game.coins, 2 ^ twos * 3 ^ threes, "all multiplied")
  end
end

local game = VoltorbFlip.new(random)
t.equal(game.level, 1, "from the first level")
turn(game, one, 1)
t.equal(game.coins, 1, "a 1 is one coin")
t.check(game:note(0, 0, 3) == not game:cardAt(0, 0).seen, "one writes on what is not seen")
turn(game, high, 25)
game:nextRound()
t.equal(game.level, 2, "one more after a round won")
game.level = 6
game:deal()
turn(game, one, 2)
turn(game, voltorb, 1)
t.equal(game.state, "lost", "a VOLTORB ends it")
t.equal(game.coins, 0, "and takes the coins")
t.equal(game:flip(0, 0), nil, "nothing more is turned")
game:nextRound()
t.equal(game.level, 2, "down to as many as were turned")
turn(game, voltorb, 1)
t.equal(game.next, 1, "never under the first")

game.level = 7
for round = 1, 5 do
  game:deal()
  turn(game, one, 6)
  turn(game, high, 25)
  t.equal(game.next, round == 5 and 8 or 7, "the last level comes after five")
end
game.level = 3
game:deal()
turn(game, high, 2)
local coins = game.coins
game:leave()
t.check(coins > 1 and game.coins == coins, "who leaves keeps the coins")

t.finish()
