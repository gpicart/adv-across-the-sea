-- The counter of decorations of Celadon's DEPT. STORE, by the buttons: its
-- lists, buying with and without money or room, HALF PRICES, the classic look
-- and the dolls on the glass.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=5 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/decor_counter.lua
--
-- SHOT_DIR gets pictures of the counter, the list of kinds and each list.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local DecorCounter = require("mods.adv_across_the_sea.src.DecorCounter")
local shop = require("src.ui.game3.shop_menu")
local Box = require("src.core.game3.rse.decoration_inventory")
local MONEY, STILL = 50000, 30
local COUNTS = { 22, 18, 27, 23 }
local PIKACHU, DESK, WON = 77, 1, { 6, 31, 42, 79, 111, 120 }

local options

-- The mod's own RegionOptions, which its rows of OPTIONS belong to.
local function findOptions()
  local class = require("mods.adv_across_the_sea.src.RegionOptions")
  local pair, start = class.pair, require("src.ui.game3.start_menu")
  function class.pair(self, row)
    options = self
    return pair(self, row)
  end
  start.show({ session = Kit.session(), game = Kit.game })
  start.close(true)
  class.pair = pair
end

local function setOption(key, value)
  for _, row in ipairs(options.ROWS) do
    while row.key == key and options:get(key) ~= value do options:step(row, 1) end
  end
end

-- To the list of kinds, from before the case.
local function ask()
  Kit.go(DecorCounter.CELADON, 10, 8, "up")
  Kit.finish()
  U.wait(STILL)
  Kit.shot("counter")
  Kit.tap("a", 20)
  Kit.press("a", function() return M.Boxes.isOpen() end, 20)
  U.wait(STILL)
end

local function opens(line)
  for _ = 2, line do Kit.tap("down", 10) end
  Kit.tap("a", 10)
  Kit.waitFor(function() return shop.isOpen() end)
  U.wait(STILL)
  Kit.equal(shop.isOpen() and shop.state, "list", "the list comes at once")
end

local function back()
  Kit.tap("b", 40)
  Kit.check(not shop.isOpen(), "B leaves the list")
  Kit.waitFor(function() return M.Boxes.isOpen() end, 300)
  U.wait(STILL)
  Kit.check(M.Boxes.isOpen(), "and the kinds are asked again")
end

local function dolls()
  Kit.go(DecorCounter.CELADON, 11, 8, "up")
  U.wait(150)
  Kit.shot("counter-dolls")
  Kit.tap("a", 60)
  Kit.finish()
  Kit.check(Kit.wasSaid("JIGGLYPUFF"), "a doll on the glass")
end

local function lists()
  ask()
  Kit.shot("counter-kinds")
  local seen = {}
  for line, count in ipairs(COUNTS) do
    opens(line)
    Kit.shot("counter-list-" .. line)
    Kit.equal(#shop._items, count, DecorCounter.LISTS[line].label)
    for _, id in ipairs(shop._items) do
      Kit.check(not seen[id], "decoration " .. id .. " once")
      seen[id] = true
    end
    back()
  end
  for _, id in ipairs(WON) do Kit.check(not seen[id], "decoration " .. id .. " is not sold") end
  Kit.tap("b", STILL)
  Kit.finish("b")
  Kit.check(Kit.wasSaid("Come again"), "B says goodbye")
  Kit.check(not Kit.busy(), "and the player walks on")
end

local function owned(id)
  local count = 0
  for _, other in ipairs(Box.inventories(Kit.session())[Box.categoryOf(id)]) do
    if other == id then count = count + 1 end
  end
  return count
end

-- The cursor on that one.
local function find(id)
  for _ = 1, 40 do
    if shop._items[shop.scroll + shop.row + 1] == id then return end
    Kit.tap("down", 6)
  end
end

local function buy()
  Kit.tap("a", STILL)
  Kit.shot("counter-buy")
  Kit.tap("a", STILL)
  Kit.press("a", function() return shop.state == "list" end, 20)
end

local function buys()
  Kit.session().money = MONEY
  ask()
  opens(4)
  find(PIKACHU)
  buy()
  Kit.equal(owned(PIKACHU), 1, "a doll in the PC")
  Kit.equal(Kit.session().money, MONEY - 3000, "what it costs")
  Kit.session().money = 2999
  Kit.tap("a", STILL)
  Kit.equal(shop.state, "msg", "without money")
  Kit.press("a", function() return shop.state == "list" end, 20)
  back()
  Kit.session().money = MONEY
  for _ = 1, 10 do Box.add(DESK, Kit.session()) end
  opens(1)
  buy()
  Kit.check(Kit.session().money < MONEY, "an eleventh table is sold")
  Kit.equal(owned(DESK), 11, "and there is room for it")
end

local function classic()
  findOptions()
  setOption("menu", "classic")
  Kit.session().money = MONEY
  ask()
  opens(4)
  Kit.shot("counter-classic")
  find(PIKACHU)
  buy()
  Kit.equal(owned(PIKACHU), 1, "bought in the classic look")
  back()
  setOption("menu", "pokepad")
end

local function halves()
  findOptions()
  setOption("halfPrices", "on")
  Kit.session().money = MONEY
  ask()
  opens(4)
  find(PIKACHU)
  Kit.shot("counter-half")
  buy()
  Kit.equal(Kit.session().money, MONEY - 1500, "HALF PRICES")
  setOption("halfPrices", "off")
end

local PARTS = { lists, buys, halves, classic, dolls }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("decor_counter", parts)
