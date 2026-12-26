-- The summary of a POKéMON, inside the POKéPAD (docs/dev/screens-plan.md).
-- The engine's own menu goes on underneath: it knows which POKéMON and which
-- page, and what each button does; only its drawing is ours.  A page with no
-- drawing here yet is Emerald's, whole.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPieces = require(folder .. "PadPieces")
local SummaryCard = require(folder .. "SummaryCard")
local SummaryFacts = require(folder .. "SummaryFacts")
local SummaryPages = require(folder .. "SummaryPages")

local PadSummary = {}
PadSummary.__index = PadSummary

local LAYER = "summary"
local TABS = { { name = "INFO" }, { name = "STATS" }, { name = "MOVES" } }
local PAGES = { info = 1, stats = 2 }

function PadSummary.new(engine, darken, isOn)
  local skin = engine.SummarySkin
  local frame = PadFrame.new(engine.Font, nil, darken)
  local pieces = PadPieces.new(engine.Font, function(...) return engine.BagChrome.drawItemIcon(...) end)
  return setmetatable({ engine = engine, isOn = isOn, skin = skin, frame = frame, pieces = pieces,
    facts = SummaryFacts.new(engine), card = SummaryCard.new(engine, frame, pieces, skin),
    pages = SummaryPages.new(engine, frame, pieces) }, PadSummary)
end

local function monOf(menu) return (menu._party or {})[menu._cursor] end

-- The name of the page that is open, or nil when it is not one of ours.
function PadSummary:page(menu)
  if not menu.open or not self.isOn() or not monOf(menu) then return end
  if menu._page == menu.PAGE_EGG then return "egg" end
  if menu._mode == "select_move" then return end
  if menu._page == menu.PAGE_INFO then return "info" end
  if menu._page == menu.PAGE_SKILLS then return "stats" end
end

local function keysOf(menu, page)
  local keys = { { "B", "Back" } }
  if #menu._party > 1 then table.insert(keys, 1, { "^v", "POKéMON" }) end
  if page ~= "egg" then table.insert(keys, 1, { "<>", "Page" }) end
  return keys
end

function PadSummary:paint(menu, page)
  local mon, pages, facts = monOf(menu), self.pages, self.facts
  self.pieces:drawTitle(facts:title(mon))
  self.pieces:drawTabs(page == "egg" and { TABS[1] } or TABS, PAGES[page] or 1)
  self.card:draw(menu, facts:card(mon, menu))
  if page == "info" then pages:drawInfo(facts:info(mon, menu)) end
  if page == "stats" then pages:drawStats(facts:stats(mon)) end
  if page == "egg" then pages:drawEgg(facts:egg(mon)) end
  self.pieces:drawKeys(keysOf(menu, page))
end

-- The engine leaves the map out behind a whole screen; round ours it shows.
function PadSummary:showMap(menu)
  for _, layer in ipairs(self.engine.Stack._layers) do
    if layer.id == LAYER then layer.fullscreen = function() return self:page(menu) == nil end end
  end
end

function PadSummary:install()
  local menu, skin = self.engine.SummaryMenu, self.skin
  local open, update, draw = menu.openMenu, menu.update, skin.draw
  function menu.openMenu(...)
    local result = open(...)
    self.frame:open()
    self:showMap(menu)
    return result
  end
  function menu.update(dt, ...)
    self.frame:tick(dt or 1 / 60)
    return update(dt, ...)
  end
  function skin.draw(asked, ...)
    local own = asked or menu
    local page = self:page(own)
    if not page then return draw(asked, ...) end
    self.frame:draw(function() self:paint(own, page) end)
  end
end

return PadSummary
