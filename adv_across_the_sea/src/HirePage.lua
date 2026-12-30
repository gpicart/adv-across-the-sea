-- HIRE, in the PC of a house of the player's: who can work there and what can
-- be improved, and for how much, paid once.  Who is hired is put in the room, moved or sent away from
-- here too.  A page of ours on the engine's stack, with the look of a shop of
-- the POKéPAD (src/PadShopScreen.lua).
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PadBagView = require(folder .. "PadBagView")
local PadAnswers = require(folder .. "PadAnswers")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadFrame = require(folder .. "PadFrame")
local PadSaying = require(folder .. "PadSaying")
local PadShopScreen = require(folder .. "PadShopScreen")

local HirePage = PadSaying.lend({})
HirePage.__index = HirePage

local LAYER, FRAME = "across_the_sea_hire", 1 / 60
local BACK = { "B", "Back" }
local NEXT, CHOOSE = { { "A", "Next" } }, { { "A", "Choose" }, BACK }

-- `clerks`: src/HomeClerks.lua; `placing`: src/ClerkPlacing.lua; `works`:
-- src/HomeWorks.lua; `hasWon()`: whether the player has won a LEAGUE.
function HirePage.new(engine, clerks, placing, works, hasWon)
  local self = setmetatable({ engine = engine, clerks = clerks, works = works, list = {}, placing = placing,
    hasWon = hasWon, talk = PadBagTalk.new(engine), arrows = HeldArrows.new() }, HirePage)
  self.frame = PadFrame.new(engine.Font, nil, function(share) engine.Renderer.battleDim = share end)
  self.screen = PadShopScreen.new(self.frame, engine)
  self.layer = {
    draw = function() if self.isOpen then self.screen:draw(self:view()) end end,
    update = function(dt) self.frame:tick(dt or FRAME) end,
    handleInput = function(input) if self.isOpen then self:handleInput(input) end end,
  }
  return self
end

