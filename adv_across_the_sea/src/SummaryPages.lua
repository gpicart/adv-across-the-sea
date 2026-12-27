-- The right side of the summary: INFO, STATS and an EGG's page, with what
-- src/SummaryFacts.lua says.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PadTypes = require(folder .. "PadTypes")
local PassPainter = require(folder .. "PassPainter")

local SummaryPages = {}
SummaryPages.__index = SummaryPages

local C, ink = PadPainter.COLORS, PadPainter.ink
local LEFT, RIGHT, VALUE = 93, 221, 128
local INFO = { type = 35, trainer = 49, nature = 62, item = 75, rule = 89, ability = 92, words = 104, met = 116 }
local STAT = { head = 32, rule = 43, first = 45, pitch = 11, value = 158, ev = 190, iv = 219, last = 112, foot = 114 }
local ICON = { size = 24, scale = 2 / 3, up = 3 }
local BAR = { y = 127, height = 2 }
local EGG = { found = 36, rule = 78, hatch = 84, pitch = 13 }
local BEST = 31
local SMALL = "383c54"
local INK = {
  label = ink("8c8268", nil, true), value = ink("383c54", "ece2c4"), red = ink("be2c2c", "ece2c4"),
  none = ink("b4a888", "f0e8d0"), word = ink(SMALL, nil, true), faint = ink("6c6858", nil, true),
  zero = ink("c4b488", nil, true), best = ink("28803c", nil, true),
  up = ink("c83c34", nil, true), down = ink("3c6cc4", nil, true),
}
local LEAN = { [1] = "up", [-1] = "down" }
local RIBBON = { colors = { e = "7c1820", r = "e0483c", l = "ff9a80", w = "fff4d0", y = "f0c040" }, rows = {
  "..eeee..", ".erllre.", "erwyywre", "elyyyyre", "elyyyyre", "erwyywre", ".errrre.", ".eeeeee.", ".ereere.",
  ".ee..ee." } }

function SummaryPages.new(engine, frame, pieces)
  return setmetatable({ engine = engine, frame = frame, pieces = pieces }, SummaryPages)
end

local function rule(y)
  love.graphics.setColor(PassPainter.color(C.rule))
  love.graphics.rectangle("fill", LEFT - 2, y, RIGHT - LEFT + 3, 1)
  love.graphics.setColor(1, 1, 1, 1)
end

function SummaryPages:right(text, x, y, look)
  self.frame.font.draw(text, x - self.frame.font.measure(text, look), y, look)
end

function SummaryPages:field(y, label, value, look)
  self.frame.font.draw(label, LEFT, y, INK.label)
  self.frame.font.draw(self.frame:fitted(value, RIGHT - VALUE, look), VALUE, y - 1, look)
end

-- The first of `ways` that fits.
function SummaryPages:shortest(ways, width, look)
  for _, words in ipairs(ways) do
    if self.frame.font.measure(words, look) <= width then return words end
  end
  return self.frame:fitted(ways[#ways], width, look)
end

function SummaryPages:drawRibbons(count)
  if count == 0 then return end
  self.ribbon = self.ribbon or PadPainter.picture(RIBBON)
  local text = "x" .. count
  local x = RIGHT - self.frame.font.measure(text, INK.word)
  self.frame.font.draw(text, x, INFO.nature, INK.word)
  love.graphics.draw(self.ribbon, x - 11, INFO.nature + 2)
end

function SummaryPages:drawItem(item)
  if not item then return self:field(INFO.item, "ITEM", "NONE", INK.none) end
  self:field(INFO.item, "ITEM", item.name, INK.value)
  self.pieces:drawItem(item.id, RIGHT - ICON.size * ICON.scale, INFO.item - ICON.up, ICON.scale)
end

function SummaryPages:drawInfo(facts)
  local font = self.frame.font
  font.draw("TYPE", LEFT, INFO.type, INK.label)
  for index, kind in ipairs(facts.types) do
    local x = VALUE + (index - 1) * PadTypes.WIDTH
    PadTypes.drawBadge(self.engine, self.frame, kind, x, INFO.type - 2)
  end
  if facts.number then self:right(facts.number, RIGHT, INFO.type, INK.label) end
  self:field(INFO.trainer, "OT", facts.trainer, INK.value)
  self:right(facts.id, RIGHT, INFO.trainer, INK.label)
  self:field(INFO.nature, "NATURE", facts.nature, INK.value)
  self:drawRibbons(facts.ribbons)
  self:drawItem(facts.item)
  rule(INFO.rule)
  self:field(INFO.ability, "ABILITY", facts.ability.name, INK.red)
  font.draw(self.frame:fitted(facts.ability.words, RIGHT - LEFT, INK.word), LEFT, INFO.words, INK.word)
  font.draw(self:shortest(facts.met, RIGHT - LEFT, INK.faint), LEFT, INFO.met, INK.faint)
end

function SummaryPages:drawStat(row, y)
  local lean = INK[LEAN[row.lean]]
  self.frame.font.draw(row.name, LEFT, y, lean or INK.label)
  self:right(row.value, STAT.value, y, lean or INK.word)
  self:right(tostring(row.ev), STAT.ev, y, row.ev > 0 and INK.word or INK.zero)
  self:right(tostring(row.iv), STAT.iv, y, row.iv >= BEST and INK.best or INK.word)
end

-- How much of the level is done.
local function drawBar(share)
  local width = RIGHT - LEFT
  love.graphics.setColor(PassPainter.color(C.rule))
  love.graphics.rectangle("fill", LEFT, BAR.y, width, BAR.height)
  love.graphics.setColor(PassPainter.color("4c90d8"))
  love.graphics.rectangle("fill", LEFT, BAR.y, math.floor(width * share), BAR.height)
  love.graphics.setColor(1, 1, 1, 1)
end

function SummaryPages:drawStats(facts)
  for _, head in ipairs({ { "STAT", STAT.value }, { "EV", STAT.ev }, { "IV", STAT.iv } }) do
    self:right(head[1], head[2], STAT.head, INK.label)
  end
  rule(STAT.rule)
  for index, row in ipairs(facts.rows) do self:drawStat(row, STAT.first - 1 + (index - 1) * STAT.pitch) end
  rule(STAT.last)
  self.frame.font.draw(("EVs %d/%d"):format(facts.total, facts.most), LEFT, STAT.foot, INK.label)
  local left = facts.experience.left
  self:right(left and "NEXT " .. left or "TOP LEVEL", STAT.iv, STAT.foot, INK.label)
  drawBar(facts.experience.share)
end

function SummaryPages:paragraph(text, y, look)
  local at = y
  for line in (self.frame.font.wrap(text, RIGHT - LEFT, look) .. "\n"):gmatch("(.-)\n") do
    self.frame.font.draw(line, LEFT, at, look)
    at = at + EGG.pitch
  end
end

function SummaryPages:drawEgg(facts)
  self:paragraph(facts.found, EGG.found, INK.word)
  rule(EGG.rule)
  self:paragraph(facts.hatch, EGG.hatch, INK.faint)
end

return SummaryPages
