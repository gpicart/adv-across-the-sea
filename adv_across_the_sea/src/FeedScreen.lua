-- Draws who eats a POKéBLOCK, on the POKéPAD (src/PadPokeblocks.lua): the
-- POKéMON's card and its condition, as CONTESTS has them.
local folder = (...):gsub("[^.]+$", "")
local ConditionGraph = require(folder .. "ConditionGraph")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PokeblockPictures = require(folder .. "PokeblockPictures")
local SummaryCard = require(folder .. "SummaryCard")
local SummaryFacts = require(folder .. "SummaryFacts")

local FeedScreen = {}
FeedScreen.__index = FeedScreen

local PANEL, S, ink = ConditionGraph.PANEL, PadPainter.SCREEN, PadPainter.ink
local WIDTH, HEIGHT = 240, 160
local INK = { word = ink("5c5c6c", nil, true), likes = ink("be2c2c", nil, true), hates = ink("3c5a9c", nil, true) }
local TASTE = { [1] = { "Likes it", "likes" }, [-1] = { "Dislikes it", "hates" } }
local KEYS = { { "A", "Give it" }, { "^v", "POKéMON" }, { "B", "Back" } }
local AFTER = { { "A", "Go on" } }

function FeedScreen.new(engine, frame)
  local pieces = PadPieces.new(frame.font)
  return setmetatable({ frame = frame, pieces = pieces, facts = SummaryFacts.new(engine),
    card = SummaryCard.new(engine, frame, pieces), graph = ConditionGraph.new(frame),
    pictures = PokeblockPictures.new() }, FeedScreen)
end

-- Its nature and, under it, what it makes of this flavour.
function FeedScreen:drawTaste(view)
  local font, taste = self.frame.font, TASTE[view.taste]
  font.draw(self.frame:fitted(view.nature, 38, INK.word), PANEL.x + 4, PANEL.y + 1, INK.word)
  if not taste then return end
  font.draw(taste[1], PANEL.x + 4, PANEL.y + 12, INK[taste[2]])
end

function FeedScreen:paint(view)
  local pieces, own = self.pieces, { _playerState = view.session }
  pieces:drawTitle(view.block.name)
  self.pictures:drawSmall(view.block.color, S.x + S.width - 14, S.y + 4)
  self.card:draw(own, self.facts:card(view.mon, own))
  self.graph:set(view.conditions)
  self.graph:draw(pieces, view.conditions.sheen, view.raised)
  self:drawTaste(view)
  pieces:drawKeys(view.isFed and AFTER or KEYS)
  if view.said then pieces:drawSaid(view.said, self.frame.age) end
end

-- `view.dark`: how dark, up to 1, on the way to the POKéMON eating and back.
function FeedScreen:draw(view)
  self.frame:draw(function() self:paint(view) end)
  if view.dark <= 0 then return end
  love.graphics.setColor(0, 0, 0, view.dark)
  love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
  love.graphics.setColor(1, 1, 1, 1)
end

return FeedScreen
