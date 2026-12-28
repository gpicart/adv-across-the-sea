-- Draws the first screen: the title's sea at sunset, a boarding pass for
-- each game, the ship that crosses as they are read, a line of words, and
-- under the picture the credit gen1recomp's licence asks for.
local BoardingPass = require("src.own.BoardingPass")
local Words = require("src.own.BoardingWords")

local BoardingView = {}
BoardingView.__index = BoardingView

local WIDTH, HEIGHT = 240, 160
local MOD_ART = "mods/adv_across_the_sea/art/title"
local PLATE = 136                     -- the row the words' plate begins at
local SHIP_FROM = -144                -- from the title's place for it: half out of the picture
local WAVE_STEP, SMOKE_STEP, FOAM_STEP, PICTURES = 14, 10, 7, 8
local NAVY, GOLD = { 29 / 255, 27 / 255, 75 / 255 }, { 232 / 255, 168 / 255, 56 / 255 }
local TONES = { plain = { 250 / 255, 236 / 255, 200 / 255 }, bad = { 1, 190 / 255, 170 / 255 } }
local QUIET = { 176 / 255, 160 / 255, 190 / 255 }
local CREDIT = {
  "Based on the Pokemon Gen 1 Recompilation Project by BOIS CLUB GAMES, LLC",
  "(https://github.com/bryanthaboi/gen1recomp)",
}

function BoardingView.new()
  local TitlePainter = require("mods.adv_across_the_sea.src.TitlePainter")
  local canvas = love.graphics.newCanvas(WIDTH, HEIGHT)
  canvas:setFilter("nearest", "nearest")
  return setmetatable({
    painter = TitlePainter.new(MOD_ART), fonts = Words.load("assets/own"), canvas = canvas,
  }, BoardingView)
end

function BoardingView:scene(screen)
  local frame, across = screen.frame, math.floor(SHIP_FROM * (1 - screen.ship) + 0.5)
  local painter = self.painter
  love.graphics.setColor(1, 1, 1)
  painter:put("land")
  painter:put("sea", math.floor(frame / WAVE_STEP) % PICTURES)
  painter:put("smoke", math.floor(frame / SMOKE_STEP) % PICTURES, across)
  painter:put("ship", 0, across, frame % 160 < 80 and 0 or 1)
  painter:put("foam", math.floor(frame / FOAM_STEP) % PICTURES, across)
end

function BoardingView:plate(screen)
  love.graphics.setColor(NAVY)
  love.graphics.rectangle("fill", 0, PLATE, WIDTH, HEIGHT - PLATE)
  love.graphics.setColor(GOLD)
  love.graphics.rectangle("fill", 0, PLATE, WIDTH, 1)
  Words.write(self.fonts.serif, screen.headline, WIDTH / 2, PLATE + 3, TONES[screen.tone], true)
  Words.write(self.fonts.small, screen.detail, WIDTH / 2, PLATE + 14, QUIET, true)
end

function BoardingView:picture(screen)
  love.graphics.setCanvas(self.canvas)
  love.graphics.clear(0, 0, 0, 1)
  self:scene(screen)
  for i, pass in ipairs(screen.passes) do
    BoardingPass.draw(self.fonts, pass, 8 + (i - 1) * (BoardingPass.WIDTH + 8), 10)
  end
  self:plate(screen)
  love.graphics.setCanvas()
end

-- The picture as large as whole pixels allow, with room under it.
local function placed(width, height)
  local room = math.max(52, math.floor(height * 0.12))
  local scale = math.max(1, math.floor(math.min(width / WIDTH, (height - room) / HEIGHT)))
  local x = math.floor((width - WIDTH * scale) / 2)
  local y = math.max(0, math.floor((height - room - HEIGHT * scale) / 2))
  return x, y, scale
end

function BoardingView:credit(width, top, scale)
  self.fine = self.fine or {}
  local size = math.max(13, math.floor(4.6 * scale))
  self.fine[size] = self.fine[size] or love.graphics.newFont(size)
  love.graphics.setFont(self.fine[size])
  for i, line in ipairs(CREDIT) do
    local shade = i == 1 and 0.96 or 0.84
    love.graphics.setColor(shade, shade * 0.95, math.min(1, shade * 1.06))
    love.graphics.printf(line, 0, top + (i - 1) * (size + 5), width, "center")
  end
end

-- screen = { passes, headline, detail, tone, ship (0 to 1), frame }
function BoardingView:draw(screen)
  self:picture(screen)
  local width, height = love.graphics.getDimensions()
  local x, y, scale = placed(width, height)
  love.graphics.clear(8 / 255, 6 / 255, 18 / 255, 1)
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(self.canvas, x, y, 0, scale, scale)
  self:credit(width, y + HEIGHT * scale + 8, scale)
  love.graphics.setColor(1, 1, 1)
end

return BoardingView
