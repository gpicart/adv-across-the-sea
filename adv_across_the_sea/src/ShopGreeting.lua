-- What a clerk says stays in the box while BUY, SELL and QUIT are open.  The
-- engine's shop puts Emerald's "How may I serve you?" there at once, in place
-- of any other greeting: those of Johto and Kanto were gone as soon as their
-- last letter was written.
local ShopGreeting = {}
ShopGreeting.__index = ShopGreeting

-- `engine`: Message and ShopSkin.
function ShopGreeting.new(engine) return setmetatable({ engine = engine }, ShopGreeting) end

-- The engine closes the box of the greeting right before it opens the shop,
-- so only words that were there within the same frame are the clerk's.
function ShopGreeting:listen()
  local message = self.engine.Message
  local close, tick = message.close, message.tick
  function message.close(...)
    if message.isOpen() then self.words = message.currentPage() end
    return close(...)
  end
  function message.tick(...)
    self.words = nil
    return tick(...)
  end
end

function ShopGreeting:install()
  self:listen()
  local skin = self.engine.ShopSkin
  local show = skin.show
  function skin.show(shop, ...)
    show(shop, ...)
    if self.words and self.words ~= "" then shop._status = self.words end
    self.words = nil
  end
end

return ShopGreeting
