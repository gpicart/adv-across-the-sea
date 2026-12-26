-- Playing VOLTORB FLIP (src/VoltorbFlip.lua): A turns the card under the hand,
-- SELECT brings the memo to write on them, and B goes away with the coins of
-- the round.  How it looks is in src/VoltorbFlipPicture.lua.
local folder = (...):gsub("[^.]+$", "")
local VoltorbFlip = require(folder .. "VoltorbFlip")
local VoltorbFlipPicture = require(folder .. "VoltorbFlipPicture")

local VoltorbFlipScreen = {}
VoltorbFlipScreen.__index = VoltorbFlipScreen

local LAYER = "across_the_sea_voltorb_flip"
local FADE, TURN, BLAST, WAIT = 16, 14, 44, 30 -- frames
local SIDE, VOLTORB, MARKS = VoltorbFlip.SIDE, 0, 4
local WAYS = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local KEYS = { play = { { "A", "Flip" }, { "SELECT", "Memo" }, { "B", "Quit" } },
  quit = { { "A", "Yes" }, { "B", "No" } }, over = { { "A", "Next" }, { "B", "Quit" } } }

-- `purse`: { get(), add(coins) }, the coins of the player.
function VoltorbFlipScreen.new(engine, purse, random)
  local pal = engine.PalFade.new()
  pal:beginFade(engine.PalFade.ALL, 0, FADE, 0, engine.PalFade.BLACK)
  local self = setmetatable({ engine = engine, purse = purse, pal = pal, step = engine.Kit.stepper(), ticks = 0,
    x = 0, y = 0, mark = VOLTORB, mode = "play", age = 0, game = VoltorbFlip.new(random),
    picture = VoltorbFlipPicture.new(engine.Font) }, VoltorbFlipScreen)
  self.picture:deal(self.game)
  return self
end

function VoltorbFlipScreen:sound(name) self.engine.Kit.playSe(name) end

function VoltorbFlipScreen:turnTo(mode) self.mode, self.age = mode, 0 end

function VoltorbFlipScreen:leave()
  self.pal:beginFade(self.engine.PalFade.ALL, 0, 0, FADE, self.engine.PalFade.BLACK)
  self.isLeft = true
end

-- One cell further, and around the edges.
function VoltorbFlipScreen:move(new)
  for way, by in pairs(WAYS) do
    if new[way] then
      self.x, self.y = (self.x + by[1]) % SIDE, (self.y + by[2]) % SIDE
      self:sound("SE_SELECT")
    end
  end
end

local MODES = {}

function MODES.play(self, new)
  if new.a and not self.game:cardAt(self.x, self.y).seen then
    self:sound("SE_RG_CARD_FLIP")
    self:turnTo("turning")
  elseif new.select then
    self:turnTo("memo")
  elseif new.b then
    self:turnTo("quit")
  else
    self:move(new)
  end
end

function MODES.memo(self, new)
  if new.a then
    if self.game:note(self.x, self.y, self.mark) then self:sound("SE_SELECT") end
  elseif new.l or new.r or new.start then
    self.mark = (self.mark + (new.l and -1 or 1)) % MARKS
    self:sound("SE_SELECT")
  elseif new.b or new.select then
    self:turnTo("play")
  else
    self:move(new)
  end
end

function MODES.quit(self, new)
  if new.b then return self:turnTo("play") end
  if not new.a then return end
  self.purse.add(self.game.coins)
  self.game:leave()
  self:leave()
end

-- The card is seen once it is half way round.
function MODES.turning(self)
  if self.age < TURN then return end
  local value = self.game:flip(self.x, self.y)
  if value == VOLTORB then
    self:sound("SE_M_EXPLOSION")
    return self:turnTo("blast")
  end
  if self.game.state ~= "won" then return self:turnTo("play") end
  self:sound("SE_SUCCESS")
  self.purse.add(self.game.coins)
  self:turnTo("over")
end

function MODES.blast(self)
  if self.age >= BLAST then self:turnTo("over") end
end

function MODES.over(self, new)
  if self.age < WAIT then return end
  if new.b then return self:leave() end
  if not new.a then return end
  self.game:nextRound()
  self.picture:deal(self.game)
  self:turnTo("play")
end

-- One frame.  True once it is left.
function VoltorbFlipScreen:frame(input)
  self.ticks = self.ticks + 1
  self.pal:updateFade()
  if self.pal:fadeActive() then return false end
  if self.isLeft then return true end
  self.age = self.age + 1
  MODES[self.mode](self, input.new)
  return false
end

function VoltorbFlipScreen:says()
  local game = self.game
  if self.mode == "quit" then
    return game.coins > 0 and { "Quit with", ("%d COINS?"):format(game.coins) } or { "Quit now?" }
  end
  local first = game.state == "won" and ("%d COINS!"):format(game.coins) or "Oh no…"
  return { first, "Next: Lv. " .. game.next }
end

function VoltorbFlipScreen:drawPanel()
  local picture, mode = self.picture, self.mode
  picture:sums(self.game, self.purse.get())
  if mode == "memo" then return picture:memo(self.mark) end
  if mode == "quit" or mode == "over" then return picture:foot(KEYS[mode], self:says()) end
  picture:foot(KEYS.play)
end

function VoltorbFlipScreen:draw()
  local picture, mode = self.picture, self.mode
  local turning = mode == "turning" and { x = self.x, y = self.y, share = math.min(1, self.age / TURN) } or nil
  picture:board(self.game, turning, mode == "over")
  self:drawPanel()
  if mode == "blast" then picture.blast(self.x, self.y, self.age / BLAST) end
  if mode == "play" or mode == "memo" then picture.handAt(self.x, self.y, self.ticks) end
  self.engine.Kit.drawFade(self.pal, 0, 240, 160)
end

-- On top of the map, until it is left.
function VoltorbFlipScreen.open(engine, purse, random, done)
  local screen, host = VoltorbFlipScreen.new(engine, purse, random), {}
  function host.handleInput(input) screen.step:collect(input) end
  function host.update(dt)
    if not screen.step:run(dt, function(keys) return screen:frame(keys) or nil end) then return end
    engine.Stack.pop(LAYER)
    done()
  end
  function host.draw() screen:draw() end
  engine.Stack.push(LAYER, host, { hideBelow = true, fullscreen = true })
  return screen
end

return VoltorbFlipScreen
