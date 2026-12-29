-- HIRE, in the PC of a house of the player's: who can work there and for how
-- much, paid once.  Who is hired is put in the room, moved or sent away from
-- here too.  A page of ours on the engine's stack, with the look of a shop of
-- the POKéPAD (src/PadShopScreen.lua).
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PadAnswers = require(folder .. "PadAnswers")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadFrame = require(folder .. "PadFrame")
local PadShopScreen = require(folder .. "PadShopScreen")

local HirePage = {}
HirePage.__index = HirePage

local LAYER, FRAME = "across_the_sea_hire", 1 / 60
local BACK = { "B", "Back" }
local NEXT, CHOOSE = { { "A", "Next" } }, { { "A", "Choose" }, BACK }

-- `clerks`: src/HomeClerks.lua; `list`: its LIST; `placing`:
-- src/ClerkPlacing.lua.
function HirePage.new(engine, clerks, list, placing)
  local self = setmetatable({ engine = engine, clerks = clerks, list = list, placing = placing,
    talk = PadBagTalk.new(engine), arrows = HeldArrows.new() }, HirePage)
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

-- What is said, and what comes after it.
function HirePage:say(text, after) self.said = { text = text, after = after } end

-- `after` is called with the number of the answer; B is the last one.
function HirePage:ask(text, answers, after)
  self.said = { text = text, answers = answers, cursor = 1, after = after }
end

function HirePage:place(clerk)
  self.placing:start(clerk.id, self.session, function() self.frame:open() end)
end

function HirePage:pay(clerk, price)
  self.session.money = self:money() - price
  self.clerks:hire(clerk.id)
  self:sound("SE_SHOP")
  self:say("Thank you! Now choose where the " .. clerk.name .. " clerk will work.",
    function() self:place(clerk) end)
end

function HirePage:offer(clerk)
  local price = self.clerks:price(clerk)
  if price > self:money() then
    self:sound("SE_FAILURE")
    return self:say("You don't have enough money.")
  end
  self:ask(("Hire the %s clerk for %s? You pay only once."):format(clerk.name, self.talk:money(price)),
    PadAnswers.words(self.engine), function(answer) if answer == 1 then self:pay(clerk, price) end end)
end

function HirePage:manage(clerk)
  self:ask("What should the " .. clerk.name .. " clerk do?", { "MOVE", "LEAVE" }, function(answer)
    if answer == 1 then return self:place(clerk) end
    if answer == 2 then
      self.clerks:sendAway(clerk.id)
      self:say("The " .. clerk.name .. " clerk is off. Call them from here any time.")
    end
  end)
end

function HirePage:choose()
  local clerk = self.list[self.cursor]
  if not clerk then return self:close() end
  if not self.clerks:isHired(clerk.id) then return self:offer(clerk) end
  if self.clerks:spot(clerk.id) then return self:manage(clerk) end
  self:place(clerk)
end

-- `answer`: which one, or none when it is left with B.
function HirePage:goOn(answer)
  local after = self.said.after
  self.said = nil
  if after then after(answer) end
end

function HirePage:hear(input)
  local said = self.said
  if input:wasPressed("b") or input:wasPressed("a") then
    self:sound()
    return self:goOn(input:wasPressed("a") and said.cursor or nil)
  end
  if not said.answers then return end
  input = PadAnswers.sideways(input)
  local to = input:wasPressed("up") and 1 or input:wasPressed("down") and 2 or said.cursor
  if to ~= said.cursor then
    self:sound()
    said.cursor = to
  end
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
  if not self.clerks:isHired(clerk.id) then
    local price = self.clerks:price(clerk)
    return { name = clerk.name, price = self.talk:money(price), isDear = price > self:money() }
  end
  return { name = clerk.name, price = self.clerks:spot(clerk.id) and "AT WORK" or "OFF" }
end

function HirePage:rows()
  local out = {}
  for i, clerk in ipairs(self.list) do out[i] = self:row(clerk) end
  out[#out + 1] = { name = self.talk:words("gText_Cancel2"), isWay = true }
  return out
end

function HirePage:card(clerk)
  if not clerk then return { icon = self.engine.BagChrome.returnIconIndex(), text = "Back to the PC." } end
  return { decor = self.placing:number(clerk.id), label = "HIRED", text = clerk.words,
    owned = self.clerks:isHired(clerk.id) and "YES" or "NO" }
end

function HirePage:keys(clerk)
  if self.said then return self.said.answers and CHOOSE or NEXT end
  if not clerk then return { { "A", "Back" } } end
  local word = not self.clerks:isHired(clerk.id) and "Hire" or self.clerks:spot(clerk.id) and "Choose" or "Place"
  return { { "A", word }, BACK }
end

function HirePage:view()
  local clerk = self.list[self.cursor]
  return { title = "HIRE", money = self.talk:money(self:money()), rows = self:rows(), count = #self.list + 1,
    above = 0, cursor = self.cursor, card = self:card(clerk), keys = self:keys(clerk), said = self.said }
end

return HirePage