function HirePage:open(session, done)
  self.session, self.done, self.cursor, self.isOpen, self.said = session, done, 1, true, nil
  self.above, self.list = 0, self.clerks:offered()
  for _, work in ipairs(self.works:offered()) do self.list[#self.list + 1] = work end
  self.frame:open()
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

function HirePage:close()
  local done = self.done
  self.isOpen, self.done = false, nil
  self.engine.Stack.pop(LAYER)
  done()
end

function HirePage:sound(name) self.engine.Kit.playSe(name or "SE_SELECT") end

function HirePage:money() return math.max(0, math.floor(tonumber(self.session.money) or 0)) end

function HirePage:place(clerk)
  self.placing:start(clerk.id, self.session, function() self.frame:open() end)
end

function HirePage:pay(clerk, price)
  self.session.money = self:money() - price
  self.clerks:hire(clerk.id)
  self:sound("SE_SHOP")
  self:say(clerk.thanks or "Thank you! Now choose where the " .. clerk.title .. " will work.",
    function() self:place(clerk) end)
end

function HirePage:buy(work, price)
  self.session.money = self:money() - price
  self.works:buy(work)
  self:sound("SE_SHOP")
  self:say(work.thanks)
end

local HIRE = "Hire the %s for %%s? You pay once for all your homes."

function HirePage:refuse(words)
  self:sound("SE_FAILURE")
  self:say(words)
end

function HirePage:offer(clerk)
  local price = self.clerks:price(clerk)
  local first = clerk.isWork and (self.clerks:missing() or self.works:missing(clerk))
  if first then return self:refuse(first .. " comes first.") end
  if clerk.needsWin and not self.hasWon() then return self:refuse("Win a LEAGUE first. It will be on it!") end
  if price > self:money() then return self:refuse("You don't have enough money.") end
  self:ask((clerk.ask or HIRE:format(clerk.title)):format(self.talk:money(price)), PadAnswers.words(self.engine),
    function(answer)
      if answer ~= 1 then return end
      if clerk.isWork then self:buy(clerk, price) else self:pay(clerk, price) end
    end)
end

-- To who is in their place already.
local OF_CLERK = { what = "What should the %s do?", away = "LEAVE", here = "AT WORK", off = "OFF",
  gone = "The %s is off. Call them from here any time." }
local OF_THING = { what = "What about the %s?", away = "REMOVE", here = "IN PLACE", off = "PUT AWAY",
  gone = "The %s was put away. Place it from here any time." }

function HirePage:manage(clerk)
  local says = clerk.isThing and OF_THING or OF_CLERK
  self:ask(says.what:format(clerk.title), { "MOVE", says.away }, function(answer)
    if answer == 1 then return self:place(clerk) end
    if answer == 2 then
      self.clerks:sendAway(clerk.id)
      self:say(says.gone:format(clerk.title))
    end
  end)
end

function HirePage:isPaid(row)
  if row.isWork then return self.works:isDone(row) end
  return self.clerks:isHired(row.id)
end

function HirePage:choose()
  local clerk = self.list[self.cursor]
  if not clerk then return self:close() end
  if not self:isPaid(clerk) then return self:offer(clerk) end
  if clerk.isWork then return self:say(clerk.thanks) end
  if self.clerks:spot(clerk.id) then return self:manage(clerk) end
  self:place(clerk)
end

function HirePage:handleInput(input)
  if self.said then return self:hear(input) end
  self.arrows:tick(FRAME)
  local by = self.arrows:asked(input)
  if by then
    self:sound()
    self.cursor = (self.cursor - 1 + by) % (#self.list + 1) + 1
  elseif input:wasPressed("a") then
    self:sound()
    self:choose()
  elseif input:wasPressed("b") then
    self:sound()
    self:close()
  end
end

-- What it costs or, once paid, whether they are at work.
function HirePage:row(clerk)
  if not self:isPaid(clerk) then
    local price = self.clerks:price(clerk)
    return { name = clerk.name, price = self.talk:money(price), isDear = price > self:money() }
  end
  if clerk.isWork then return { name = clerk.name, price = "DONE" } end
  local says = clerk.isThing and OF_THING or OF_CLERK
  return { name = clerk.name, price = self.clerks:spot(clerk.id) and says.here or says.off }
end

function HirePage:rows()
  local out = {}
  for i = self.above + 1, math.min(self.above + PadBagView.ROWS, #self.list + 1) do
    local clerk = self.list[i]
    out[#out + 1] = clerk and self:row(clerk) or { name = self.talk:words("gText_Cancel2"), isWay = true }
  end
  return out
end

function HirePage:card(clerk)
  if not clerk then return { icon = self.engine.BagChrome.returnIconIndex(), text = "Back to the PC." } end
  local owned = self:isPaid(clerk) and "YES" or "NO"
  if clerk.isWork then
    return { icon = self.works:icon(clerk), label = "BOUGHT", text = clerk.words, owned = owned }
  end
  local label = clerk.isThing and "BOUGHT" or "HIRED"
  return { decor = self.placing:number(clerk.id), label = label, text = clerk.words, owned = owned }
end

function HirePage:keys(clerk)
  if self.said then return self.said.answers and CHOOSE or NEXT end
  if not clerk then return { { "A", "Back" } } end
  if clerk.isWork then return { { "A", self:isPaid(clerk) and "Look" or "Buy" }, BACK } end
  local pay = clerk.isThing and "Buy" or "Hire"
  local word = not self:isPaid(clerk) and pay or self.clerks:spot(clerk.id) and "Choose" or "Place"
  return { { "A", word }, BACK }
end

function HirePage:view()
  local clerk, count = self.list[self.cursor], #self.list + 1
  self.above = PadBagView.above(self.above, self.cursor, count)
  return { title = "HIRE", money = self.talk:money(self:money()), rows = self:rows(), count = count,
    above = self.above, cursor = self.cursor - self.above, card = self:card(clerk), keys = self:keys(clerk),
    said = self.said }
end

return HirePage
