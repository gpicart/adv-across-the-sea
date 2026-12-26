-- What GOLDENROD CITY's GAME CORNER has for coins (src/PlaceGoldenrodCorner.lua):
-- the lists one chooses from, and what follows from each line.
local folder = (...):gsub("[^.]+$", "")
local OwnScripts = require(folder .. "OwnScripts")

local CornerPrizes = {}
CornerPrizes.__index = CornerPrizes

local COINS_MAX = 9999
local STAY = "CANCEL"
local GOODBYE = { { "say", "OK. Save your coins, and come again!" } }

-- By the special that writes each list.
CornerPrizes.LISTS = {
  coinOffers = { { coins = 50, money = 1000 }, { coins = 500, money = 10000 } },
  machinePrizes = { { name = "THUNDER", item = "ITEM_TM25", price = 5500 },
    { name = "BLIZZARD", item = "ITEM_TM14", price = 5500 },
    { name = "FIRE BLAST", item = "ITEM_TM38", price = 5500 } },
  monPrizes = { { name = "ABRA", level = 5, price = 100 }, { name = "CUBONE", level = 15, price = 800 },
    { name = "WOBBUFFET", level = 15, price = 1500 } },
  streetMoves = { { name = "FLAMETHROWER", item = "ITEM_TM35", price = 4000 },
    { name = "THUNDERBOLT", item = "ITEM_TM24", price = 4000 },
    { name = "ICE BEAM", item = "ITEM_TM13", price = 4000 } },
}
CornerPrizes.NAMES = { "coinOffers", "machinePrizes", "monPrizes", "streetMoves" }

local function label(row)
  if row.money then return ("%d COINS  ¥%d"):format(row.coins, row.money) end
  return ("%s  %d"):format(row.name, row.price)
end

-- Each line of the list, and those of who chose none.
local function choose(list, stepsOf)
  local rest = GOODBYE
  for i = #list, 1, -1 do
    rest = { { "ifAnswer", i - 1, yes = stepsOf(list[i]), no = rest } }
  end
  return rest
end

local function give(prize)
  local step = prize.item and { "item", prize.item } or { "mon", prize.name, prize.level }
  step.yes = { { "coins", -prize.price }, { "say", "Here you go! Enjoy it!" } }
  step.no = { { "say", "Oh, but you have no room for it!" } }
  return step
end

local function prize(row)
  return { { "ifCoins", row.price, yes = {
    { "ask", row.name .. ", then? Is that right?", yes = { give(row) }, no = GOODBYE },
  }, no = { { "say", "Sorry! You need more coins for that." } } } }
end

local function sale(row)
  return { { "ifCoins", COINS_MAX - row.coins + 1, yes = {
    { "say", "Oh! Your COIN CASE is full." },
  }, no = { { "ifMoney", row.money, yes = {
    { "pay", row.money },
    { "coins", row.coins },
    { "say", "Thank you! Here are your coins.\nGood luck!" },
  }, no = { { "say", "You don't have enough money." } } } } } }
end

-- What somebody who has the list `name` does, after `words`.
function CornerPrizes.steps(name, words)
  local list = CornerPrizes.LISTS[name]
  return { { "ifItem", "ITEM_COIN_CASE", yes = {
    { "purse", { "say", words }, { "menu", name },
      unpack(choose(list, list[1].money and sale or prize)) },
  }, no = { { "say", "Oh? You don't have a COIN CASE.\nWhere would your coins go?" } } } }
end

function CornerPrizes.new(region, engine)
  return setmetatable({ engine = engine, list = region.lists + OwnScripts.MENU }, CornerPrizes)
end

function CornerPrizes:handlers()
  local out = {}
  for name, rows in pairs(CornerPrizes.LISTS) do
    out[name] = function()
      local labels = {}
      for i, row in ipairs(rows) do labels[i] = label(row) end
      labels[#labels + 1] = STAY
      self.engine.Multichoice.LISTS[self.list] = { labels = labels }
      return false
    end
  end
  return out
end

return CornerPrizes
