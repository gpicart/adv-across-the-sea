-- The summary of a POKéMON, inside the POKéPAD (docs/dev/screens-plan.md).
-- The engine's own menu goes on underneath: it knows which POKéMON and which
-- page, and what each button does; only its drawing is ours.  A page this
-- file does not know is Emerald's, whole.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPieces = require(folder .. "PadPieces")
local PadRibbons = require(folder .. "PadRibbons")
local SummaryCard = require(folder .. "SummaryCard")
local SummaryFacts = require(folder .. "SummaryFacts")
local SummaryMoves = require(folder .. "SummaryMoves")
local SummaryMovesPage = require(folder .. "SummaryMovesPage")
local SummaryPages = require(folder .. "SummaryPages")

local PadSummary = {}
PadSummary.__index = PadSummary

local LAYER = "summary"
local INFO, STATS, MOVES, CONTEST = { name = "INFO" }, { name = "STATS" }, { name = "MOVES" }, { name = "CONTEST" }
local NO_HM = "gText_HMMovesCantBeForgotten2"
local CANCEL = 4 -- the engine's row under the moves, counted from 0

-- `split()`: what Advance Split exports, if it is there; `contests`:
-- src/PadContests.lua.
function PadSummary.new(engine, darken, isOn, split, contests)
  local skin = engine.SummarySkin
  local frame = PadFrame.new(engine.Font, nil, darken)
  local pieces = PadPieces.new(engine.Font, function(...) return engine.BagChrome.drawItemIcon(...) end)
  local function category(move) return split() and split().category(move) end
  local function drawCategory(...) split().Mark.draw(love.graphics, ...) end
  return setmetatable({ engine = engine, isOn = isOn, skin = skin, frame = frame, pieces = pieces,
    facts = SummaryFacts.new(engine), card = SummaryCard.new(engine, frame, pieces, skin),
    pages = SummaryPages.new(engine, frame, pieces), moves = SummaryMoves.new(engine, category),
    movesPage = SummaryMovesPage.new(engine, frame, pieces, drawCategory),
    ribbons = PadRibbons.new(engine, contests) }, PadSummary)
end

-- A box has holes.
local function hasMore(party)
  local first = next(party)
  return first ~= nil and next(party, first) ~= nil
end

local function monOf(menu) return (menu._party or {})[menu._cursor] end

-- The name of the page that is open, or nil when it is not one of ours.
function PadSummary:page(menu)
  if not menu.open or not self.isOn() or not monOf(menu) then return end
  if menu._page == menu.PAGE_EGG then return "egg" end
  if menu._mode == "select_move" then return "learn" end
  if menu._page == menu.PAGE_INFO then return "info" end
  if menu._page == menu.PAGE_SKILLS then return "stats" end
  if menu._page == menu.PAGE_MOVES then return "moves" end
  if menu._page == menu.PAGE_MOVES_INFO then return "move" end
end

function PadSummary:tabs(menu, page)
  if page == "egg" then return { INFO }, 1 end
  local isContest = self:isContest(menu)
  if page == "learn" then return { MOVES, CONTEST }, isContest and 2 or 1 end
  -- The contest's is behind MOVES, and an arrow says so.
  local last = isContest and { name = "CONTEST", before = "<" } or { name = "MOVES", after = ">" }
  last.isLit = page == "moves"
  return { INFO, STATS, last }, page == "info" and 1 or page == "stats" and 2 or 3
end

-- Right of MOVES the engine has a contest's, on a page of its own.
function PadSummary:isContest(menu) return self.skin.page(menu) == self.skin.PAGE.CONTEST_MOVES end

-- As the engine's, which says so to nobody.
function PadSummary:canMove(menu)
  return not (menu._enemyParty or self.engine.Battle.isActive() or menu._mode == "trade" or menu._context == "factory")
end

function PadSummary:keysOnMoves(menu, page)
  if page == "learn" then
    local isNew = menu._moveCursor == SummaryMoves.NEW
    local word = not isNew and "Forget it" or menu._moveToLearn and "Don't learn it" or "Keep them"
    return { { "A", word }, { "<>", "Page" }, { "B", "Back" } }
  end
  if menu._swapSlot then return { { "A", "Put it here" }, { "B", "Cancel" } } end
  local keys = { { "^v", "Choose" }, { "B", "Back" } }
  if self:canMove(menu) then table.insert(keys, 2, { "A", "Change place" }) end
  return keys
