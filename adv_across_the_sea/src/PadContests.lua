-- CONTESTS, inside the POKéPAD (docs/dev/ui-plan.md): what the POKéNAV has in
-- CONDITION and RIBBONS, on one page.  The team, who does best in each kind
-- of CONTEST, and who has ribbons, each a tab, with the POKéMON's card on the
-- left as in its summary.  A layer of the engine's menus of our own; what it
-- says is the engine's (src/ContestFacts.lua).
local folder = (...):gsub("[^.]+$", "")
local ConditionGraph = require(folder .. "ConditionGraph")
local ContestFacts = require(folder .. "ContestFacts")
local ContestScreen = require(folder .. "ContestScreen")
local HeldArrows = require(folder .. "HeldArrows")

local PadContests = {}
PadContests.__index = PadContests

local LAYER, MARKS = "adv_contests", 4
local TURNS = { l = -1, left = -1, r = 1, right = 1 }
local ACROSS = { left = -1, right = 1 }
local STEPS = { left = -1, right = 1, up = -ContestScreen.COLUMNS, down = ContestScreen.COLUMNS }

PadContests.PAGES = { "team" }
for _, side in ipairs(ConditionGraph.SIDES) do table.insert(PadContests.PAGES, side.id) end
table.insert(PadContests.PAGES, "ribbons")
local RIBBONS = #PadContests.PAGES

function PadContests.new(engine, darken)
  local facts = ContestFacts.new(engine)
  local self = setmetatable({ engine = engine, facts = facts, arrows = HeldArrows.new(),
    screen = ContestScreen.new(engine, facts, darken) }, PadContests)
  self.layer = {
    draw = function() if self.view then self.screen:draw(self.view) end end,
    update = function(dt) self:tick(dt or 1 / 60) end,
    handleInput = function(input) if self.view then self:handleInput(input) end end,
  }
  return self
end

function PadContests:tick(dt)
  self.arrows:tick(dt)
  self.screen:tick(dt)
end

function PadContests:push(view)
  self.view = view
  self.screen:open()
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

-- On the page it was left.
function PadContests:open(session)
  self:push({ session = session, page = self.page or 1 })
  self:turnTo(self.view.page)
end

-- The ribbons of one alone, from its summary.
function PadContests:openRibbons(session, mon)
  self:push({ session = session, page = RIBBONS, isAlone = true, list = { { mon = mon } }, chosen = 1 })
  self:look()
end

function PadContests:close()
  if not self.view.isAlone then self.page = self.view.page end
  self.view = nil
  self.engine.Stack.pop(LAYER)
end

function PadContests:sound() self.engine.Kit.playSe("SE_SELECT") end

function PadContests:turnTo(page)
  local view = self.view
  view.page, view.chosen = page, 1
  view.list = self.facts:list(view.session, PadContests.PAGES[page])
end

function PadContests:mon()
  local entry = self.view.list[self.view.chosen]
  return entry and entry.mon
end

-- To the ribbons, one by one.
function PadContests:look()
  self.view.mode, self.view.ribbons, self.view.at = "look", self.facts:ribbons(self:mon()), 1
end

function PadContests:enter()
  if not self:mon() then return end
  self:sound()
  if self.view.page == RIBBONS then return self:look() end
  self.view.mode, self.view.at = "marks", 1
end

function PadContests:leave()
  self:sound()
  if not self.view.mode or self.view.isAlone then return self:close() end
  self.view.mode = nil
end

-- Up and down go to another POKéMON, and the sides to another page.
function PadContests:browse(input)
  local view = self.view
  for button, by in pairs(TURNS) do
    if input:wasPressed(button) then
      self:turnTo((view.page - 1 + by) % #PadContests.PAGES + 1)
      return self:sound()
    end
  end
  local by, isHeld = self.arrows:asked(input)
  local to = by and view.chosen + by
  if not to or #view.list < 2 then return end
  if to < 1 or to > #view.list then
    if isHeld then return end
    to = to < 1 and #view.list or 1
  end
  view.chosen = to
  self:sound()
end

-- Over the marks, which A puts and takes at once.
function PadContests:mark(input)
  local view = self.view
  if input:wasPressed("a") then
    ContestFacts.toggleMark(self:mon(), view.at)
    return self:sound()
  end
  for button, by in pairs(ACROSS) do
    if input:wasPressed(button) then
      view.at = (view.at - 1 + by) % MARKS + 1
      return self:sound()
    end
  end
end

function PadContests:walk(input)
  local view = self.view
  for button, by in pairs(STEPS) do
    local to = view.at + by
    if input:wasPressed(button) and to >= 1 and to <= #view.ribbons then
      view.at = to
      return self:sound()
    end
  end
end

function PadContests:handleInput(input)
  if input:wasPressed("b") then return self:leave() end
  if input:wasPressed("start") then
    self:sound()
    return self:close()
  end
  if self.view.mode == "marks" then return self:mark(input) end
  if self.view.mode == "look" then return self:walk(input) end
  if input:wasPressed("a") then return self:enter() end
  self:browse(input)
end

return PadContests
