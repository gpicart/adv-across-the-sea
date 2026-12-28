-- The clerks' present without the game: a PREMIER BALL for every ten Balls.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PremierGift = Kit.module("PremierGift")

local GREAT, POKE, PREMIER, POTION = 3, 4, 12, 13
local ROOM = 99
local Bag = {}
function Bag.get(bag, id) return bag[id] or 0 end
function Bag.add(bag, id, count)
  if Bag.get(bag, id) + count > ROOM then return false end
  bag[id] = Bag.get(bag, id) + count
  return true
end

-- As the engine's shop: the purchase, and the next button's present.
local skin = {}
function skin.handleInput(shop)
  if shop.state == "confirm" then
    shop.state = "msg"
    shop._afterAnyKey = function()
      shop.state = "list"
      if shop._itemId == POKE and shop.qty >= 10 and Bag.add(shop._session.bag, PREMIER, 1) then
        shop.state, shop._status = "msg", "one"
      end
    end
  elseif shop.state == "msg" then
    local finish, after = shop._afterAnyKey, shop._after
    shop._afterAnyKey, shop._after, shop._status = nil, nil, nil
    if finish then finish() elseif after then after() end
  end
end

PremierGift.new({ ShopSkin = skin, Bag = Bag, RomText = { plain = function() return "one" end },
  ItemsData = { pocketOf = function(id) return id == POTION and "ITEMS" or "POKE_BALLS" end } }):install()

-- What is given with `count` of `item`, and what the clerk says then.
local function buy(item, count, had, martType)
  local bag = { [PREMIER] = had }
  local shop = { state = "confirm", _itemId = item, qty = count, _martType = martType or "NORMAL",
    _session = { bag = bag } }
  skin.handleInput(shop)
  t.equal(Bag.get(bag, PREMIER), had or 0, "nothing before the clerk says thank you")
  skin.handleInput(shop)
  local said = shop._status
  if said then skin.handleInput(shop) end
  t.equal(shop.state, "list", "the list is back")
  return ("%d %s"):format(Bag.get(bag, PREMIER) - (had or 0), said or "-")
end

t.equal(buy(POKE, 9), "0 -", "nothing with nine")
t.equal(buy(POKE, 10), "1 one", "one with ten, in the game's words")
t.equal(buy(POKE, 19), "1 one", "and with nineteen")
t.equal(buy(POKE, 30), "3 I'll throw in 3 PREMIER BALLS, too.", "three with thirty")
t.equal(buy(GREAT, 10), "1 one", "other Balls count")
t.equal(buy(GREAT, 99), "9 I'll throw in 9 PREMIER BALLS, too.", "nine with ninety-nine")
t.equal(buy(PREMIER, 20), "0 -", "none with PREMIER BALLS")
t.equal(buy(POTION, 20), "0 -", "none with what is not a Ball")
t.equal(buy(POKE, 30, 97), "2 I'll throw in 2 PREMIER BALLS, too.", "only those that fit")
t.equal(buy(GREAT, 10, 99), "0 -", "none without room")
t.equal(buy(GREAT, 10, nil, "DECOR"), "0 -", "a shop of decorations is left alone")
t.finish()