end

function PadSummary:hasRibbons(menu, page)
  return page == "info" and self.ribbons:canOpen(menu._playerState, monOf(menu))
end

function PadSummary:keys(menu, page)
  if page == "learn" or page == "move" then return self:keysOnMoves(menu, page) end
  local keys = { { "B", "Back" } }
  if hasMore(menu._party) then table.insert(keys, 1, { "^v", "POKéMON" }) end
  if page ~= "egg" then table.insert(keys, 1, { "<>", "Page" }) end
  if page == "moves" then table.insert(keys, 1, { "A", "Details" }) end
  if self:hasRibbons(menu, page) then table.insert(keys, 1, { "A", "Ribbons" }) end
  return keys
end

function PadSummary:drawMoves(menu, page)
  local isLearning = page == "learn"
  local moves = self.moves:list(monOf(menu), isLearning and menu._moveToLearn or nil, self:isContest(menu))
  if page == "moves" then return self.movesPage:drawAll(moves) end
  self.movesPage:drawOne({ moves = moves, chosen = menu._moveCursor, moving = menu._swapSlot,
    rows = isLearning and SummaryMoves.NEW or SummaryMoves.NEW - 1,
    notice = menu._hmNotice and self.engine.RomText.plain(NO_HM):gsub("\n", " ") or nil })
end

function PadSummary:paint(menu, page)
  local mon, pages, facts = monOf(menu), self.pages, self.facts
  self.pieces:drawTitle(facts:title(mon))
  self.pieces:drawTabs(self:tabs(menu, page))
  self.card:draw(menu, facts:card(mon, menu))
  if page == "info" then pages:drawInfo(facts:info(mon, menu))
  elseif page == "stats" then pages:drawStats(facts:stats(mon))
  elseif page == "egg" then pages:drawEgg(facts:egg(mon))
  else self:drawMoves(menu, page) end
  self.pieces:drawKeys(self:keys(menu, page))
end

-- The engine leaves the map out behind a whole screen; round ours it shows.
function PadSummary:showMap(menu)
  for _, layer in ipairs(self.engine.Stack._layers) do
    if layer.id == LAYER then layer.fullscreen = function() return self:page(menu) == nil end end
  end
end

-- Under the last move the engine has a row to leave, which ours has not: B
-- does.
function PadSummary:skipCancel(menu)
  local step = menu.detailCursorStep
  function menu.detailCursorStep(moves, place, way, ...)
    local to = step(moves, place, way, ...)
    if to ~= CANCEL or not self.isOn() then return to end
    return step(moves, CANCEL, way, ...)
  end
end

-- A on INFO: the engine's leaves, ours opens the ribbons when it has any.
function PadSummary:listen(menu, skin)
  local handleInput = skin.handleInput
  function skin.handleInput(input, asked, ...)
    local own = asked or menu
    local isStill = not (own._slide and own._slide.active)
    if input and isStill and input:wasPressed("a") and self:hasRibbons(own, self:page(own)) then
      return self.ribbons:open(own._playerState, monOf(own))
    end
    return handleInput(input, asked, ...)
  end
end

function PadSummary:install()
  local menu, skin = self.engine.SummaryMenu, self.skin
  local open, update, draw = menu.openMenu, menu.update, skin.draw
  function menu.openMenu(...)
    local result = open(...)
    self.skin._st.contest = false -- the engine leaves it as it was
    self.frame:open(self.engine.PartyMenu.open or self.engine.Relearner.open) -- on the same cover
    self:showMap(menu)
    return result
  end
  function menu.update(dt, ...)
    self.frame:tick(dt or 1 / 60)
    return update(dt, ...)
  end
  self:skipCancel(menu)
  self:listen(menu, skin)
  function skin.draw(asked, ...)
    local own = asked or menu
    local page = self:page(own)
    if not page then return draw(asked, ...) end
    self.frame:draw(function() self:paint(own, page) end)
  end
end

return PadSummary
