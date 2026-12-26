-- The PC, on the POKéPAD's cover (docs/dev/ui-plan.md): its menus, the items
-- kept in it and the MAILBOX.  The engine's go on underneath, with what each
-- row does and what may be taken or tossed; ours is the drawing.  What this
-- mod does not know is drawn whole by Emerald's, and so is a letter that is
-- read, which is a picture of its own.
local folder = (...):gsub("[^.]+$", "")
local PadAnswers = require(folder .. "PadAnswers")
local PadBagScreen = require(folder .. "PadBagScreen")
local PadMailScreen = require(folder .. "PadMailScreen")
local PadMailView = require(folder .. "PadMailView")
local PadPcScreen = require(folder .. "PadPcScreen")
local PadPcView = require(folder .. "PadPcView")
local PadStoreView = require(folder .. "PadStoreView")

local PadPc = {}
PadPc.__index = PadPc

local FRAME = 1 / 60

function PadPc.new(engine, frame, isOn)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn }, PadPc)
end

-- A page of the engine's: `page.knows(menu)`, page.draw(menu), and
-- page.isAsking(menu) while YES and NO are there.  `opened`: when it is shown.
function PadPc:take(menu, page, opened)
  local show, draw, handle, update = menu.show, menu.draw, menu.handleInput, menu.update
  local isOurs = false
  function menu.show(...)
    isOurs = self.isOn()
    show(...)
    if isOurs and opened then opened(menu) end
  end
  function menu.draw(...)
    if not (isOurs and page.knows(menu)) then return draw(...) end
    if menu.open then page.draw(menu) end
  end
  function menu.handleInput(input, ...)
    if isOurs and input and page.isAsking and page.isAsking(menu) then input = PadAnswers.sideways(input) end
    return handle(input, ...)
  end
  function menu.update(dt, ...)
    if isOurs then self.frame:tick(dt or FRAME) end
    if update then update(dt, ...) end
    if isOurs and page.after then page.after(menu, update) end
  end
end

function PadPc:takeMenus()
  local view, screen = PadPcView.new(self.engine), PadPcScreen.new(self.frame)
  self:take(self.engine.PcMenu, { knows = PadPcView.knows, draw = function(menu)
    local seen = view:of(menu)
    if seen then screen:draw(seen) end
  end }, function() self.frame:open() end)
end

function PadPc:takeItems()
  local view, screen = PadStoreView.new(self.engine), PadBagScreen.new(self.frame, self.engine)
  self:take(self.engine.ItemStorage, { knows = PadStoreView.knows,
    draw = function(store) screen:draw(view:of(store)) end,
    isAsking = function(store) return store.state == "yesno" end,
  }, function() view.above = 0 end)
end

-- The engine goes dark on its way to a letter and to the team; a page is just
-- turned.
local function skipDark(box, update)
  while box.open and (box._fadeDir or 0) ~= 0 do update() end
end

function PadPc:takeMailbox()
  local view, screen = PadMailView.new(self.engine), PadMailScreen.new(self.frame, self.engine)
  self:take(self.engine.Mailbox, { knows = PadMailView.knows, after = skipDark,
    draw = function(box) if not PadMailView.isUnder(box) then screen:draw(view:of(box), box._session) end end,
    isAsking = function(box) return box.state == "confirm" end,
  }, function() view.above = 0 end)
end

function PadPc:install()
  self:takeMenus()
  self:takeItems()
  self:takeMailbox()
end

return PadPc
