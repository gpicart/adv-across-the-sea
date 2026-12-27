-- The card of the POKéMON, on the left of the team and of every page of the
-- summary: its picture in a window, its name, its level and its marks.
local folder = (...):gsub("[^.]+$", "")
local Padlock = require(folder .. "Padlock")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local SummaryCard = {}
SummaryCard.__index = SummaryCard

local C, ink = PadPainter.COLORS, PadPainter.ink
local CARD = { x = 17, y = 34, width = 70, height = 94 }
local WINDOW = { x = 20, y = 36, width = 64, height = 64 }
local NAME_Y, LEVEL_Y = 100, 112
local SHEET, STATUS, BALL = "rse/summary", { width = 32, height = 8 }, 16
local SKY = { "8cc8ee", "9cd0f0", "acd8f2", "bce2f5", "cceaf7", "daf1f9" }
local INK = { name = ink("be2c2c", "e4d4ac", true), level = ink("383c54", nil, true) }
local SIGNS = {
  M = { colors = { o = "3c78d8" }, rows = {
    "....oooo", "......oo", ".....o.o", "..ooo..o", ".o...o..", "o.....o.", "o.....o.", ".o...o..", "..ooo..." } },
  F = { colors = { o = "dc4858" }, rows = {
    "..ooo..", ".o...o.", "o.....o", "o.....o", ".o...o.", "..ooo..", "...o...", ".ooooo.", "...o..." } },
}
local SHINY = { colors = { e = "8a5a10", y = "ffd840", w = "fffbd8" }, rows = {
  ".....e.....", "....eye....", "....eye....", "eeeeywyeeee", ".eyywwwyye.", "..eywwwye..", "..eyywyye..",
  ".eyyeyeyye.", ".eye...eye.", ".e.......e." } }
-- It had POKéRUS, and is well.
local CURED = { colors = { e = "7c2c58", p = "f088b8", w = "ffffff", k = "401830" }, rows = {
  "..eeeee..", ".epwpppe.", "epwpppppe", "eppkpkppe", "eppkpkppe", "eppppppe.", "epkpppkpe", ".epkkkpe.",
  "..eeeee.." } }

-- `pieces`: src/PadPieces.lua; `skin`: the engine's summary, which moves the
-- picture; without it the picture is still.
function SummaryCard.new(engine, frame, pieces, skin)
  return setmetatable({ engine = engine, frame = frame, pieces = pieces, skin = skin }, SummaryCard)
end

local function window()
  local on = PassPainter.new(WINDOW.width + 2, WINDOW.height + 2)
  on:bands(SKY, 0, on.height)
  for y = 0, on.height - 1 do
    local x = 34 - math.floor(y / 2)
    on:rect("d4eefa", x, y, 4, 1)
    on:rect("d4eefa", x + 9, y, 2, 1)
  end
  for _, edge in ipairs({ { 0, 0, on.width, 1 }, { 0, on.height - 1, on.width, 1 }, { 0, 0, 1, on.height },
    { on.width - 1, 0, 1, on.height } }) do
    on:rect(C.deep, unpack(edge))
  end
  return on:image()
end

local function paint()
  local picture = PadPainter.picture
  return { window = window(), shiny = picture(SHINY), cured = picture(CURED),
    signs = { M = picture(SIGNS.M), F = picture(SIGNS.F) } }
end

-- The engine's animation, if there is one on; the picture still otherwise.
function SummaryCard:drawPicture(menu, card)
  local engine, state = self.engine, self.skin and self.skin._st or {}
  local x, y = WINDOW.x + WINDOW.width / 2, WINDOW.y + WINDOW.height - 32
  if self.skin and engine.MonAnim.enabled() and not state.monWatch then self.skin.watchMonAnim(menu) end
  local front = engine.Pokemon.monFrontPic(card.mon)
  if not front then return end
  local sprite = state.monSprite
  if sprite and sprite.mon == card.mon then
    local moved = engine.MonAnim.framePic(engine.Pokemon.monPicSpecies(card.mon), sprite.frame, card.isShiny,
      "summary_anim", card.mon)
    return engine.MonAnim.draw(sprite, (moved or front).image, x, y)
  end
  local fixed = engine.Kit.manifest(SHEET).noFlip[tonumber(engine.Pokemon.speciesOf(card.mon)) or -1]
  local way = (card.isEgg or fixed) and 1 or -1
  love.graphics.draw(front.image, x, y, 0, way, 1, front.w / 2, front.h / 2)
