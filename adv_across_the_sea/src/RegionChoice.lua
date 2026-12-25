-- NEW GAME asks where the story begins: a card for each region, with the
-- professor who tells its opening.  Drawn with Emerald's own frames.
local RegionChoice = {}
RegionChoice.__index = RegionChoice

local QUESTION = "Where does your story begin?"
local WIDTH, HEIGHT = 240, 160
-- In tiles of 8: the inside of a card, and the box of the question.
local CARD = { top = 1, width = 12, height = 12, gap = 2 }
local BOX = { left = 2, top = 15, width = 27, height = 4 }
local PORTRAIT = 64
local BEHIND = { 0.62, 0.82, 0.72 }
local SHADE = 7 / 16 -- what is not chosen, as in the main menu
local FADE = 16

-- `cards`: { name, professor, picture() } in the order they are shown.
-- `engine`: Kit, Font and PalFade.  `cursor`: the card pointed at.
function RegionChoice.new(cards, engine, cursor)
  local pal = engine.PalFade.new()
  pal:beginFade(engine.PalFade.ALL, 0, FADE, 0, engine.PalFade.BLACK)
  return setmetatable({ cards = cards, engine = engine, pal = pal, step = engine.Kit.stepper(),
    cursor = cursor or 1 }, RegionChoice)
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

-- One frame.  The number of the card once it is chosen, 0 to go back.
function RegionChoice:frame(input)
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

-- The first tile of a card's inside, all of them centred.
function RegionChoice:left(index)
  local pitch = CARD.width + CARD.gap
  return math.floor((WIDTH / 8 - pitch * #self.cards + CARD.gap) / 2) + (index - 1) * pitch
end

function RegionChoice:centred(text, x, y, colors)
  local font = self.engine.Font
  font.draw(text, math.floor(x - font.measure(text) / 2), y, { colors = colors })
end

function RegionChoice:drawCard(index, colors)
  local card, left = self.cards[index], self:left(index)
  local x, y, width = left * 8, CARD.top * 8, CARD.width * 8
  self.engine.Kit.userFrame(left, CARD.top, CARD.width, CARD.height, 0, colors.bg)
  love.graphics.setColor(BEHIND)
  love.graphics.rectangle("fill", x, y, width, PORTRAIT)
  love.graphics.setColor(1, 1, 1, 1)
  local picture = card.picture()
  if picture then
    -- Oak's is taller: down to the waist.
    local quad = love.graphics.newQuad(0, 0, PORTRAIT, PORTRAIT, picture:getDimensions())
    love.graphics.draw(picture, quad, x + (width - PORTRAIT) / 2, y)
  end
  self:centred(card.name, x + width / 2, y + PORTRAIT + 2, colors)
  self:centred(card.professor, x + width / 2, y + PORTRAIT + 16, colors)
  if index ~= self.cursor then
    love.graphics.setColor(0, 0, 0, SHADE)
    love.graphics.rectangle("fill", x - 8, y - 8, width + 16, CARD.height * 8 + 16)
    love.graphics.setColor(1, 1, 1, 1)
  end
end

function RegionChoice:draw()
  local kit = self.engine.Kit
  local colors = kit.messageColors()
  local manifest = kit.manifest("title")
  local menu = manifest and manifest.palettes and manifest.palettes.mainMenuBg
  local back = kit.color555(menu and menu[1] or 0)
  love.graphics.clear(back[1], back[2], back[3], 1)
  for index in ipairs(self.cards) do self:drawCard(index, colors) end
  kit.birchDialogueFrame(BOX.left, BOX.top, BOX.width, BOX.height)
  self.engine.Font.draw(QUESTION, BOX.left * 8, BOX.top * 8 + 1, { colors = colors })
  kit.drawFade(self.pal, 0, WIDTH, HEIGHT)
end

return RegionChoice
