-- What NEW GAME starts: the choice of a region, and then that region's
-- opening.  The engine's title screen runs it as it runs Emerald's.
local NewGame = {}
NewGame.__index = NewGame

-- `stories`: { card, begin(state, context) } in the order of the cards.
-- `choose(cards)` makes the screen that asks.
function NewGame.new(stories, choose, state, context)
  local cards = {}
  for i, story in ipairs(stories) do cards[i] = story.card end
  return setmetatable({ stories = stories, state = state, context = context, asking = choose(cards) }, NewGame)
end

-- What the title screen has to do next: "menu", or the new game.
function NewGame:update(input, dt)
  if self.telling then return self.telling:update(input, dt) end
  local answer = self.asking:update(input, dt)
  if answer == nil then return nil end
  if answer == 0 then return "menu" end
  self.telling = self.stories[answer].begin(self.state, self.context)
  return nil
end

function NewGame:draw() (self.telling or self.asking):draw() end

function NewGame:destroy()
  if self.telling and self.telling.destroy then self.telling:destroy() end
end

return NewGame
