-- HALF PRICES: every shop charges half, and selling pays what it always did.
-- The engine's shop asks what an item costs each time it draws or answers a
-- button: only during that is the price half.
local HalfPrices = {}
HalfPrices.__index = HalfPrices

-- Without prices: BUY, SELL and QUIT, and the bag that sells.
local NO_PRICES = { root = true, sell = true }

function HalfPrices.new(engine, isOn)
  return setmetatable({ engine = engine, isOn = isOn, isBuying = false }, HalfPrices)
end

-- Rounded down, but nothing that costs is free.
function HalfPrices:price(amount)
  if not self.isOn() or amount <= 0 then return amount end
  return math.max(1, math.floor(amount / 2))
end

-- A whole copy: the engine goes over an entry's fields with `pairs`.
local function withPrice(entry, price)
  local copy = {}
  for key, value in pairs(entry) do copy[key] = value end
  copy.price = price
  return copy
end

-- `list.info(id)` is what the engine knows of an item, or of a decoration.
function HalfPrices:wrapInfo(list)
  local info = list.info
  function list.info(...)
    local own = info(...)
    local price = self.isBuying and own and tonumber(own.price)
    return price and withPrice(own, self:price(price)) or own
  end
end

function HalfPrices:whileBuying(skin, name)
  local own = skin[name]
  skin[name] = function(shop, ...)
    self.isBuying = not NO_PRICES[shop.state]
    local ok, why = pcall(own, shop, ...)
    self.isBuying = false
    if not ok then error(why, 0) end
  end
end

-- After src/PadShop.lua, whose drawing asks for the prices too.
function HalfPrices:install()
  self:wrapInfo(self.engine.ItemsData)
  self:wrapInfo(self.engine.DecorBox)
  self:whileBuying(self.engine.ShopSkin, "draw")
  self:whileBuying(self.engine.ShopSkin, "handleInput")
end

return HalfPrices
