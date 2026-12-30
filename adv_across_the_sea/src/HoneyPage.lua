-- The tree of a pen (src/HomePen.lua): which HONEY to spread on it
-- (src/PenHoney.lua), on a page of ours over the map, drawn by
-- src/HoneyScreen.lua.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local HoneyScreen = require(folder .. "HoneyScreen")
local PadAnswers = require(folder .. "PadAnswers")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadSaying = require(folder .. "PadSaying")

local HoneyPage = PadSaying.lend({})
HoneyPage.__index = HoneyPage

local LAYER, FRAME = "across_the_sea_honey", 1 / 60
local BACK, NEXT = { "B", "Back" }, { { "A", "Next" } }
local ASK, GONE = "Spread %s HONEY on the tree for %s?", " The %s HONEY on it will be gone."
local ANY = "It smells wonderful! For the next three visits, rare POKéMON come twice as often."
local SOME = "It smells wonderful! For the next three visits, rare POKéMON come twice as often, all of them of this kind."

function HoneyPage.new(engine)
  local self = setmetatable({ engine = engine, arrows = HeldArrows.new(), talk = PadBagTalk.new(engine),
    screen = HoneyScreen.new(engine) }, HoneyPage)
  self.layer = {
    draw = function() if self.isOpen then self.screen:draw(self:view()) end end,
    update = function(dt) self.screen.frame:tick(dt or FRAME) end,
    handleInput = function(input) if self.isOpen then self:handleInput(input) end end,
  }
  return self
end

-- `tree`: { rows, chance, left, spread(row) }, as HomePen:tree gives it, with
-- the one that is on it under the cursor.
function HoneyPage:open(tree, session, done)
  self.tree, self.session, self.done, self.isOpen, self.said = tree, session, done, true, nil
  self.cursor, self.isStill = 1, true
  for i, row in ipairs(tree.rows) do
    if row.isOn then self.cursor = i end
  end
  self.screen.frame:open()
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

function HoneyPage:close()
  local done = self.done
  self.isOpen, self.done = false, nil
  self.engine.Stack.pop(LAYER)
  done()
end

function HoneyPage:sound(name) self.engine.Kit.playSe(name or "SE_SELECT") end

function HoneyPage:money() return math.max(0, math.floor(tonumber(self.session.money) or 0)) end

function HoneyPage:pay(row)
  self.session.money = self:money() - row.price
  self.tree.spread(row)
  self:sound("SE_SHOP")
  self:say(row.mons and SOME or ANY, function() self:close() end)
end

-- Why it cannot be spread, or nothing.
function HoneyPage:whyNot(row)
  if not row.isOpen then return "Nobody would come for this one yet." end
  if row.isOn and self.tree.isFull then return "The tree is covered with it already." end
  if row.price > self:money() then return "You don't have enough money." end
end

function HoneyPage:choose()
  local row, on = self.tree.rows[self.cursor], nil
  local why = self:whyNot(row)
  if why then
    self:sound("SE_FAILURE")
    return self:say(why)
  end
  for _, other in ipairs(self.tree.rows) do on = other.isOn and other ~= row and other or on end
  self:sound()
  self:ask(ASK:format(row.name, self.talk:money(row.price)) .. (on and GONE:format(on.name) or ""),
    PadAnswers.words(self.engine), function(answer) if answer == 1 then self:pay(row) end end)
end

-- The button that touched the tree does not choose the first one.
function HoneyPage:handleInput(input)
  self.isStill = self.isStill and input:isDown("a")
  if self.isStill then return end
  if self.said then return self:hear(input) end
  self.arrows:tick(FRAME)
  local by = self.arrows:asked(input)
  if by then
    self:sound()
    self.cursor = (self.cursor - 1 + by) % #self.tree.rows + 1
  elseif input:wasPressed("a") then
    self:choose()
  elseif input:wasPressed("b") then
    self:sound()
    self:close()
  end
end

function HoneyPage:row(row)
  local note = row.isOn and self.tree.left .. " LEFT" or not row.isOpen and "NOT YET" or self.talk:money(row.price)
  return { name = row.name, color = row.color, price = note, isOpen = row.isOpen, isOn = row.isOn,
    isDear = row.price > self:money(), mons = row.mons }
end

function HoneyPage:keys()
  if self.said then return self.said.answers and { { "A", "Choose" }, BACK } or NEXT end
  return { { "A", "Spread" }, BACK }
end

function HoneyPage:view()
  local rows, held = {}, self.tree.rows[self.cursor]
  for i, row in ipairs(self.tree.rows) do rows[i] = self:row(row) end
  return { money = self.talk:money(self:money()), rows = rows, cursor = self.cursor, keys = self:keys(),
    note = held.isOpen and "RARE " .. self.tree.chance .. " in 100" or held.waits, said = self.said }
end

return HoneyPage
