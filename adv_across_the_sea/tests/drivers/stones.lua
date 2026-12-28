-- The clerk of LILYCOVE's DEPT. STORE who sells only stones, by the buttons.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/stones.lua
--
-- With ../adv-dex/adv_evos after it, beside Advance Evolutions.  SHOT_DIR gets a
-- picture of the counter and of the list.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local StoneClerk = require("mods.adv_across_the_sea.src.StoneClerk")
local shop = require("src.ui.game3.shop_menu")
local VITAMINS, STONES, BATTLE, FRONT = 8, 9, 10, 4 -- the clerks' columns, and the row before the counter
local MONEY, PRICE, STILL = 5000, 2100, 30

-- The items of the clerk of that column, with the list open.
local function stock(x)
  Kit.go(StoneClerk.MAP, x, FRONT, "up")
  Kit.finish()
  Kit.tap("a", 90)
  Kit.press("a", function() return shop.state == "list" end, 20)
  return table.concat(shop._items or {}, " ")
end

local function leaves()
  for _ = 1, 12 do Kit.tap("b", 20) end
  Kit.check(not Kit.busy(), "and the player walks on")
end

local function others()
  local vitamins = " " .. stock(VITAMINS) .. " "
  leaves()
  for _, id in ipairs(StoneClerk.ITEMS) do
    Kit.check(not vitamins:find(" " .. id .. " ", 1, true), "stone " .. id .. " is not with the vitamins")
  end
  Kit.check(vitamins:find(" 63 ", 1, true), "who are there")
  Kit.equal(stock(BATTLE), "77 79 75 76 74 73 78", "the other clerk is the game's")
  leaves()
end

local function stones()
  Kit.session().money = MONEY
  Kit.equal(stock(STONES), table.concat(StoneClerk.ITEMS, " "), "the clerk of the stones")
  for _ = 2, #StoneClerk.ITEMS do Kit.tap("down", 10) end
  Kit.shot("lilycove-stones")
  local moon = StoneClerk.ITEMS[#StoneClerk.ITEMS]
  Kit.press("a", function() return M.Bag.get(Kit.session().bag, moon) == 1 end, 20)
  Kit.equal(Kit.session().money, MONEY - PRICE, "what a MOON STONE costs")
  leaves()
  U.wait(STILL)
  Kit.shot("lilycove-clerks")
end

return Kit.run("stones", { others, stones })
