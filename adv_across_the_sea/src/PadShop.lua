-- Buying in a shop, inside the POKéPAD (docs/dev/ui-plan.md).  The engine's
-- shop goes on underneath: what is sold, what it costs, what fits and what the
-- clerk says are its own; only the drawing is ours.  BUY, SELL and QUIT stay
-- over the map, where the clerk is, and selling is the bag's (src/PadBag.lua).
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PadAnswers = require(folder .. "PadAnswers")
local PadShopScreen = require(folder .. "PadShopScreen")
local PadShopView = require(folder .. "PadShopView")

local PadShop = {}
PadShop.__index = PadShop

local FRAME = 1 / 60
local pressing = HeldArrows.pressing

-- `categories`: src/MoveCategory.lua.
function PadShop.new(engine, frame, isOn, categories)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, view = PadShopView.new(engine, categories),
    arrows = HeldArrows.new(), screen = PadShopScreen.new(frame, engine, categories) }, PadShop)
end

function PadShop:shows(shop) return self.isOurs and PadShopView.knows(shop) end

-- Whether a held button has where to go on: how many stops at both ends,
-- where a new press of the button goes round.
local function goesOn(shop, by)
  if shop.state == "list" then return true end
  if shop.state ~= "qty" then return false end
  return by > 0 and shop.qty > 1 or by < 0 and shop.qty < shop._maxQty
end

-- The list goes on while up or down is held.  YES and NO are side by side
-- here; for the engine one is over the other.
function PadShop:translated(shop, input)
  self.arrows:tick(FRAME)
  local by, isHeld = self.arrows:asked(input)
  if isHeld and goesOn(shop, by) then return pressing(input, by > 0 and "down" or "up") end
  if shop.state == "confirm" then return PadAnswers.sideways(input) end
  return input
end

-- The engine darkens the screen between its menu and its list; a page of the
-- POKéPAD just comes up over the map.
function PadShop:skipFade(shop)
  local fade = self.engine.Fade
  while shop._fading and fade.active do fade.tick(1) end
end

function PadShop:step(shop, input, handle)
  self.frame:tick(FRAME)
  local wasShown = self:shows(shop)
  handle(shop, self:translated(shop, input))
  self:skipFade(shop)
  if self:shows(shop) and not wasShown then
    self.view.above = 0
    self.frame:open()
  end
end

function PadShop:install()
  local menu, skin = self.engine.ShopMenu, self.engine.ShopSkin
  local show, isCamera, draw, handle = menu.show, menu.isShopCamera, skin.draw, skin.handleInput
  function menu.show(...)
    self.isOurs = self.isOn()
    return show(...)
  end
  -- The engine moves the map to the left of its list; ours has it all round.
  function menu.isShopCamera(...) return not self.isOurs and isCamera(...) end
  function skin.draw(shop, ...)
    if self:shows(shop) then return self.screen:draw(self.view:of(shop)) end
    return draw(shop, ...)
  end
  function skin.handleInput(shop, input, ...)
    if self.isOurs then return self:step(shop, input, handle) end
    return handle(shop, input, ...)
  end
end

return PadShop
