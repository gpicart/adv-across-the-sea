-- NEW GAME asks who the player is, once the region is chosen: everyone stands
-- in the scenery of where they are from, as in the choice of the region
-- (src/RegionChoice.lua), and the one pointed at walks beside the question.
local RegionChoice = require((...):gsub("[^.]+$", "") .. "RegionChoice")

local CharacterChoice = setmetatable({}, { __index = RegionChoice })
CharacterChoice.__index = CharacterChoice

local QUESTION = "Who are you?"
local WIDTH, HEIGHT = 240, 160
local WIDER = 44 -- the one pointed at, than their share of the screen
local FEET, APART = 64, 44 -- in their pictures; and of two from the same place
local WALKER = { x = 178, y = 127 }
local STEPS, PACE = { 3, 0, 4, 0 }, 8 -- frames of walking down, and how long each lasts

-- `rows`: { name, place, picture(), sheet } in the order they are shown, with
-- those of a region together; `place` is its name.  `engine`: Kit, Font,
-- OwSprites and PalFade.  `cursor`: who is pointed at.
function CharacterChoice.new(rows, engine, cursor)
  local cards = {}
  for i, row in ipairs(rows) do
    local second = i > 1 and rows[i - 1].place == row.place
    cards[i] = { name = row.name, place = row.place, picture = row.picture, sheet = row.sheet, feet = FEET,
      shift = second and APART or -APART }
  end
  local self = setmetatable(RegionChoice.new(cards, engine, cursor), CharacterChoice)
  self.question, self.wider = QUESTION, WIDER
  return self
end

function CharacterChoice:drawWalker()
  local sheet = self.engine.OwSprites.getDraw(self.cards[self.cursor].sheet)
  local quad = sheet and sheet.quads[STEPS[math.floor(self.ticks / PACE) % #STEPS + 1]]
  if quad then love.graphics.draw(sheet.image, quad, WALKER.x - sheet.width / 2, WALKER.y) end
end

function CharacterChoice:draw()
  self:drawPicture()
  self:drawWalker()
  self.engine.Kit.drawFade(self.pal, 0, WIDTH, HEIGHT)
end

return CharacterChoice
