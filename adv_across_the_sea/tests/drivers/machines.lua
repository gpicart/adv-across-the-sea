-- The cards of the machines, in the bag and in a shop, with Advance Split and
-- Advance Movesets: whether each is physical, special or status, and what the
-- moves of the new TMs do.  Fails where a card says another thing than the
-- battle, or where its words do not fit.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/machines.lua \
--     ../adv-moves/adv_split ../adv-moves/adv_movesets [../adv-moves/adv_fairy]
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local BLIZZARD, TOXIC, EARTHQUAKE, DIG, SURF = 302, 294, 314, 316, 341
local STOCK = { BLIZZARD, TOXIC, EARTHQUAKE, DIG, "TM55", "TM56", "TM85", "TM92", "TM94", SURF }
-- The words on each card: how wide they can be, and how many lines.
local CARDS = { bag = { width = 89, lines = 4, look = { small = true } },
  shop = { width = 72, lines = 5, look = { font = "small_narrow" } } }
local FIRST, LAST = 289, 346 -- the game's own machines

local function bag() return require("src.ui.game3.bag_menu") end
local function shopMenu() return require("src.ui.game3.shop_menu") end
local function pokemon() return require("src.core.game3.pokemon") end

local function module(ending)
  for path, found in pairs(package.loaded) do
    if tostring(path):find(ending .. "$") then return found end
  end
end

local drawn -- the last card, whoever reads it
local function watch(name)
  local View = assert(module(name), "no " .. name)
  local of = View.of
  function View.of(...)
    local view = of(...)
    drawn = view.card
    return view
  end
end

local function setup()
  M.Party.giveMon(Kit.session(), 25, 60)
  Kit.setFlag(0x860)
  Kit.session().money = 500000
  for _, item in ipairs(STOCK) do check(M.Bag.add(Kit.session().bag, item, 1), item .. " is in the bag") end
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  watch("PadBagView")
  watch("PadShopView")
end

-- What the card of `item` says, against what the battle and the summary do.
local function compare(item)
  local move = pokemon().moveFromTmItem(item)
  local split = assert(module("adv_split.src.Categories"), "Advance Split is not there")
  local own = pokemon().battleMove(move)
  equal(drawn.move and drawn.move.category, split.of(tonumber(move) or own.numId, own.power, own.type),
    drawn.name .. "'s category")
  if type(item) ~= "string" then return end
  local words = require("src.core.game3.summary_data").moveDescription(move, pokemon().moveName(move))
  equal(drawn.text, module("PadBagTalk").flat(words), item .. " says what its move does")
end

local function inBag()
  bag().show(Kit.session().bag, { session = Kit.session() })
  check(Kit.waitFor(function() return bag().open and bag().mode == "list" end, 200), "the BAG opens")
  U.wait(30)
  Kit.press("right", function() return bag().currentPocket() == "TM_CASE" end, 8)
  U.wait(20)
  for index = 1, #bag().list() do
    Kit.shot("machines-bag-" .. index)
    local item = bag().list()[bag().cursor]
    compare(tostring(item.name):match("^TM[5-9][1-9]$") or item.id)
    Kit.tap("down", 4)
  end
  Kit.press("b", function() return not bag().open end, 5)
  U.wait(30)
end

local function inShop()
  shopMenu().show({ session = Kit.session(), items = STOCK })
  U.wait(20)
  Kit.tap("a", 20)
  for index, item in ipairs(STOCK) do
    Kit.shot("machines-shop-" .. index)
    compare(item)
    Kit.tap("down", 4)
  end
  Kit.press("b", function() return not shopMenu().open end, 10)
  U.wait(10)
end

-- What a card says of a machine, from our own reading of it.
local function wordsOf(item)
  local View = module("PadBagView")
  local items = require("src.core.game3.items_data")
  local view = View.new({ ItemsData = items, Pokemon = pokemon(),
    SummaryData = require("src.core.game3.summary_data") }, { of = function() end })
  return view:machine("TM_CASE", { id = item }).words or module("PadBagTalk").flat(items.description(item))
end

-- The words of every machine, on both cards.
local function fits()
  local font, long, all = require("src.ui.game3.frlg_font"), {}, {}
  for number = FIRST, LAST do all[#all + 1] = number end
  for number = 51, 99 do all[#all + 1] = "TM" .. number end
  for _, item in ipairs(all) do
    for where, card in pairs(CARDS) do
      local _, breaks = font.wrap(wordsOf(item), card.width, card.look):gsub("\n", "")
      if breaks + 1 > card.lines then long[#long + 1] = ("%s (%s)"):format(item, where) end
    end
  end
  equal(table.concat(long, ", "), "", "too long for the card")
end

return Kit.run("machines", { setup, fits, inBag, inShop })
