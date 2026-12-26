-- What NEW GAME starts: the choice of a region, then who the player is, and
-- then that region's opening.  The engine's title screen runs it as it runs
-- Emerald's.
local NewGame = {}
NewGame.__index = NewGame

-- `stories`: { card, character, begin(state, context) } in the order of the
-- cards; `character` is who is pointed at first there.  `screens` makes what
-- asks: `region(cards, cursor)` and `character(cursor)`; `music(on)` plays while
-- they ask, until the opening's own; `chosen(number)` is told who was chosen.
function NewGame.new(stories, screens, state, context)
  local self = setmetatable({ stories = stories, screens = screens, state = state, context = context, cards = {} },
    NewGame)
  for i, story in ipairs(stories) do self.cards[i] = story.card end
  screens.music(true)
  self.asking = screens.region(self.cards)
  return self
end

function NewGame:regionAnswered(answer)
  if answer == 0 then
    self.screens.music(false)
    return "menu"
  end
  self.region = answer
  self.asking = self.screens.character(self.stories[answer].character)
end

function NewGame:characterAnswered(answer)
  if answer == 0 then
    self.asking = self.screens.region(self.cards, self.region)
    self.region = nil
    return
  end
  self.screens.chosen(answer)
  self.telling = self.stories[self.region].begin(self.state, self.context)
end

-- What the title screen has to do next: "menu", or the new game.
function NewGame:update(input, dt)
  if self.telling then return self.telling:update(input, dt) end
  local answer = self.asking:update(input, dt)
  if answer == nil then return nil end
  if self.region then return self:characterAnswered(answer) end
  return self:regionAnswered(answer)
end

function NewGame:draw() (self.telling or self.asking):draw() end

function NewGame:destroy()
  if self.telling and self.telling.destroy then self.telling:destroy() end
end

return NewGame
