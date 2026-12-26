-- Draws CONTESTS of the POKéPAD (src/PadContests.lua): the POKéMON's card and
-- beside it its condition, or its ribbons.
local folder = (...):gsub("[^.]+$", "")
local ConditionGraph = require(folder .. "ConditionGraph")
local ContestFacts = require(folder .. "ContestFacts")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PassPainter = require(folder .. "PassPainter")
local SummaryCard = require(folder .. "SummaryCard")
local SummaryFacts = require(folder .. "SummaryFacts")

local ContestScreen = {}
ContestScreen.__index = ContestScreen

local C, ink = PadPainter.COLORS, PadPainter.ink
local TITLE = "CONTESTS"
local PANEL = ConditionGraph.PANEL
-- The ribbons: 25 the POKéMON wins and 7 of events are the most.
ContestScreen.COLUMNS, ContestScreen.ROWS = 8, 4
local GRID = { x = 93, y = 37, pitch = 16, words = 102, line = 12 }
local SMALL, BIG = 16, 32
local MARKS = { x = 105, y = 93, width = 104, height = 34, pitch = 24, count = 4, size = 8, scale = 2 }
local INK = { word = ink("5c5c6c", nil, true), said = ink("383c54", nil, true) }
local NONE = { ribbons = "None of your POKéMON has a ribbon yet.", other = "There is no POKéMON to show." }
local KEYS = {
  marks = { { "<>", "Choose" }, { "A", "Put or take" }, { "B", "Done" } },
  look = { { "<>", "Choose" }, { "B", "Back" } },
}

ContestScreen.TABS = { { id = "team", name = "TEAM", color = "44609c" } }
for _, side in ipairs(ConditionGraph.SIDES) do
  table.insert(ContestScreen.TABS, { id = side.id, name = side.name, color = side.color })
end
table.insert(ContestScreen.TABS, { id = "ribbons", name = "RIBBONS", color = "8c3c78" })
local TABS = ContestScreen.TABS

function ContestScreen.new(engine, facts, darken)
  local frame = PadFrame.new(engine.Font, nil, darken)
  local pieces = PadPieces.new(engine.Font)
  return setmetatable({ engine = engine, facts = facts, frame = frame, pieces = pieces,
    cards = SummaryFacts.new(engine), card = SummaryCard.new(engine, frame, pieces),
    graph = ConditionGraph.new(frame) }, ContestScreen)
end

-- Always over a page of the POKéPAD, on the same cover.
function ContestScreen:open()
  self.frame:open(true)
  self.graph.shown = nil
end

function ContestScreen:tick(dt)
  self.frame:tick(dt)
  self.graph:tick(dt)
end

