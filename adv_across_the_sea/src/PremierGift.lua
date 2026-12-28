-- A PREMIER BALL for every ten Balls bought at once, of any kind, as in the
-- newer games.  Emerald's clerks give a single one, and only for POKé BALLS.
-- The engine's shop still sells: what it does once the clerk has said thank
-- you is followed by what is missing of the present.
local PremierGift = {}
PremierGift.__index = PremierGift

local PREMIER, BALLS, NORMAL, TEN = 12, "POKE_BALLS", "NORMAL", 10
local MANY = "I'll throw in %d PREMIER BALLS, too."

-- `engine`: ShopSkin, ItemsData, Bag and RomText.
function PremierGift.new(engine) return setmetatable({ engine = engine }, PremierGift) end

-- How many go with what was bought.  None with PREMIER BALLS: with HALF
-- PRICES, buying and selling them would earn money.
function PremierGift:due(shop)
  if shop._martType ~= NORMAL or shop._itemId == PREMIER then return 0 end
  if self.engine.ItemsData.pocketOf(shop._itemId) ~= BALLS then return 0 end
  return math.floor(shop.qty / TEN)
end

-- One at a time: those that fit in the bag are given.
function PremierGift:fill(bag, missing)
  while missing > 0 and self.engine.Bag.add(bag, PREMIER, 1) do missing = missing - 1 end
end

function PremierGift.say(shop, text)
  shop._status, shop.state = text, "msg"
  shop._after = function() shop.state = "list" end
end

-- `finish` is the engine's own end of a purchase, with its one present.
function PremierGift:give(shop, due, finish)
  local bag, count = shop._session.bag, self.engine.Bag.get
  local before = count(bag, PREMIER)
  finish()
  self:fill(bag, due - (count(bag, PREMIER) - before))
  local given = count(bag, PREMIER) - before
  if given == 1 then
    self.say(shop, self.engine.RomText.plain("gText_ThrowInPremierBall"))
  elseif given > 1 then
    self.say(shop, MANY:format(given))
  end
end

-- `_afterAnyKey` appears when something has just been bought.
function PremierGift:install()
  local skin = self.engine.ShopSkin
  local handle = skin.handleInput
  function skin.handleInput(shop, ...)
    local before = shop._afterAnyKey
    handle(shop, ...)
    local finish = shop._afterAnyKey
    if not finish or finish == before then return end
    local due = self:due(shop)
    if due > 0 then shop._afterAnyKey = function() self:give(shop, due, finish) end end
  end
end

return PremierGift
