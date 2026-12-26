-- Remembering a move, inside the POKéPAD (docs/dev/ui-plan.md): the POKéMON
-- on the left and the moves it can have back beside it, as in its summary.
-- The engine's screen goes on underneath: which moves they are, what it asks
-- and what happens are its own.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local ListCursor = require(folder .. "ListCursor")
local PadAnswers = require(folder .. "PadAnswers")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadFrame = require(folder .. "PadFrame")
local PadPieces = require(folder .. "PadPieces")
local SummaryCard = require(folder .. "SummaryCard")
local SummaryFacts = require(folder .. "SummaryFacts")
local SummaryMoves = require(folder .. "SummaryMoves")
local SummaryMovesPage = require(folder .. "SummaryMovesPage")

local PadRelearn = {}
PadRelearn.__index = PadRelearn

local LAYER, TITLE = "move_relearner", "REMEMBER"
local FRAME, SEEN = 1 / 60, 5
local BAR = { x = 224, y = 33, height = 95 }
local TABS = { { name = "MOVES" }, { name = "CONTEST" } }
local NOTHING = "There is no move for it to remember."
local KEYS = { { "A", "Teach" }, { "<>", "Page" }, { "B", "Back" } }

-- `split()`: what Advance Split exports, if it is there.
function PadRelearn.new(engine, darken, isOn, split)
  local frame = PadFrame.new(engine.Font, nil, darken)
  local pieces = PadPieces.new(engine.Font)
  local function category(move) return split() and split().category(move) end
  local function drawCategory(...) split().Mark.draw(love.graphics, ...) end
  return setmetatable({ engine = engine, isOn = isOn, frame = frame, pieces = pieces, arrows = HeldArrows.new(),
    facts = SummaryFacts.new(engine), card = SummaryCard.new(engine, frame, pieces),
    moves = SummaryMoves.new(engine, category),
    page = SummaryMovesPage.new(engine, frame, pieces, drawCategory) }, PadRelearn)
end

function PadRelearn:opened(menu)
  self.list = { chosen = menu.cursor, top = 0 }
  self.frame:open(self.engine.PartyMenu.open) -- the team is on the same cover
  PadAnswers.showMap(self.engine, LAYER, true)
end

-- Whether up or down was asked for.  The engine has a row to leave after the
-- last move, which ours has not: B does.
function PadRelearn:walk(menu, input)
  local count = #menu.moves()
  local by, isHeld = self.arrows:asked(input)
  if not by or count == 0 then return by ~= nil end
  if ListCursor.move(self.list, count, SEEN, by, isHeld) then
    menu.cursor = self.list.chosen
    self.engine.Kit.playSe("SE_SELECT")
  end
  return true
end

function PadRelearn:step(menu, input, handle)
  self.frame:tick(FRAME)
  self.arrows:tick(FRAME)
  if menu.state == "yesno" then return handle(PadAnswers.sideways(input)) end
  if menu.state == "list" and self:walk(menu, input) then return end
  handle(input)
end

-- What the engine asks or says, or nil while a move is chosen.
function PadRelearn:said(menu)
  if menu.state == "list" or not menu.prompt then return nil end
  local out = { text = PadBagTalk.flat(menu.prompt) }
  if menu.state == "yesno" then
    out.answers, out.cursor = PadAnswers.words(self.engine), menu.yesNoCursor
  end
  return out
end

-- The moves in sight.  The list may be another than the last time.
function PadRelearn:seen(menu)
  local ids, list, out = menu.moves(), self.list, {}
  list.chosen = math.max(1, math.min(menu.cursor, #ids))
  ListCursor.follow(list, #ids, SEEN)
  for row = 1, SEEN do
    local id = ids[list.top + row]
    out[row] = id and self.moves:move(id, menu.contest) or nil
  end
  return out, list
end

function PadRelearn:paint(menu)
  local pieces, moves, list = self.pieces, self:seen(menu)
  pieces:drawTitle(TITLE)
  pieces:drawTabs(TABS, menu.contest and 2 or 1)
  local own = { _playerState = menu._session }
  self.card:draw(own, self.facts:card(menu._mon, own))
  local count = #menu.moves()
  self.page:drawOne({ moves = moves, chosen = list.chosen - list.top, rows = SEEN, isShort = true,
    notice = count == 0 and NOTHING or nil })
  if count > SEEN then PadPieces.drawBar(BAR.x, BAR.y, BAR.height, count, SEEN, list.top) end
  pieces:drawKeys(KEYS)
  local said = self:said(menu)
  if said then pieces:drawSaid(said, self.frame.age) end
end

function PadRelearn:install()
  local menu = self.engine.Relearner
  local show, draw, handleInput = menu.show, menu.draw, menu.handleInput
  function menu.show(...)
    show(...)
    self.isOurs = self.isOn()
    if self.isOurs then self:opened(menu) end
  end
  function menu.handleInput(input, ...)
    if not (self.isOurs and menu.open and input) then return handleInput(input, ...) end
    self:step(menu, input, handleInput)
  end
  function menu.draw(...)
    if not (self.isOurs and menu.open) then return draw(...) end
    self.frame:draw(function() self:paint(menu) end)
  end
end

return PadRelearn