-- Its place among all of them, and where it is.
function ContestScreen:drawPlace(view, entry)
  local font, right = self.frame.font, PANEL.x + PANEL.width - 4
  font.draw(("%d/%d"):format(entry.rank or view.chosen, #view.list), PANEL.x + 4, PANEL.y + 1, INK.word)
  if not entry.place then return end
  local place = self.frame:fitted(entry.place, 40, INK.word)
  font.draw(place, right - font.measure(place, INK.word), PANEL.y + 1, INK.word)
end

function ContestScreen:drawCondition(view, entry)
  local conditions = ContestFacts.conditions(entry.mon)
  self.graph:set(conditions)
  self.graph:draw(self.pieces, conditions.sheen)
  self:drawPlace(view, entry)
end

function ContestScreen:drawMarks(view, mon)
  local sheet = self.engine.NavCondition.manifest().sprites.markingsMenu
  local size, scale = MARKS.size, MARKS.scale
  love.graphics.draw(self.pieces:box(MARKS.width, MARKS.height, "fffaea", C.bronze, 4), MARKS.x, MARKS.y)
  for mark = 1, MARKS.count do
    local x, y = MARKS.x + 5 + (mark - 1) * MARKS.pitch, MARKS.y + 5
    if mark == view.at then self.pieces:drawHeld(x, y, MARKS.pitch - 2, MARKS.pitch) end
    local cell = 2 * (mark - 1) + (ContestFacts.hasMark(mon, mark) and 1 or 0)
    self.engine.NavGfx.setDim(0)
    self.engine.NavGfx.drawImage(sheet, (cell % 4) * size, math.floor(cell / 4) * size, size, size, x + 3, y + 4, 1,
      scale, scale)
  end
end

-- `scale` 1 is the small sheet's own size.
function ContestScreen:drawRibbon(id, x, y, isBig)
  local manifest, size = self.engine.NavCondition.manifest(), isBig and BIG or SMALL
  local picture = manifest.ribbonGfx[id]
  local sheet = isBig and manifest.sprites.ribbonsBig or manifest.sprites.ribbonsSmall
  if not picture then return end
  self.engine.NavGfx.setDim(0)
  self.engine.NavGfx.drawImage(sheet, picture.pal * size, picture.tile * size, size, size, x, y)
end

local function cellOf(place)
  return GRID.x + (place - 1) % ContestScreen.COLUMNS * GRID.pitch,
    GRID.y + math.floor((place - 1) / ContestScreen.COLUMNS) * GRID.pitch
end

-- The places with no ribbon are holes in the card.
local function hole()
  local on = PassPainter.new(SMALL, SMALL)
  PadPainter.round(on, C.hem, 1, 1, SMALL - 2, SMALL - 2, 4)
  PadPainter.round(on, "e8dab2", 2, 2, SMALL - 4, SMALL - 4, 3)
  return on:image()
end

function ContestScreen:drawBig(view)
  local x, y = cellOf(view.at)
  local left = math.max(PANEL.x + 1, math.min(x - 10, PANEL.x + PANEL.width - BIG - 5))
  self.pieces:drawHeld(left, y - 8, BIG + 4, BIG + 2)
  self:drawRibbon(view.ribbons[view.at].id, left + 2, y - 7, true)
end

function ContestScreen:drawLines(lines)
  for line, text in ipairs(lines) do
    self.frame:middle(text, PANEL.x, GRID.words + (line - 1) * GRID.line, PANEL.width, INK.said)
  end
end

function ContestScreen:drawRibbons(view, entry)
  self.hole = self.hole or hole()
  self.pieces:drawCard(PANEL.x, PANEL.y, PANEL.width, PANEL.height)
  local ribbons = view.mode and view.ribbons or self.facts:ribbons(entry.mon)
  for place = 1, ContestScreen.COLUMNS * ContestScreen.ROWS do
    local x, y = cellOf(place)
    love.graphics.draw(self.hole, x, y)
    if ribbons[place] then self:drawRibbon(ribbons[place].id, x, y) end
  end
  if view.mode then
    self:drawBig(view)
    return self:drawLines(self.facts:words(view.session, ribbons[view.at]))
  end
  local count = #ribbons
  self:drawLines({ count == 1 and "1 ribbon" or count .. " ribbons",
    ("%d/%d   %s"):format(view.chosen, #view.list, entry.place) })
end

local function keysOf(view)
  if view.mode then return KEYS[view.mode] end
  local keys = { { "<>", "Page" }, { "B", "Back" } }
  if #view.list > 1 then table.insert(keys, 2, { "^v", "POKéMON" }) end
  if #view.list > 0 then
    table.insert(keys, 1, { "A", TABS[view.page].id == "ribbons" and "Look" or "Marks" })
  end
  return keys
end

function ContestScreen:paintOne(view, entry)
  local own = { _playerState = view.session }
  self.card:draw(own, self.cards:card(entry.mon, own))
  if TABS[view.page].id == "ribbons" then return self:drawRibbons(view, entry) end
  self:drawCondition(view, entry)
  if view.mode == "marks" then self:drawMarks(view, entry.mon) end
end

function ContestScreen:paint(view)
  local entry, page = view.list[view.chosen], TABS[view.page]
  self.pieces:drawTitle(TITLE)
  if view.isAlone then self.pieces:drawTabs({ page }, 1) else self.pieces:drawTabs(TABS, view.page) end
  if entry then self:paintOne(view, entry)
  else self.frame:middle(NONE[page.id] or NONE.other, PadPainter.SCREEN.x, 74, PadPainter.SCREEN.width, INK.said) end
  self.pieces:drawKeys(keysOf(view))
end

function ContestScreen:draw(view)
  self.frame:draw(function() self:paint(view) end)
end

return ContestScreen
