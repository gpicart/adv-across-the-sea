-- NEW GAME asks where the story begins: left and right go from one region to
-- another, each with its professor.  How it looks is in src/RegionPicture.lua.
local RegionPicture = require((...):gsub("[^.]+$", "") .. "RegionPicture")

local RegionChoice = {}
RegionChoice.__index = RegionChoice

local QUESTION = "Where does your story begin?"
local FADE = 16
local OPENING, TURN = 30, 16 -- in frames: the regions coming in, and one opening

-- `cards`: { name, picture(), feet } in the order they are shown.  `engine`:
-- Kit, Font and PalFade.  `cursor`: the region pointed at.
function RegionChoice.new(cards, engine, cursor)
  local pal = engine.PalFade.new()
  pal:beginFade(engine.PalFade.ALL, 0, FADE, 0, engine.PalFade.BLACK)
  local open = {}
  cursor = cursor or 1
  for i in ipairs(cards) do open[i] = i == cursor and 1 or 0 end
  return setmetatable({ cards = cards, engine = engine, pal = pal, step = engine.Kit.stepper(), cursor = cursor,
    question = QUESTION, open = open, opening = 0, ticks = 0 }, RegionChoice)
end

function RegionChoice:leave(answer)
  self.engine.Kit.playSe("SE_SELECT")
  self.pal:beginFade(self.engine.PalFade.ALL, 0, 0, FADE, self.engine.PalFade.BLACK)
  self.answer = answer
end

function RegionChoice:move(by)
  local to = self.cursor + by
  if not self.cards[to] then return end
  self.engine.Kit.playSe("SE_SELECT")
  self.cursor = to
end

function RegionChoice:animate()
  self.ticks = self.ticks + 1
  self.opening = math.min(1, self.opening + 1 / OPENING)
  for i in ipairs(self.cards) do
    local by = i == self.cursor and 1 / TURN or -1 / TURN
    self.open[i] = math.max(0, math.min(1, self.open[i] + by))
  end
end

-- One frame.  The number of the card once it is chosen, 0 to go back.
function RegionChoice:frame(input)
  self:animate()
  self.pal:updateFade()
  if self.pal:fadeActive() then return nil end
  if self.answer then return self.answer end
  local new = input.new
  if new.a then self:leave(self.cursor)
  elseif new.b then self:leave(0)
  elseif new.left then self:move(-1)
  elseif new.right then self:move(1) end
  return nil
end

function RegionChoice:update(input, dt)
  self.step:collect(input)
  return self.step:run(dt, function(keys) return self:frame(keys) end)
end

function RegionChoice:drawPicture() RegionPicture.draw(self.engine.Font, self) end

function RegionChoice:draw()
  self:drawPicture()
  self.engine.Kit.drawFade(self.pal, 0, 240, 160)
end

return RegionChoice
