-- NEW GAME asks who the player is, once the region is chosen: everyone side by
-- side, and the one pointed at walks beside the question.
local CharacterChoice = {}
CharacterChoice.__index = CharacterChoice

local QUESTION = "Who are you?"
local WIDTH, HEIGHT = 240, 160
-- In tiles of 8: the inside of the frame, and the box of the question.
local FRAME = { left = 1, top = 1, width = 28, height = 12 }
local BOX = { left = 2, top = 15, width = 27, height = 4 }
local PORTRAIT = 64
local BEHIND = { 0.62, 0.82, 0.72 }
local SHADE = 7 / 16 -- those not chosen, as in the main menu
local FADE = 16
local WALKER = { x = 192, y = 120 }
local STEPS, PACE = { 3, 0, 4, 0 }, 8 -- frames of walking down, and how long each lasts

-- `rows`: { name, picture(), sheet } in the order they are shown.
-- `engine`: Kit, Font, OwSprites and PalFade.  `cursor`: who is pointed at.
function CharacterChoice.new(rows, engine, cursor)
  local pal = engine.PalFade.new()
  pal:beginFade(engine.PalFade.ALL, 0, FADE, 0, engine.PalFade.BLACK)
  return setmetatable({ rows = rows, engine = engine, pal = pal, step = engine.Kit.stepper(), cursor = cursor or 1,
    ticks = 0 }, CharacterChoice)
end

function CharacterChoice:leave(answer)
  self.engine.Kit.playSe("SE_SELECT")
  self.pal:beginFade(self.engine.PalFade.ALL, 0, 0, FADE, self.engine.PalFade.BLACK)
  self.answer = answer
end

function CharacterChoice:move(by)
  local to = self.cursor + by
  if not self.rows[to] then return end
  self.engine.Kit.playSe("SE_SELECT")
  self.cursor, self.ticks = to, 0
end

-- One frame.  The number of the row once it is chosen, 0 to go back.
function CharacterChoice:frame(input)
  self.ticks = self.ticks + 1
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

function CharacterChoice:update(input, dt)
  self.step:collect(input)
  return self.step:run(dt, function(keys) return self:frame(keys) end)
end

function CharacterChoice:drawRow(index, colors)
  local row, font = self.rows[index], self.engine.Font
  local width = FRAME.width * 8 / #self.rows
  local x, y = FRAME.left * 8 + (index - 1) * width, FRAME.top * 8
  love.graphics.setColor(BEHIND)
  love.graphics.rectangle("fill", x, y, width, PORTRAIT + 8)
  love.graphics.setColor(1, 1, 1, 1)
  local picture = row.picture()
  if picture then love.graphics.draw(picture, x + (width - PORTRAIT) / 2, y + 4) end
  font.draw(row.name, math.floor(x + (width - font.measure(row.name)) / 2), y + PORTRAIT + 13, { colors = colors })
  if index ~= self.cursor then
    love.graphics.setColor(0, 0, 0, SHADE)
    love.graphics.rectangle("fill", x, y, width, FRAME.height * 8)
    love.graphics.setColor(1, 1, 1, 1)
  end
end

function CharacterChoice:drawWalker()
  local sheet = self.engine.OwSprites.getDraw(self.rows[self.cursor].sheet)
  local quad = sheet and sheet.quads[STEPS[math.floor(self.ticks / PACE) % #STEPS + 1]]
  if quad then love.graphics.draw(sheet.image, quad, WALKER.x - sheet.width / 2, WALKER.y) end
end

function CharacterChoice:draw()
  local kit = self.engine.Kit
  local colors = kit.messageColors()
  local manifest = kit.manifest("title")
  local menu = manifest and manifest.palettes and manifest.palettes.mainMenuBg
  local back = kit.color555(menu and menu[1] or 0)
  love.graphics.clear(back[1], back[2], back[3], 1)
  kit.userFrame(FRAME.left, FRAME.top, FRAME.width, FRAME.height, 0, colors.bg)
  for index in ipairs(self.rows) do self:drawRow(index, colors) end
  kit.birchDialogueFrame(BOX.left, BOX.top, BOX.width, BOX.height)
  self.engine.Font.draw(QUESTION, BOX.left * 8, BOX.top * 8 + 1, { colors = colors })
  self:drawWalker()
  kit.drawFade(self.pal, 0, WIDTH, HEIGHT)
end

return CharacterChoice