end

-- Nothing of it out of the window, however high it jumps.
function SummaryCard:drawWindow(menu, card)
  love.graphics.draw(self.art.window, WINDOW.x - 1, WINDOW.y - 1)
  self.pieces.within(WINDOW.x, WINDOW.y, WINDOW.width, WINDOW.height, function()
    self:drawPicture(menu, card)
    if card.isLocked then Padlock.over(WINDOW.x, WINDOW.y, WINDOW.width, WINDOW.height) end
  end)
end

function SummaryCard:drawFrameOf(sheet, frame, x, y)
  local image = self.engine.Kit.image(sheet.png)
  local quad = love.graphics.newQuad(0, frame * sheet.h, sheet.w, sheet.h, image:getDimensions())
  love.graphics.draw(image, quad, x, y)
end

-- The badge of a state, by the engine's number.
function SummaryCard:drawAilment(ailment, x, y)
  self:drawFrameOf(self.engine.Kit.manifest(SHEET).status, ailment - 1, x, y)
end

-- What it has on it: marks and shine above, its state below.
function SummaryCard:drawMarks(card)
  local sheets = self.engine.Kit.manifest(SHEET)
  if card.markings > 0 then
    love.graphics.draw(self.pieces:box(36, 12, C.navy, C.deep), WINDOW.x, WINDOW.y)
    self:drawFrameOf(sheets.markings, card.markings, WINDOW.x + 2, WINDOW.y + 2)
  end
  if card.isShiny then love.graphics.draw(self.art.shiny, WINDOW.x + WINDOW.width - 13, WINDOW.y + 2) end
  local bottom = WINDOW.y + WINDOW.height
  if card.ailment > 0 then
    self:drawAilment(card.ailment, WINDOW.x + 1, bottom - STATUS.height - 1)
  elseif card.wasSick then
    love.graphics.draw(self.art.cured, WINDOW.x + 2, bottom - 11)
  end
end

-- The BALL, the level and the sign, together in the middle.
function SummaryCard:drawLevel(card)
  local font = self.frame.font
  local level, sign = card.level and "Lv" .. card.level or "", self.art.signs[card.gender]
  local width = BALL + 2 + font.measure(level, INK.level) + (sign and sign:getWidth() + 4 or 0)
  local x = math.floor(CARD.x + (CARD.width - width) / 2)
  local image, quad = self.engine.BattleUi.ballQuad(card.ball, 0)
  if image then love.graphics.draw(image, quad, x, LEVEL_Y - 1) end
  x = x + BALL + 2
  font.draw(level, x, LEVEL_Y, INK.level)
  if sign then love.graphics.draw(sign, x + font.measure(level, INK.level) + 4, LEVEL_Y + 2) end
end

-- With no POKéMON: a picture in its place, a name and what goes under it.
function SummaryCard:drawPlace(picture, name, note)
  self.art = self.art or paint()
  self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
  love.graphics.draw(self.art.window, WINDOW.x - 1, WINDOW.y - 1)
  love.graphics.draw(picture, WINDOW.x + math.floor((WINDOW.width - picture:getWidth()) / 2),
    WINDOW.y + math.floor((WINDOW.height - picture:getHeight()) / 2) + 2)
  self.frame:middle(self.frame:fitted(name, CARD.width - 4, INK.name), CARD.x, NAME_Y, CARD.width, INK.name)
  self.frame:middle(note, CARD.x, LEVEL_Y, CARD.width, INK.level)
end

function SummaryCard:draw(menu, card)
  self.art = self.art or paint()
  self.pieces:drawCard(CARD.x, CARD.y, CARD.width, CARD.height)
  self:drawWindow(menu, card)
  if not card.isEgg then self:drawMarks(card) end
  self.frame:middle(self.frame:fitted(card.name, CARD.width - 4, INK.name), CARD.x, NAME_Y, CARD.width, INK.name)
  self:drawLevel(card)
end

return SummaryCard
